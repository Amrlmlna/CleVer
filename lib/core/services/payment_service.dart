import 'dart:io';
import 'package:clever/l10n/generated/app_localizations.dart';
import 'package:flutter/foundation.dart' show kDebugMode, kIsWeb;
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:flutter/services.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:url_launcher/url_launcher.dart';
import '../router/app_routes.dart';
import '../services/analytics_service.dart';
import '../utils/custom_snackbar.dart';
import '../../presentation/paywall/models/paywall_models.dart';
import '../../presentation/paywall/pages/paywall_page.dart';
import '../../presentation/paywall/providers/paywall_controller.dart';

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
      _analytics.trackEvent(
        'payment_service_init_error',
        properties: {'error': e.toString()},
      );
    }
  }

  static Future<bool> purchasePackage(String packageIdentifier) async {
    try {
      Offerings offerings = await Purchases.getOfferings();
      if (offerings.current != null &&
          offerings.current!.availablePackages.isNotEmpty) {
        final package = offerings.current!.availablePackages.firstWhere(
          (pkg) =>
              pkg.identifier.contains(packageIdentifier) ||
              pkg.storeProduct.identifier.contains(packageIdentifier),
          orElse: () {
            debugPrint(
              'Warning: Package $packageIdentifier not found among: ${offerings.current!.availablePackages.map((e) => '\n- pkgId: ${e.identifier}, prodId: ${e.storeProduct.identifier}').join()}',
            );
            return offerings.current!.availablePackages.first;
          },
        );

        await Purchases.purchase(PurchaseParams.package(package));

        _analytics.trackEvent(
          'purchase_completed',
          properties: {'package': package.identifier},
        );
        return true;
      }
      _analytics.trackEvent(
        'purchase_failed',
        properties: {'reason': 'no_packages'},
      );
    } on PlatformException catch (e) {
      var errorCode = PurchasesErrorHelper.getErrorCode(e);
      if (errorCode != PurchasesErrorCode.purchaseCancelledError) {
        _analytics.trackEvent(
          'purchase_failed',
          properties: {
            'code': errorCode.toString(),
            'message': e.message ?? '',
          },
        );
        rethrow;
      }
      _analytics.trackEvent('purchase_cancelled');
    } catch (e) {
      _analytics.trackEvent(
        'purchase_failed',
        properties: {'error': e.toString(), 'reason': 'generic'},
      );
    }
    return false;
  }

  static Future<bool> presentPaywall(
    BuildContext context, {
    PaywallSource source = PaywallSource.postExport,
    String? templateId,
  }) async {
    try {
      await ensureInitialized();
      final catalog = await RevenueCatPaywallGateway().fetchCatalog();

      if (catalog.isEmpty) {
        _analytics.trackEvent(
          'paywall_error',
          properties: {'reason': 'no_packages_available', 'source': source.name},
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
        catalog: catalog,
        source: source,
        templateId: templateId,
      );

      if (action == PaywallResultAction.purchasedOpenWallet &&
          context.mounted &&
          source != PaywallSource.wallet) {
        context.push(AppRoutes.transactionHistory);
      }

      return action != PaywallResultAction.dismissed;
    } catch (e) {
      _analytics.trackEvent(
        'paywall_error',
        properties: {'error': e.toString(), 'source': source.name},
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
      _analytics.trackEvent(
        'subscription_management_open_error',
        properties: {'error': e.toString()},
      );
    }

    if (!context.mounted) return false;
    return presentPaywall(context, source: PaywallSource.wallet);
  }

  static Future<void> login(String uid) async {
    try {
      await ensureInitialized();
      await Purchases.logIn(uid);
    } catch (e) {
      _analytics.trackEvent(
        'payment_login_error',
        properties: {'error': e.toString()},
      );
    }
  }

  static Future<void> logout() async {
    try {
      await ensureInitialized();
      await Purchases.logOut();
    } catch (e) {
      _analytics.trackEvent(
        'payment_logout_error',
        properties: {'error': e.toString()},
      );
    }
  }
}
