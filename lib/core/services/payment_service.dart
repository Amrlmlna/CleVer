import 'dart:io';
import 'package:clever/l10n/generated/app_localizations.dart';
import 'package:flutter/foundation.dart' show kDebugMode, kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../router/app_routes.dart';
import '../services/analytics_service.dart';
import '../utils/custom_snackbar.dart';
import '../../presentation/paywall/models/paywall_models.dart';
import '../../presentation/paywall/pages/paywall_page.dart';
import '../../presentation/paywall/providers/paywall_controller.dart';
import '../../presentation/paywall/providers/promo_spin_provider.dart';

class PaymentService {
  static String get _androidApiKey => dotenv.get('REVENUECAT_GOOGLE_KEY');
  static String get _iosApiKey => dotenv.env['REVENUECAT_IOS_KEY'] ?? '';

  static final _analytics = AnalyticsService();
  static Future<void>? _initFuture;

  static Future<void> ensureInitialized() => _initFuture ?? init();

  static Future<void> init() {
    final existing = _initFuture;
    if (existing != null) return existing;

    final future = _doInit();
    _initFuture = future;
    return future;
  }

  static Future<void> _doInit() async {
    try {
      await Purchases.setLogLevel(kDebugMode ? LogLevel.debug : LogLevel.warn);

      PurchasesConfiguration configuration;
      if (!kIsWeb && Platform.isAndroid) {
        configuration = PurchasesConfiguration(_androidApiKey)
          ..pendingTransactionsForPrepaidPlansEnabled = true;
      } else if (!kIsWeb && Platform.isIOS) {
        configuration = PurchasesConfiguration(_iosApiKey);
      } else {
        return;
      }

      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        configuration.appUserID = user.uid;
      }

      await Purchases.configure(configuration);
    } catch (e) {
      _initFuture = null;
      _trackFailure('payment_service_init_error', e);
    }
  }

  static Future<bool> presentPaywall(
    BuildContext context, {
    PaywallSource source = PaywallSource.postExport,
    String? templateId,
    Map<String, Object>? attribution,
    bool openSpinImmediately = false,
  }) async {
    try {
      ProviderContainer? container;
      try {
        container = ProviderScope.containerOf(context, listen: false);
      } catch (_) {}

      await ensureInitialized();

      String? promoOfferingId;
      if (container != null) {
        final existingSpin = container.read(promoSpinProvider).valueOrNull;
        if (existingSpin != null) {
          promoOfferingId = existingSpin.isActive
              ? existingSpin.offeringId
              : null;
        } else {
          try {
            final fetched = await container
                .read(promoSpinProvider.future)
                .timeout(const Duration(seconds: 2));
            promoOfferingId = fetched.isActive ? fetched.offeringId : null;
          } catch (_) {}
        }
      }

      final catalog = await RevenueCatPaywallGateway().fetchCatalog(
        promoOfferingId: promoOfferingId,
      );

      if (catalog.isEmpty) {
        _analytics.trackEvent(
          'paywall_error',
          properties: {
            ...?attribution,
            'reason': 'no_packages_available',
            'source': source.name,
          },
        );
        if (context.mounted) {
          CustomSnackBar.showError(
            context,
            AppLocalizations.of(context)!.paywallErrorNoProducts,
          );
        }
        return false;
      }

      if (!context.mounted) return false;
      final action = await PaywallPage.show(
        context,
        analytics: AnalyticsService.scoped(_analytics, {
          ...?attribution,
          'open_spin_immediately': openSpinImmediately,
        }),
        catalog: catalog,
        source: source,
        templateId: templateId,
        openSpinImmediately: openSpinImmediately,
      );

      final purchased = action != PaywallResultAction.dismissed;
      if (purchased && container != null) {
        container.read(promoSpinProvider.notifier).markRedeemedLocally();
      }

      if (action == PaywallResultAction.purchasedOpenWallet &&
          context.mounted &&
          source != PaywallSource.wallet) {
        context.push(AppRoutes.transactionHistory);
      }

      return purchased;
    } catch (e) {
      _trackFailure(
        'paywall_error',
        e,
        source: source,
        attribution: attribution,
      );
      if (context.mounted) {
        CustomSnackBar.showError(
          context,
          AppLocalizations.of(context)!.paywallErrorGeneric,
        );
      }
      return false;
    }
  }

  /// Opens the store's native subscription management screen when available,
  /// falling back to the Paywall so the user can inspect or switch plans.
  static Future<bool> openSubscriptionManagement(BuildContext context) async {
    try {
      await ensureInitialized();
      final info = await Purchases.getCustomerInfo();
      final managementUrl = info.managementURL;
      if (managementUrl != null && managementUrl.isNotEmpty) {
        final uri = Uri.tryParse(managementUrl);
        if (uri != null &&
            await canLaunchUrl(uri) &&
            await launchUrl(uri, mode: LaunchMode.externalApplication)) {
          return false;
        }
      }
    } catch (e) {
      _trackFailure('subscription_management_open_error', e);
    }

    if (!context.mounted) return false;
    return presentPaywall(context, source: PaywallSource.wallet);
  }

  static Future<void> login(String uid) async {
    try {
      await ensureInitialized();
      await Purchases.logIn(uid);
    } catch (e) {
      _trackFailure('payment_login_error', e);
    }
  }

  static Future<void> logout() async {
    try {
      await ensureInitialized();
      await Purchases.logOut();
    } catch (e) {
      _trackFailure('payment_logout_error', e);
    }
  }

  static void _trackFailure(
    String event,
    Object error, {
    PaywallSource? source,
    Map<String, Object>? attribution,
  }) {
    _analytics.trackEvent(
      event,
      properties: {
        ...?attribution,
        'reason': error is PlatformException
            ? PurchasesErrorHelper.getErrorCode(error).name
            : 'unexpected',
        if (source != null) 'source': source.name,
      },
    );
  }
}
