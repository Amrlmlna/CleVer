import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

import '../../../core/services/analytics_service.dart';
import '../models/paywall_models.dart';

const String kJobHunterEntitlementId = 'job_hunter_pass';

abstract interface class PaywallGateway {
  Future<PaywallCatalog> fetchCatalog({String? promoOfferingId});

  Future<PurchaseOutcome> purchase(
    Package package, {
    required PaywallPlanTier tier,
    required PaywallCatalog catalog,
  });

  Future<bool> restorePurchases();
}

class RevenueCatPaywallGateway implements PaywallGateway {
  static const _mainPlacementId = 'paywall_main';
  static const _downsellPlacementId = 'paywall_downsell';

  final Future<CustomerInfo> Function() _getCustomerInfo;
  final Future<PurchaseResult> Function(PurchaseParams params) _executePurchase;

  RevenueCatPaywallGateway({
    Future<CustomerInfo> Function()? getCustomerInfo,
    Future<PurchaseResult> Function(PurchaseParams params)? executePurchase,
  }) : _getCustomerInfo = getCustomerInfo ?? Purchases.getCustomerInfo,
       _executePurchase = executePurchase ?? Purchases.purchase;

  @override
  Future<PaywallCatalog> fetchCatalog({String? promoOfferingId}) async {
    final results = await Future.wait([
      _safePlacement(_mainPlacementId),
      _safePlacement(_downsellPlacementId),
      _safeOfferings(),
    ]);

    final offerings = results[2] as Offerings?;
    final anchorCatalog = PaywallCatalog.fromOfferings(
      mainOffering: results[0] as Offering?,
      downsellOffering: results[1] as Offering?,
      fallbackOffering: offerings?.current,
    );

    if (promoOfferingId != null && offerings != null) {
      final promoOffering = offerings.all[promoOfferingId];
      if (promoOffering != null) {
        return PaywallCatalog.withPromo(
          anchor: anchorCatalog,
          promo: promoOffering,
        );
      }
    }

    return anchorCatalog;
  }

  Future<Offering?> _safePlacement(String placementId) async {
    try {
      return await Purchases.getCurrentOfferingForPlacement(placementId);
    } catch (e) {
      debugPrint('Placement fetch failed ($placementId): $e');
      return null;
    }
  }

  Future<Offerings?> _safeOfferings() async {
    try {
      return await Purchases.getOfferings();
    } catch (e) {
      debugPrint('Offerings fetch failed: $e');
      return null;
    }
  }

  @override
  Future<PurchaseOutcome> purchase(
    Package package, {
    required PaywallPlanTier tier,
    required PaywallCatalog catalog,
  }) async {
    try {
      CustomerInfo? currentInfo;
      try {
        currentInfo = await _getCustomerInfo();
      } catch (_) {}

      final existingEntitlement =
          currentInfo?.entitlements.all[kJobHunterEntitlementId];
      if (isSameActivePlan(
        entitlement: existingEntitlement,
        targetPackage: package,
      )) {
        final expiry =
            DateTime.tryParse(existingEntitlement!.expirationDate ?? '') ??
            _fallbackExpiryForTier(tier);
        return _buildSuccessOutcome(
          package: package,
          tier: tier,
          catalog: catalog,
          expirationDate: expiry,
          alreadyActive: true,
        );
      }

      final changeInfo =
          (!kIsWeb && Platform.isAndroid && existingEntitlement != null)
          ? buildGoogleProductChangeInfo(
              currentProductIdentifier: existingEntitlement.productIdentifier,
              isActive: existingEntitlement.isActive,
              willRenew: existingEntitlement.willRenew,
              targetPackage: package,
            )
          : null;

      final result = await _executePurchase(
        PurchaseParams.package(package, googleProductChangeInfo: changeInfo),
      );

      final entitlement =
          result.customerInfo.entitlements.all[kJobHunterEntitlementId];
      if (entitlement != null && entitlement.isActive) {
        final expiry =
            DateTime.tryParse(entitlement.expirationDate ?? '') ??
            _fallbackExpiryForTier(tier);
        return _buildSuccessOutcome(
          package: package,
          tier: tier,
          catalog: catalog,
          expirationDate: expiry,
        );
      }

      return const PurchaseFailure(
        'entitlement_not_active',
        reason: 'entitlement_not_active',
      );
    } on PlatformException catch (e) {
      final code = PurchasesErrorHelper.getErrorCode(e);
      if (code == PurchasesErrorCode.purchaseCancelledError) {
        return const PurchaseCancelled();
      }
      if (code == PurchasesErrorCode.paymentPendingError) {
        return const PurchasePendingPayment();
      }
      return PurchaseFailure(e.message ?? code.toString(), reason: code.name);
    } catch (e) {
      return PurchaseFailure(e.toString());
    }
  }

  PurchaseSuccess _buildSuccessOutcome({
    required Package package,
    required PaywallPlanTier tier,
    required PaywallCatalog catalog,
    required DateTime expirationDate,
    bool alreadyActive = false,
  }) {
    String? compactSavings;
    if (tier == PaywallPlanTier.annual && catalog.monthly != null) {
      final savings = PaywallPriceFormatter.annualSavingsAmount(
        package,
        catalog.monthly!,
      );
      if (savings > 0) {
        compactSavings = PaywallPriceFormatter.formatCompactSavings(
          savings,
          samplePriceString: package.storeProduct.priceString,
          currencyCode: package.storeProduct.currencyCode,
        );
      }
    }
    return PurchaseSuccess(
      PaywallSuccessData(
        package: package,
        tier: tier,
        expirationDate: expirationDate,
        savingsCompactAmount: compactSavings,
      ),
      alreadyActive: alreadyActive,
    );
  }

  @visibleForTesting
  static bool isSameActivePlan({
    required EntitlementInfo? entitlement,
    required Package targetPackage,
  }) {
    if (entitlement == null || !entitlement.isActive) return false;
    final currentBase = entitlement.productIdentifier.split(':').first;
    final targetBase = targetPackage.storeProduct.identifier.split(':').first;
    return currentBase.isNotEmpty && currentBase == targetBase;
  }

  @visibleForTesting
  static GoogleProductChangeInfo? buildGoogleProductChangeInfo({
    required String currentProductIdentifier,
    required bool isActive,
    required bool willRenew,
    required Package targetPackage,
  }) {
    if (!isActive || !willRenew) return null;
    final currentBase = currentProductIdentifier.split(':').first;
    final targetBase = targetPackage.storeProduct.identifier.split(':').first;
    if (currentProductIdentifier.isEmpty ||
        currentProductIdentifier == targetPackage.storeProduct.identifier ||
        currentBase == targetBase) {
      return null;
    }
    // Google Play does not allow subscription replacement / time proration
    // into prepaid plans — treat prepaid target as a direct purchase.
    if (PaywallPriceFormatter.isPrepaid(targetPackage)) {
      return null;
    }
    return GoogleProductChangeInfo(
      currentProductIdentifier,
      prorationMode: GoogleProrationMode.immediateWithTimeProration,
    );
  }

  DateTime _fallbackExpiryForTier(PaywallPlanTier tier) {
    final now = DateTime.now();
    return switch (tier) {
      PaywallPlanTier.annual => now.add(const Duration(days: 365)),
      PaywallPlanTier.monthly => now.add(const Duration(days: 30)),
      PaywallPlanTier.weekly => now.add(const Duration(days: 7)),
      PaywallPlanTier.dayPass => now.add(const Duration(hours: 24)),
    };
  }

  @override
  Future<bool> restorePurchases() async {
    final info = await Purchases.restorePurchases();
    return info.entitlements.all[kJobHunterEntitlementId]?.isActive ?? false;
  }
}

class PaywallUiState {
  final PaywallCatalog catalog;
  final PaywallPlanTier selectedMainTier;
  final PaywallPlanTier selectedDownsellTier;
  final bool isBusy;
  final bool hasShownDownsell;
  final bool hasShownSpin;
  final bool isAlreadySubscribed;
  final PaywallSuccessData? successData;

  const PaywallUiState({
    required this.catalog,
    required this.selectedMainTier,
    required this.selectedDownsellTier,
    this.isBusy = false,
    this.hasShownDownsell = false,
    this.hasShownSpin = false,
    this.isAlreadySubscribed = false,
    this.successData,
  });

  bool get isAnnualSelected => selectedMainTier == PaywallPlanTier.annual;

  Package? get activeMainPackage => switch (selectedMainTier) {
    PaywallPlanTier.annual => catalog.annual ?? catalog.monthly,
    PaywallPlanTier.monthly => catalog.monthly ?? catalog.annual,
    _ => catalog.annual ?? catalog.monthly,
  };

  Package? get activeDownsellPackage => switch (selectedDownsellTier) {
    PaywallPlanTier.weekly => catalog.weekly ?? catalog.dayPass,
    PaywallPlanTier.dayPass => catalog.dayPass ?? catalog.weekly,
    _ => catalog.weekly ?? catalog.dayPass,
  };

  bool get canShowDownsell =>
      !hasShownDownsell && !isAlreadySubscribed && catalog.hasDownsellPlans;

  PaywallUiState copyWith({
    PaywallCatalog? catalog,
    PaywallPlanTier? selectedMainTier,
    PaywallPlanTier? selectedDownsellTier,
    bool? isBusy,
    bool? hasShownDownsell,
    bool? hasShownSpin,
    bool? isAlreadySubscribed,
    PaywallSuccessData? successData,
  }) {
    return PaywallUiState(
      catalog: catalog ?? this.catalog,
      selectedMainTier: selectedMainTier ?? this.selectedMainTier,
      selectedDownsellTier: selectedDownsellTier ?? this.selectedDownsellTier,
      isBusy: isBusy ?? this.isBusy,
      hasShownDownsell: hasShownDownsell ?? this.hasShownDownsell,
      hasShownSpin: hasShownSpin ?? this.hasShownSpin,
      isAlreadySubscribed: isAlreadySubscribed ?? this.isAlreadySubscribed,
      successData: successData ?? this.successData,
    );
  }
}

class PaywallController extends ChangeNotifier {
  final PaywallGateway _gateway;
  final AnalyticsService _analytics;
  final VoidCallback _onEntitlementUnlocked;
  final PaywallSource source;
  final String? templateId;

  PaywallUiState _state;
  PaywallUiState get state => _state;
  bool _disposed = false;

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  void _safeNotify() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  PaywallController({
    required PaywallCatalog catalog,
    required PaywallGateway gateway,
    required AnalyticsService analytics,
    required VoidCallback onEntitlementUnlocked,
    required this.source,
    this.templateId,
    bool isAlreadySubscribed = false,
  }) : _gateway = gateway,
       _analytics = analytics,
       _onEntitlementUnlocked = onEntitlementUnlocked,
       _state = PaywallUiState(
         catalog: catalog,
         selectedMainTier: catalog.annual != null
             ? PaywallPlanTier.annual
             : PaywallPlanTier.monthly,
         selectedDownsellTier: catalog.weekly != null
             ? PaywallPlanTier.weekly
             : PaywallPlanTier.dayPass,
         isAlreadySubscribed: isAlreadySubscribed,
       ) {
    _analytics.trackPaywallOpened(
      source: source.name,
      templateId: templateId,
      offeringId: catalog.mainOfferingId,
      defaultTier: _state.selectedMainTier.name,
    );
  }

  void setAlreadySubscribed(bool value) {
    if (_state.isAlreadySubscribed == value) return;
    _state = _state.copyWith(isAlreadySubscribed: value);
    _safeNotify();
  }

  void setAnnual(bool annual) {
    if (_state.isBusy) return;
    final nextTier = annual ? PaywallPlanTier.annual : PaywallPlanTier.monthly;
    if (annual && _state.catalog.annual == null) return;
    if (!annual && _state.catalog.monthly == null) return;
    if (_state.selectedMainTier == nextTier) return;

    _state = _state.copyWith(selectedMainTier: nextTier);
    _safeNotify();

    _analytics.trackPaywallPlanToggled(
      tier: nextTier.name,
      source: source.name,
    );
  }

  void selectDownsellTier(PaywallPlanTier tier) {
    if (_state.isBusy) return;
    if (tier == PaywallPlanTier.weekly && _state.catalog.weekly == null) return;
    if (tier == PaywallPlanTier.dayPass && _state.catalog.dayPass == null) {
      return;
    }
    if (_state.selectedDownsellTier == tier) return;

    _state = _state.copyWith(selectedDownsellTier: tier);
    _safeNotify();

    _analytics.trackPaywallPlanToggled(
      tier: tier.name,
      source: '${source.name}_downsell',
    );
  }

  void markSpinShown() {
    if (_state.hasShownSpin) return;
    _state = _state.copyWith(hasShownSpin: true);
    _safeNotify();
  }

  Future<bool> applyPromoOffering(String offeringId) async {
    try {
      final promoCatalog = await _gateway.fetchCatalog(
        promoOfferingId: offeringId,
      );
      if (_disposed || promoCatalog.isEmpty) return false;
      _state = _state.copyWith(catalog: promoCatalog);
      _safeNotify();
      return true;
    } catch (_) {
      return false;
    }
  }

  void revertToAnchorCatalog() {
    if (!_state.catalog.hasPromo) return;
    _state = _state.copyWith(catalog: _state.catalog.revertToAnchor());
    _safeNotify();
    _analytics.trackPromoExpired(surface: 'paywall');
  }

  void markDownsellShown() {
    if (_state.hasShownDownsell) return;
    _state = _state.copyWith(hasShownDownsell: true);
    _safeNotify();
    _analytics.trackPaywallDownsellShown(
      source: source.name,
      offeringId: _state.catalog.downsellOfferingId,
    );
  }

  void recordDismissed({required bool afterDownsell}) {
    _analytics.trackPaywallDismissed(
      afterDownsell: afterDownsell,
      source: source.name,
    );
  }

  Future<PurchaseOutcome> purchase({required bool fromDownsell}) async {
    final package = fromDownsell
        ? _state.activeDownsellPackage
        : _state.activeMainPackage;
    final tier = fromDownsell
        ? _state.selectedDownsellTier
        : _state.selectedMainTier;
    if (package == null || _state.isBusy) {
      return const PurchaseCancelled();
    }

    _state = _state.copyWith(isBusy: true);
    _safeNotify();

    _analytics.trackPaywallPurchaseTapped(
      packageId: package.identifier,
      productId: package.storeProduct.identifier,
      fromDownsell: fromDownsell,
    );

    final outcome = await _gateway.purchase(
      package,
      tier: tier,
      catalog: _state.catalog,
    );
    if (_disposed) return outcome;

    switch (outcome) {
      case PurchaseSuccess(:final data, :final alreadyActive):
        _onEntitlementUnlocked();
        _analytics.trackEvent(
          alreadyActive ? 'paywall_already_active' : 'subscription_purchased',
          properties: {
            'package': package.identifier,
            'product_id': package.storeProduct.identifier,
            'tier': tier.name,
            'from_downsell': fromDownsell,
            'source': source.name,
            if (_state.catalog.activePromoOfferingId != null)
              'promo_offering_id': _state.catalog.activePromoOfferingId!,
          },
        );
        _state = _state.copyWith(isBusy: false, successData: data);
      case PurchaseCancelled():
        _analytics.trackEvent(
          'purchase_cancelled',
          properties: {
            'package': package.identifier,
            'from_downsell': fromDownsell,
          },
        );
        _state = _state.copyWith(isBusy: false);
      case PurchasePendingPayment():
        _analytics.trackEvent(
          'purchase_pending_payment',
          properties: {
            'package': package.identifier,
            'from_downsell': fromDownsell,
          },
        );
        _state = _state.copyWith(isBusy: false);
      case PurchaseFailure(:final reason):
        _analytics.trackEvent(
          'purchase_failed',
          properties: {'package': package.identifier, 'reason': reason},
        );
        _state = _state.copyWith(isBusy: false);
    }

    _safeNotify();
    return outcome;
  }

  Future<RestoreOutcome> restore() async {
    if (_state.isBusy) return RestoreOutcome.empty;
    _state = _state.copyWith(isBusy: true);
    _safeNotify();

    try {
      final restored = await _gateway.restorePurchases();
      if (_disposed) {
        return restored ? RestoreOutcome.restored : RestoreOutcome.empty;
      }
      if (restored) {
        _onEntitlementUnlocked();
      }
      _analytics.trackPaywallRestoreResult(restored: restored);
      return restored ? RestoreOutcome.restored : RestoreOutcome.empty;
    } catch (_) {
      _analytics.trackPaywallRestoreResult(restored: false);
      return RestoreOutcome.error;
    } finally {
      _state = _state.copyWith(isBusy: false);
      _safeNotify();
    }
  }
}
