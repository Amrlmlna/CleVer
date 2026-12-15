import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:uuid/uuid.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

import '../../../core/services/analytics_service.dart';
import '../models/paywall_models.dart';
import '../models/promo_spin_models.dart';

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
          transactionRef: _transactionRef(result),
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

  String? _transactionRef(PurchaseResult result) {
    try {
      final id = result.storeTransaction.transactionIdentifier;
      if (id.isEmpty) return null;
      return sha256.convert(utf8.encode(id)).toString();
    } catch (_) {
      // Missing attribution must never turn a valid entitlement into a failure.
      return null;
    }
  }

  PurchaseSuccess _buildSuccessOutcome({
    required Package package,
    required PaywallPlanTier tier,
    required PaywallCatalog catalog,
    required DateTime expirationDate,
    String? transactionRef,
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
      transactionRef: transactionRef,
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
    this.spin,
  }) : _gateway = gateway,
       _analytics = AnalyticsService.scoped(analytics, {
         'paywall_id': const Uuid().v4(),
         'source': source.name,
         'monetization_version': 2,
         if (templateId != null) 'template_id': templateId,
       }),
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

  AnalyticsService get analytics => _analytics;
  PromoSpinState? spin;
  bool downsellVisible = false;

  Map<String, Object> priceFields(bool downsell) {
    final catalog = _state.catalog;
    final package = downsell
        ? _state.activeDownsellPackage
        : _state.activeMainPackage;
    final tier = downsell
        ? _state.selectedDownsellTier
        : _state.selectedMainTier;
    final anchor = switch (tier) {
      PaywallPlanTier.annual => catalog.anchorAnnual,
      PaywallPlanTier.monthly => catalog.anchorMonthly,
      PaywallPlanTier.weekly => catalog.anchorWeekly,
      PaywallPlanTier.dayPass => catalog.anchorDayPass,
    };
    final price = package?.storeProduct;
    final comparable =
        anchor != null &&
        price != null &&
        price.price.isFinite &&
        anchor.storeProduct.price.isFinite &&
        anchor.storeProduct.currencyCode == price.currencyCode;
    final discount = comparable
        ? PaywallPriceFormatter.discountPercentFor(anchor, package)
        : null;
    final promo = catalog.activePromoOfferingId;
    final kind = promo == null
        ? (spin?.isActive == true ? 'fallback' : 'standard')
        : discount == null
        ? 'fallback'
        : 'discounted';
    return {
      ...?spin?.analyticsFields,
      'source': source.name,
      'tier': tier.name,
      'from_downsell': downsell,
      'price_kind': kind,
      'actual_discount_percent': discount ?? 0,
      if (promo != null) 'promo_offering_id': promo,
      if (package != null) 'package_id': package.identifier,
      if (price != null) ...{
        'product_id': price.identifier,
        'offered_price': price.price,
        'currency': price.currencyCode,
        if (comparable || promo == null)
          'anchor_price': comparable ? anchor.storeProduct.price : price.price,
      },
    };
  }

  void priceViewed({bool downsell = false}) {
    if (_disposed) return;
    final fields = priceFields(downsell);
    if (!fields.containsKey('product_id')) return;
    _analytics.trackEvent('paywall_price_viewed', properties: fields);
    if (fields['price_kind'] == 'discounted') {
      _analytics.trackEvent('promo_price_viewed', properties: fields);
    } else if (fields['price_kind'] == 'fallback') {
      _analytics.trackEvent(
        'promo_offer_apply_failed',
        properties: {...fields, 'reason': 'missing_or_undiscounted_plan'},
      );
    }
  }

  void notePromoCatalog(String requested, {String? failure}) {
    final applied =
        failure == null && _state.catalog.activePromoOfferingId == requested;
    _analytics.trackEvent(
      applied ? 'promo_offer_applied' : 'promo_offer_apply_failed',
      properties: {
        ...?spin?.analyticsFields,
        'requested_offering': requested,
        if (!applied) 'reason': failure ?? 'offering_unavailable',
      },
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

    priceViewed();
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

    priceViewed(downsell: true);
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
      if (_disposed || promoCatalog.isEmpty) {
        notePromoCatalog(
          offeringId,
          failure: _disposed ? 'route_closed' : 'offering_unavailable',
        );
        return false;
      }
      _state = _state.copyWith(catalog: promoCatalog);
      notePromoCatalog(offeringId);
      _safeNotify();
      return true;
    } catch (_) {
      notePromoCatalog(offeringId, failure: 'catalog_error');
      return false;
    }
  }

  void revertToAnchorCatalog() {
    if (!_state.catalog.hasPromo) return;
    _state = _state.copyWith(catalog: _state.catalog.revertToAnchor());
    _safeNotify();
    spin = spin?.markExpired();
    _analytics.trackEvent(
      'promo_expired',
      properties: {...?spin?.analyticsFields, 'surface': 'paywall'},
    );
    priceViewed(downsell: downsellVisible);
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

    final fields = {
      ...priceFields(fromDownsell),
      'package': package.identifier,
      'checkout_id': const Uuid().v4(),
    };
    _analytics.trackEvent('paywall_purchase_tapped', properties: fields);
    final watch = Stopwatch()..start();
    final outcome = await _gateway.purchase(
      package,
      tier: tier,
      catalog: _state.catalog,
    );
    if (_disposed) return outcome;
    if (outcome is PurchaseSuccess) _onEntitlementUnlocked();

    final (event, result) = switch (outcome) {
      PurchaseSuccess(alreadyActive: true) => (
        'paywall_already_active',
        'already_active',
      ),
      PurchaseSuccess() => ('subscription_purchased', 'purchased'),
      PurchaseCancelled() => ('purchase_cancelled', 'cancelled'),
      PurchasePendingPayment() => ('purchase_pending_payment', 'pending'),
      PurchaseFailure() => ('purchase_failed', 'failed'),
    };
    final resolved = <String, Object>{
      ...fields,
      'outcome': result,
      'elapsed_ms': watch.elapsedMilliseconds,
      if (outcome is PurchaseFailure) 'reason': outcome.reason,
      if (outcome is PurchaseSuccess && outcome.transactionRef != null)
        'transaction_ref': outcome.transactionRef!,
    };
    _analytics.trackEvent(event, properties: resolved);
    _analytics.trackEvent('checkout_resolved', properties: resolved);
    if (result == 'purchased') {
      _analytics.trackEvent('entitlement_activated', properties: resolved);
    }
    if (outcome is PurchaseSuccess) {
      _state = _state.copyWith(isBusy: false, successData: outcome.data);
    } else {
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
      _analytics.trackEvent(
        'paywall_restore_result',
        properties: {
          'restored': restored,
          'outcome': restored ? 'restored' : 'empty',
        },
      );
      return restored ? RestoreOutcome.restored : RestoreOutcome.empty;
    } catch (_) {
      _analytics.trackEvent(
        'paywall_restore_result',
        properties: {'restored': false, 'outcome': 'error'},
      );
      return RestoreOutcome.error;
    } finally {
      _state = _state.copyWith(isBusy: false);
      _safeNotify();
    }
  }
}
