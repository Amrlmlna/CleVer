import 'package:clever/core/services/analytics_service.dart';
import 'package:clever/l10n/generated/app_localizations.dart';
import 'package:clever/presentation/common/widgets/clever/clever_lottery_text.dart';
import 'package:clever/presentation/paywall/models/paywall_models.dart';
import 'package:clever/presentation/paywall/pages/paywall_page.dart';
import 'package:clever/presentation/paywall/providers/paywall_controller.dart';
import 'package:clever/presentation/paywall/widgets/downsell_sheet.dart';
import 'package:clever/presentation/paywall/widgets/pass_activated_sheet.dart';
import 'package:clever/presentation/paywall/widgets/paywall_pending_sheet.dart';
import 'package:clever/presentation/paywall/widgets/paywall_visuals.dart';
import 'package:clever/presentation/templates/providers/template_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

Package _pkg({
  required String identifier,
  required PackageType type,
  required String productId,
  required double price,
  required String priceString,
  required bool isPrepaid,
}) {
  final ctx = PresentedOfferingContext('main_v2', null, null);
  return Package(
    identifier,
    type,
    StoreProduct(
      productId,
      'Clever Pro',
      identifier,
      price,
      priceString,
      'IDR',
      defaultOption: SubscriptionOption(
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
      ),
    ),
    ctx,
  );
}

class _FakePaywallGateway implements PaywallGateway {
  final PaywallCatalog catalog;
  PurchaseOutcome nextOutcome;
  bool restoreResult = false;
  Package? lastPurchasedPackage;

  _FakePaywallGateway({required this.catalog, required this.nextOutcome});

  @override
  Future<PaywallCatalog> fetchCatalog({String? promoOfferingId}) async =>
      catalog;

  @override
  Future<PurchaseOutcome> purchase(
    Package package, {
    required PaywallPlanTier tier,
    required PaywallCatalog catalog,
  }) async {
    lastPurchasedPackage = package;
    return nextOutcome;
  }

  @override
  Future<bool> restorePurchases() async => restoreResult;
}

class _FakeAnalyticsService implements AnalyticsService {
  final List<String> events = [];
  final propertiesByEvent = <String, Map<String, Object>?>{};

  @override
  Future<void> trackEvent(
    String eventName, {
    Map<String, Object>? properties,
  }) async {
    events.add(eventName);
    propertiesByEvent[eventName] = properties;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) {
    events.add(invocation.memberName.toString());
    return Future<void>.value();
  }
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  late Package annualPkg;
  late Package monthlyPkg;
  late Package weeklyPkg;
  late Package dayPassPkg;
  late PaywallCatalog catalog;
  late _FakeAnalyticsService analytics;

  setUp(() {
    annualPkg = _pkg(
      identifier: r'$rc_annual',
      type: PackageType.annual,
      productId: 'pro_yearly:pro-yearly',
      price: 199000,
      priceString: 'Rp199.000',
      isPrepaid: true,
    );
    monthlyPkg = _pkg(
      identifier: r'$rc_monthly',
      type: PackageType.monthly,
      productId: 'pro_monthly:pro-monthly',
      price: 50000,
      priceString: 'Rp50.000',
      isPrepaid: true,
    );
    weeklyPkg = _pkg(
      identifier: r'$rc_weekly',
      type: PackageType.weekly,
      productId: 'pro_weekly:pro-weekly',
      price: 29000,
      priceString: 'Rp29.000',
      isPrepaid: false,
    );
    dayPassPkg = _pkg(
      identifier: '24h',
      type: PackageType.custom,
      productId: 'access_24h:access-24h',
      price: 12000,
      priceString: 'Rp12.000',
      isPrepaid: true,
    );
    catalog = PaywallCatalog(
      annual: annualPkg,
      monthly: monthlyPkg,
      weekly: weeklyPkg,
      dayPass: dayPassPkg,
      mainOfferingId: 'main_v2',
      downsellOfferingId: 'downsell_v2',
    );
    analytics = _FakeAnalyticsService();
  });

  test('promo tracking preserves the fallback catalog', () async {
    final controller = PaywallController(
      catalog: catalog,
      gateway: _FakePaywallGateway(
        catalog: catalog,
        nextOutcome: const PurchaseCancelled(),
      ),
      analytics: analytics,
      onEntitlementUnlocked: () {},
      source: PaywallSource.wallet,
    );
    addTearDown(controller.dispose);

    expect(await controller.applyPromoOffering('promo_max'), isTrue);
    expect(controller.state.catalog, same(catalog));
    expect(analytics.events, contains('promo_offer_apply_failed'));
  });

  test('an existing active entitlement does not emit a purchase', () async {
    final gateway = _FakePaywallGateway(
      catalog: catalog,
      nextOutcome: PurchaseSuccess(
        PaywallSuccessData(package: annualPkg, tier: PaywallPlanTier.annual),
        alreadyActive: true,
      ),
    );
    final controller = PaywallController(
      catalog: catalog,
      gateway: gateway,
      analytics: analytics,
      onEntitlementUnlocked: () {},
      source: PaywallSource.wallet,
    );
    addTearDown(controller.dispose);

    await controller.purchase(fromDownsell: false);

    expect(analytics.events, contains('paywall_already_active'));
    expect(analytics.events, isNot(contains('subscription_purchased')));
  });

  test(
    'checkout retries share one paywall and have distinct checkout IDs',
    () async {
      final controller = PaywallController(
        catalog: catalog,
        gateway: _FakePaywallGateway(
          catalog: catalog,
          nextOutcome: const PurchasePendingPayment(),
        ),
        analytics: analytics,
        onEntitlementUnlocked: () {},
        source: PaywallSource.wallet,
      );
      addTearDown(controller.dispose);
      await controller.purchase(fromDownsell: true);
      final first = analytics.propertiesByEvent['checkout_resolved']!;
      expect(first['outcome'], 'pending');
      expect(first['from_downsell'], true);
      await controller.purchase(fromDownsell: true);
      final second = analytics.propertiesByEvent['checkout_resolved']!;
      expect(second['paywall_id'], first['paywall_id']);
      expect(second['checkout_id'], isNot(first['checkout_id']));
      expect(analytics.events, isNot(contains('subscription_purchased')));
    },
  );

  test('purchase error analytics only includes the stable reason', () async {
    final gateway = _FakePaywallGateway(
      catalog: catalog,
      nextOutcome: const PurchaseFailure(
        'Store SDK error containing purchase details',
        reason: 'networkError',
      ),
    );
    final controller = PaywallController(
      catalog: catalog,
      gateway: gateway,
      analytics: analytics,
      onEntitlementUnlocked: () {},
      source: PaywallSource.wallet,
    );
    addTearDown(controller.dispose);

    await controller.purchase(fromDownsell: false);

    final failure = analytics.propertiesByEvent['purchase_failed']!;
    expect(failure['package'], annualPkg.identifier);
    expect(failure['reason'], 'networkError');
    expect(failure.toString(), isNot(contains('Store SDK error')));
    expect(failure['checkout_id'], isNotEmpty);
    expect(failure['paywall_id'], isNotEmpty);
    expect(
      failure['checkout_id'],
      analytics.propertiesByEvent['paywall_purchase_tapped']!['checkout_id'],
    );
    expect(
      analytics.propertiesByEvent['checkout_resolved']!['outcome'],
      'failed',
    );
  });

  Widget buildApp(
    WidgetTester tester, {
    required PaywallGateway gateway,
    PaywallSource source = PaywallSource.postExport,
    Size viewport = const Size(402, 874),
  }) {
    tester.view.physicalSize = viewport;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    return ProviderScope(
      overrides: [templatesProvider.overrideWith((ref) async => const [])],
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('id'),
        home: PaywallPage(
          catalog: catalog,
          source: source,
          gateway: gateway,
          analytics: analytics,
        ),
      ),
    );
  }

  testWidgets(
    'defaults to Annual and switches cleanly between Annual and Monthly',
    (tester) async {
      final gateway = _FakePaywallGateway(
        catalog: catalog,
        nextOutcome: const PurchaseCancelled(),
      );

      await tester.pumpWidget(buildApp(tester, gateway: gateway));
      await tester.pump(const Duration(milliseconds: 350));

      expect(find.textContaining('Rp199'), findsWidgets);
      expect(find.text('setara Rp16.583/bulan'), findsOneWidget);
      expect(find.text('hemat 66%'), findsOneWidget);
      expect(find.text('lanjut · Rp199.000/tahun'), findsOneWidget);

      await tester.tap(find.byKey(const Key('paywall_annual_toggle')));
      await tester.pump(const Duration(milliseconds: 350));

      expect(find.textContaining('Rp50'), findsWidgets);
      expect(find.text('Rp1.667/hari · fleksibel'), findsOneWidget);
      expect(find.text('lanjut · Rp50.000/bulan'), findsOneWidget);
      expect(
        find.text('nyalakan tahunan di atas buat hemat Rp401.000 setahun'),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'wallet source uses wallet headline and fits compact 360x640 screen without overflow',
    (tester) async {
      final gateway = _FakePaywallGateway(
        catalog: catalog,
        nextOutcome: const PurchaseCancelled(),
      );

      await tester.pumpWidget(
        buildApp(
          tester,
          gateway: gateway,
          source: PaywallSource.wallet,
          viewport: const Size(360, 640),
        ),
      );
      await tester.pump(const Duration(milliseconds: 350));

      expect(find.text('satu pass,\nsemua lamaran.'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'exit triggers DownsellSheet once, supports mingguan/24h switch & return to annual',
    (tester) async {
      final gateway = _FakePaywallGateway(
        catalog: catalog,
        nextOutcome: const PurchaseCancelled(),
      );

      await tester.pumpWidget(buildApp(tester, gateway: gateway));
      await tester.pump(const Duration(milliseconds: 350));

      await tester.tap(find.byKey(const Key('paywall_close_button')));
      await tester.pumpAndSettle();

      expect(find.byType(DownsellSheet), findsOneWidget);
      expect(find.text('ambil mingguan · Rp29.000'), findsOneWidget);

      await tester.tap(find.text('pass 24 jam'));
      await tester.pump(const Duration(milliseconds: 350));
      expect(find.text('ambil pass 24 jam · Rp12.000'), findsOneWidget);

      await tester.tap(find.text('balik ke tahunan'));
      await tester.pumpAndSettle();

      expect(find.byType(DownsellSheet), findsNothing);
      expect(find.text('lanjut · Rp199.000/tahun'), findsOneWidget);

      // Closing a second time dismisses directly without repeating downsell.
      await tester.tap(find.byKey(const Key('paywall_close_button')));
      await tester.pump(const Duration(milliseconds: 350));
      expect(find.byType(DownsellSheet), findsNothing);
    },
  );

  testWidgets(
    'successful annual purchase opens PassActivatedSheet with confetti',
    (tester) async {
      final successOutcome = PurchaseSuccess(
        PaywallSuccessData(
          package: annualPkg,
          tier: PaywallPlanTier.annual,
          expirationDate: DateTime(2027, 12, 3),
          savingsCompactAmount: 'Rp401rb',
        ),
      );
      final gateway = _FakePaywallGateway(
        catalog: catalog,
        nextOutcome: successOutcome,
      );

      await tester.pumpWidget(buildApp(tester, gateway: gateway));
      await tester.pump(const Duration(milliseconds: 350));

      await tester.tap(find.text('lanjut · Rp199.000/tahun'));
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.byType(PassActivatedSheet), findsOneWidget);
      expect(find.byType(PaywallConfettiOverlay), findsOneWidget);
      expect(find.text('✓ pass aktif'), findsOneWidget);
      expect(find.text('selamat, kamu sekarang Pro.'), findsOneWidget);
      expect(find.text('hemat Rp401rb'), findsOneWidget);
      expect(find.text('download cv-ku sekarang'), findsOneWidget);
      expect(find.text('lihat riwayat transaksi'), findsOneWidget);
      expect(
        analytics.events.where((event) => event == 'subscription_purchased'),
        hasLength(1),
      );
      expect(analytics.events, isNot(contains('paywall_interaction')));
    },
  );

  testWidgets('pending payment shows PaywallPendingSheet', (tester) async {
    final gateway = _FakePaywallGateway(
      catalog: catalog,
      nextOutcome: const PurchasePendingPayment(),
    );

    await tester.pumpWidget(buildApp(tester, gateway: gateway));
    await tester.pump(const Duration(milliseconds: 350));

    await tester.tap(find.text('lanjut · Rp199.000/tahun'));
    await tester.pumpAndSettle();

    expect(find.byType(PaywallPendingSheet), findsOneWidget);
    expect(find.text('menunggu pembayaran'), findsOneWidget);
    expect(find.text('pembayaranmu lagi diproses.'), findsOneWidget);
  });

  testWidgets(
    'annual toggle spins price, subline, CTA, and billing line with CleverLotterySwitcher without overflow',
    (tester) async {
      final gateway = _FakePaywallGateway(
        catalog: catalog,
        nextOutcome: const PurchaseCancelled(),
      );

      await tester.pumpWidget(
        buildApp(tester, gateway: gateway, viewport: const Size(360, 640)),
      );
      await tester.pump(const Duration(milliseconds: 350));

      expect(find.byType(CleverLotterySwitcher), findsNWidgets(4));

      final toggle = find.byKey(const Key('paywall_annual_toggle'));
      await tester.ensureVisible(toggle);
      await tester.pump();

      // Switch Annual -> Monthly: mid-spin renders ShaderMask fade reel.
      await tester.tap(toggle);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 120));
      expect(
        find.descendant(
          of: find.byType(CleverLotterySwitcher),
          matching: find.byType(ShaderMask),
        ),
        findsWidgets,
      );
      expect(tester.takeException(), isNull);

      // Settle past 340ms spinDuration and flush the completion rebuild.
      await tester.pump(const Duration(milliseconds: 250));
      await tester.pump();
      expect(
        find.descendant(
          of: find.byType(CleverLotterySwitcher),
          matching: find.byType(ShaderMask),
        ),
        findsNothing,
      );
      expect(find.textContaining('Rp50'), findsWidgets);
      expect(find.text('lanjut · Rp50.000/bulan'), findsOneWidget);
      expect(tester.takeException(), isNull);

      // Switch Monthly -> Annual: mid-spin active, then settles back to Annual.
      await tester.tap(toggle);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 120));
      expect(
        find.descendant(
          of: find.byType(CleverLotterySwitcher),
          matching: find.byType(ShaderMask),
        ),
        findsWidgets,
      );
      expect(tester.takeException(), isNull);

      await tester.pump(const Duration(milliseconds: 250));
      await tester.pump();
      expect(
        find.descendant(
          of: find.byType(CleverLotterySwitcher),
          matching: find.byType(ShaderMask),
        ),
        findsNothing,
      );
      expect(find.textContaining('Rp199'), findsWidgets);
      expect(find.text('lanjut · Rp199.000/tahun'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
