import 'package:clever/presentation/paywall/models/paywall_models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

Package _makePackage({
  required String identifier,
  required PackageType type,
  required String productId,
  required double price,
  required String priceString,
  String offeringId = 'subs',
  String currencyCode = 'IDR',
  bool? isPrepaid,
}) {
  final ctx = PresentedOfferingContext(offeringId, null, null);
  final option = isPrepaid == null
      ? null
      : SubscriptionOption(
          'opt_$productId',
          productId,
          productId,
          const [],
          const [],
          true,
          null,
          isPrepaid,
          null,
          null,
          null,
          ctx,
          null,
        );
  return Package(
    identifier,
    type,
    StoreProduct(
      productId,
      'Clever Pro',
      identifier,
      price,
      priceString,
      currencyCode,
      defaultOption: option,
    ),
    ctx,
  );
}

void main() {
  group('PaywallCatalog.fromOfferings', () {
    final annualPkg = _makePackage(
      identifier: r'$rc_annual',
      type: PackageType.annual,
      productId: 'pro_yearly:pro-yearly',
      price: 199000,
      priceString: 'Rp199.000',
      offeringId: 'main_v2',
      isPrepaid: true,
    );
    final monthlyPkg = _makePackage(
      identifier: r'$rc_monthly',
      type: PackageType.monthly,
      productId: 'pro_monthly:pro-monthly',
      price: 50000,
      priceString: 'Rp50.000',
      offeringId: 'main_v2',
      isPrepaid: true,
    );
    final weeklyPkg = _makePackage(
      identifier: r'$rc_weekly',
      type: PackageType.weekly,
      productId: 'pro_weekly:pro-weekly',
      price: 29000,
      priceString: 'Rp29.000',
      offeringId: 'downsell_v2',
      isPrepaid: false,
    );
    final dayPassPkg = _makePackage(
      identifier: '24h',
      type: PackageType.custom,
      productId: 'access_24h:access-24h',
      price: 12000,
      priceString: 'Rp12.000',
      offeringId: 'downsell_v2',
      isPrepaid: true,
    );
    final lifetimePkg = _makePackage(
      identifier: r'$rc_lifetime',
      type: PackageType.lifetime,
      productId: 'pro_lifetime',
      price: 599000,
      priceString: 'Rp599.000',
    );
    final threeDayPkg = _makePackage(
      identifier: '3d',
      type: PackageType.custom,
      productId: 'access_3d:access-3d',
      price: 19000,
      priceString: 'Rp19.000',
    );

    test('resolves placements and exposes main + downsell tiers', () {
      final mainOffering = Offering(
        'main_v2',
        'Main v2',
        const {},
        [annualPkg, monthlyPkg, lifetimePkg],
      );
      final downsellOffering = Offering(
        'downsell_v2',
        'Downsell v2',
        const {},
        [weeklyPkg, dayPassPkg, threeDayPkg],
      );

      final catalog = PaywallCatalog.fromOfferings(
        mainOffering: mainOffering,
        downsellOffering: downsellOffering,
      );

      expect(catalog.annual, annualPkg);
      expect(catalog.monthly, monthlyPkg);
      expect(catalog.weekly, weeklyPkg);
      expect(catalog.dayPass, dayPassPkg);
      expect(catalog.mainOfferingId, 'main_v2');
      expect(catalog.downsellOfferingId, 'downsell_v2');
      expect(catalog.hasMainPlans, isTrue);
      expect(catalog.hasDownsellPlans, isTrue);
    });

    test(
      'falls back cleanly to single legacy subs offering while dropping lifetime & 3d',
      () {
        final subsOffering = Offering(
          'subs',
          'Default',
          const {},
          [lifetimePkg, monthlyPkg, weeklyPkg, annualPkg, dayPassPkg, threeDayPkg],
        );

        final catalog = PaywallCatalog.fromOfferings(
          fallbackOffering: subsOffering,
        );

        expect(catalog.annual, annualPkg);
        expect(catalog.monthly, monthlyPkg);
        expect(catalog.weekly, weeklyPkg);
        expect(catalog.dayPass, dayPassPkg);
        expect(catalog.mainOfferingId, 'subs');
        expect(catalog.downsellOfferingId, 'subs');
      },
    );
  });

  group('PaywallPriceFormatter', () {
    final annualPkg = _makePackage(
      identifier: r'$rc_annual',
      type: PackageType.annual,
      productId: 'pro_yearly:pro-yearly',
      price: 199000,
      priceString: 'Rp 199.000',
      isPrepaid: true,
    );
    final monthlyPkg = _makePackage(
      identifier: r'$rc_monthly',
      type: PackageType.monthly,
      productId: 'pro_monthly:pro-monthly',
      price: 50000,
      priceString: 'Rp50.000',
      isPrepaid: false,
    );

    test('splits IDR and USD prices cleanly', () {
      expect(PaywallPriceFormatter.splitPrice('Rp199.000'), ('Rp199', '.000'));
      expect(PaywallPriceFormatter.splitPrice('Rp 50.000'), ('Rp50', '.000'));
      expect(PaywallPriceFormatter.splitPrice(r'$9.99'), (r'$9', '.99'));
    });

    test('computes IDR savings percent, compact savings, and per-app cost', () {
      expect(
        PaywallPriceFormatter.savingsPercent(annualPkg, monthlyPkg),
        66,
      );

      final savings = PaywallPriceFormatter.annualSavingsAmount(
        annualPkg,
        monthlyPkg,
      );
      expect(savings, 401000);
      expect(
        PaywallPriceFormatter.formatCurrency(
          savings,
          samplePriceString: annualPkg.storeProduct.priceString,
          currencyCode: 'IDR',
        ),
        'Rp401.000',
      );
      expect(
        PaywallPriceFormatter.formatCompactSavings(
          savings,
          samplePriceString: annualPkg.storeProduct.priceString,
          currencyCode: 'IDR',
        ),
        'Rp401rb',
      );

      final equivMonthly = PaywallPriceFormatter.formatCurrency(
        annualPkg.storeProduct.price / 12,
        samplePriceString: annualPkg.storeProduct.priceString,
        currencyCode: 'IDR',
      );
      expect(equivMonthly, 'Rp16.583');

      final perApp = PaywallPriceFormatter.formatCurrency(
        PaywallPriceFormatter.perApplicationCost(annualPkg, 10),
        samplePriceString: annualPkg.storeProduct.priceString,
        currencyCode: 'IDR',
      );
      expect(perApp, 'Rp55');
    });

    test('detects prepaid vs auto-renewing plans safely', () {
      expect(PaywallPriceFormatter.isPrepaid(annualPkg), isTrue);
      expect(PaywallPriceFormatter.isPrepaid(monthlyPkg), isFalse);
    });
  });
}
