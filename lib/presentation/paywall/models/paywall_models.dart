import 'package:intl/intl.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

enum PaywallSource {
  postExport,
  templateLocked,
  wallet,
  exportLimit402,
  coverLetterGate,
}

enum ExportPromptKind { remaining, exhausted, deviceLimit }

enum ExportPromptAction { seeProPlans, openSpin, dismissed }

/// Presentation state for the export quota / Pro conversion prompt modal.
class ExportPromptState {
  final ExportPromptKind kind;
  final int? remainingCount;
  final String? attemptId;

  const ExportPromptState.remaining(int count, {this.attemptId})
    : kind = ExportPromptKind.remaining,
      remainingCount = count;

  const ExportPromptState.exhausted({this.attemptId})
    : kind = ExportPromptKind.exhausted,
      remainingCount = null;

  const ExportPromptState.deviceLimit({this.attemptId})
    : kind = ExportPromptKind.deviceLimit,
      remainingCount = null;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ExportPromptState &&
          runtimeType == other.runtimeType &&
          kind == other.kind &&
          remainingCount == other.remainingCount;

  @override
  int get hashCode => Object.hash(kind, remainingCount);

  @override
  String toString() =>
      'ExportPromptState(kind: ${kind.name}, remainingCount: $remainingCount)';
}

enum PaywallPlanTier { annual, monthly, weekly, dayPass }

enum PaywallResultAction { dismissed, purchasedDownload, purchasedOpenWallet }

enum RestoreOutcome { restored, empty, error }

/// Resolved RevenueCat packages mapped onto Clever's v2.0 subscription ladder.
class PaywallCatalog {
  final Package? annual;
  final Package? monthly;
  final Package? weekly;
  final Package? dayPass;
  final Package? anchorAnnual;
  final Package? anchorMonthly;
  final Package? anchorWeekly;
  final Package? anchorDayPass;
  final String? mainOfferingId;
  final String? downsellOfferingId;
  final String? activePromoOfferingId;

  const PaywallCatalog({
    this.annual,
    this.monthly,
    this.weekly,
    this.dayPass,
    this.anchorAnnual,
    this.anchorMonthly,
    this.anchorWeekly,
    this.anchorDayPass,
    this.mainOfferingId,
    this.downsellOfferingId,
    this.activePromoOfferingId,
  });

  bool get hasMainPlans => annual != null || monthly != null;
  bool get hasDownsellPlans => weekly != null || dayPass != null;
  bool get isEmpty => !hasMainPlans && !hasDownsellPlans;
  bool get hasPromo => activePromoOfferingId != null;

  factory PaywallCatalog.withPromo({
    required PaywallCatalog anchor,
    required Offering promo,
  }) {
    final promoAnnual = _findPackage(promo, _isAnnual);
    final promoMonthly = _findPackage(promo, _isMonthly);
    final promoWeekly = _findPackage(promo, _isWeekly);
    final promoDayPass = _findPackage(promo, _isDayPass);

    return PaywallCatalog(
      annual: promoAnnual ?? anchor.annual,
      monthly: promoMonthly ?? anchor.monthly,
      weekly: promoWeekly ?? anchor.weekly,
      dayPass: promoDayPass ?? anchor.dayPass,
      anchorAnnual: anchor.anchorAnnual ?? anchor.annual,
      anchorMonthly: anchor.anchorMonthly ?? anchor.monthly,
      anchorWeekly: anchor.anchorWeekly ?? anchor.weekly,
      anchorDayPass: anchor.anchorDayPass ?? anchor.dayPass,
      mainOfferingId: promo.identifier,
      downsellOfferingId: promo.identifier,
      activePromoOfferingId: promo.identifier,
    );
  }

  PaywallCatalog revertToAnchor() {
    if (!hasPromo) return this;
    return PaywallCatalog(
      annual: anchorAnnual ?? annual,
      monthly: anchorMonthly ?? monthly,
      weekly: anchorWeekly ?? weekly,
      dayPass: anchorDayPass ?? dayPass,
      mainOfferingId: mainOfferingId,
      downsellOfferingId: downsellOfferingId,
    );
  }

  factory PaywallCatalog.fromOfferings({
    Offering? mainOffering,
    Offering? downsellOffering,
    Offering? fallbackOffering,
  }) {
    final effectiveMain = mainOffering ?? fallbackOffering;
    final effectiveDownsell = downsellOffering ?? fallbackOffering;

    final annual =
        _findPackage(effectiveMain, _isAnnual) ??
        _findPackage(fallbackOffering, _isAnnual);
    final monthly =
        _findPackage(effectiveMain, _isMonthly) ??
        _findPackage(fallbackOffering, _isMonthly);
    final weekly =
        _findPackage(effectiveDownsell, _isWeekly) ??
        _findPackage(fallbackOffering, _isWeekly);
    final dayPass =
        _findPackage(effectiveDownsell, _isDayPass) ??
        _findPackage(fallbackOffering, _isDayPass);

    return PaywallCatalog(
      annual: annual,
      monthly: monthly,
      weekly: weekly,
      dayPass: dayPass,
      mainOfferingId: effectiveMain?.identifier,
      downsellOfferingId: effectiveDownsell?.identifier,
    );
  }

  static Package? _findPackage(
    Offering? offering,
    bool Function(Package package, String id) predicate,
  ) {
    if (offering == null) return null;
    for (final package in offering.availablePackages) {
      final id = '${package.identifier} ${package.storeProduct.identifier}'
          .toLowerCase();
      if (_isDiscontinued(id)) continue;
      if (predicate(package, id)) return package;
    }
    return null;
  }

  static bool _isDiscontinued(String id) =>
      id.contains('lifetime') || id.contains('selamanya') || id.contains('3d');

  static bool _isAnnual(Package p, String id) =>
      p.packageType == PackageType.annual ||
      id.contains('annual') ||
      id.contains('yearly') ||
      id.contains('tahun');

  static bool _isMonthly(Package p, String id) =>
      p.packageType == PackageType.monthly ||
      id.contains('monthly') ||
      id.contains('bulan');

  static bool _isWeekly(Package p, String id) =>
      p.packageType == PackageType.weekly ||
      id.contains('weekly') ||
      id.contains('minggu');

  static bool _isDayPass(Package p, String id) =>
      id.contains('24h') || id.contains('daily') || id.contains('24 jam');
}

class PaywallSuccessData {
  final Package package;
  final PaywallPlanTier tier;
  final DateTime? expirationDate;
  final String? savingsCompactAmount;

  const PaywallSuccessData({
    required this.package,
    required this.tier,
    this.expirationDate,
    this.savingsCompactAmount,
  });
}

sealed class PurchaseOutcome {
  const PurchaseOutcome();
}

final class PurchaseSuccess extends PurchaseOutcome {
  final PaywallSuccessData data;
  final String? transactionRef;
  final bool alreadyActive;

  const PurchaseSuccess(
    this.data, {
    this.alreadyActive = false,
    this.transactionRef,
  });
}

final class PurchaseCancelled extends PurchaseOutcome {
  const PurchaseCancelled();
}

final class PurchasePendingPayment extends PurchaseOutcome {
  const PurchasePendingPayment();
}

final class PurchaseFailure extends PurchaseOutcome {
  final String message;
  final String reason;

  const PurchaseFailure(this.message, {this.reason = 'unexpected'});
}

/// Pricing calculations & formatting helpers matching the Figma paywall typography.
abstract final class PaywallPriceFormatter {
  static const _zeroDecimalCurrencies = {'IDR', 'JPY', 'KRW', 'VND'};

  /// Removes extraneous whitespace between `Rp` and digits (`"Rp 199.000"` → `"Rp199.000"`).
  static String normalizeDisplayPrice(String priceString) {
    return priceString.trim().replaceFirst(RegExp(r'^Rp[\s\u00A0]+'), 'Rp');
  }

  /// Splits `"Rp199.000"` → `("Rp199", ".000")` or `"$9.99"` → `("$9", ".99")`.
  static (String major, String minor) splitPrice(String priceString) {
    final normalized = normalizeDisplayPrice(priceString);
    final idrMatch = RegExp(
      r'^(.+?)([.,]000)(?:[.,]00)?$',
    ).firstMatch(normalized);
    if (idrMatch != null) {
      return (idrMatch.group(1)!, idrMatch.group(2)!);
    }

    final decimalMatch = RegExp(r'^(.+?)([.,]\d{2})$').firstMatch(normalized);
    if (decimalMatch != null) {
      return (decimalMatch.group(1)!, decimalMatch.group(2)!);
    }

    return (normalized, '');
  }

  static String formatCurrency(
    double amount, {
    required String samplePriceString,
    required String currencyCode,
  }) {
    final normalizedSample = normalizeDisplayPrice(samplePriceString);
    final prefix = normalizedSample.replaceFirst(RegExp(r'[\d].*$'), '').trim();
    final upperCode = currencyCode.toUpperCase();
    final isZeroDecimal =
        _zeroDecimalCurrencies.contains(upperCode) || prefix == 'Rp';

    if (isZeroDecimal) {
      final rounded = amount.round();
      final digits = _formatThousands(rounded);
      final unit = prefix.isNotEmpty ? prefix : upperCode;
      return '$unit$digits';
    }

    final symbol = prefix.isNotEmpty ? prefix : '$upperCode ';
    return NumberFormat.currency(
      symbol: symbol,
      decimalDigits: 2,
    ).format(amount);
  }

  static String formatCompactSavings(
    double amount, {
    required String samplePriceString,
    required String currencyCode,
  }) {
    final normalizedSample = normalizeDisplayPrice(samplePriceString);
    final isIdr =
        currencyCode.toUpperCase() == 'IDR' ||
        normalizedSample.startsWith('Rp');
    if (isIdr && amount >= 10000) {
      return 'Rp${(amount / 1000).round()}rb';
    }
    return formatCurrency(
      amount,
      samplePriceString: samplePriceString,
      currencyCode: currencyCode,
    );
  }

  static int savingsPercent(Package annual, Package monthly) {
    final yearlyBaseline = monthly.storeProduct.price * 12;
    if (yearlyBaseline <= 0) return 0;
    final ratio = 1 - (annual.storeProduct.price / yearlyBaseline);
    return (ratio * 100).floor().clamp(0, 99);
  }

  static double annualSavingsAmount(Package annual, Package monthly) {
    final diff = monthly.storeProduct.price * 12 - annual.storeProduct.price;
    return diff > 0 ? diff : 0;
  }

  static double perApplicationCost(Package annual, int applicationsPerDay) {
    final safeAppsPerDay = applicationsPerDay.clamp(10, 100);
    return annual.storeProduct.price / (safeAppsPerDay * 365);
  }

  /// Returns an integer discount percentage only when [anchor] is strictly more
  /// expensive than [active] (guards Stage-1 IDR parity against showing 0%).
  static int? discountPercentFor(Package? anchor, Package? active) {
    if (anchor == null || active == null) return null;
    final anchorPrice = anchor.storeProduct.price;
    final activePrice = active.storeProduct.price;
    if (anchorPrice <= 0 || anchorPrice <= activePrice) return null;
    return (((anchorPrice - activePrice) / anchorPrice) * 100).round().clamp(
      1,
      99,
    );
  }

  static bool hasMeaningfulDiscount(Package? anchor, Package? active) =>
      discountPercentFor(anchor, active) != null;

  static bool isPrepaid(Package package) {
    final option = package.storeProduct.defaultOption;
    if (option != null && option.isPrepaid) return true;
    final id = '${package.identifier} ${package.storeProduct.identifier}'
        .toLowerCase();
    return id.contains('24h') || id.contains('daily');
  }

  static String _formatThousands(int value) {
    final negative = value < 0;
    final s = value.abs().toString();
    final buf = StringBuffer();
    for (var i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buf.write('.');
      buf.write(s[i]);
    }
    return negative ? '-$buf' : buf.toString();
  }
}
