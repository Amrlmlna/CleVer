import 'dart:math' as math;

import 'package:clever/l10n/generated/app_localizations.dart';
import 'package:clever/presentation/paywall/models/paywall_models.dart';
import 'package:clever/presentation/paywall/models/promo_spin_models.dart';
import 'package:clever/presentation/paywall/providers/promo_spin_provider.dart';
import 'package:clever/presentation/paywall/widgets/export_pro_prompt_dialog.dart';
import 'package:clever/presentation/paywall/widgets/spin_offer_sheet.dart';
import 'package:clever/presentation/paywall/widgets/spin_wheel_painter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

Package _pkg({
  required String identifier,
  required PackageType type,
  required String productId,
  required double price,
  required String priceString,
  String offeringId = 'subs',
}) {
  final ctx = PresentedOfferingContext(offeringId, null, null);
  return Package(
    identifier,
    type,
    StoreProduct(productId, 'Clever Pro', identifier, price, priceString, 'IDR'),
    ctx,
  );
}

class _FakePromoSpinRepository extends PromoSpinRepository {
  PromoSpinState statusResult;
  PromoSpinState spinResult;

  _FakePromoSpinRepository({
    required this.statusResult,
    required this.spinResult,
  });

  @override
  Future<PromoSpinState> fetchStatus() async => statusResult;

  @override
  Future<PromoSpinState> executeSpin() async => spinResult;
}

class _FixedPromoSpinNotifier extends PromoSpinNotifier {
  final PromoSpinState initial;
  final PromoSpinState afterSpin;

  _FixedPromoSpinNotifier({required this.initial, required this.afterSpin});

  @override
  Future<PromoSpinState> build() async => initial;

  @override
  Future<PromoSpinState> spin() async {
    state = AsyncData(afterSpin);
    return afterSpin;
  }
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  group('PromoSpinState', () {
    test('parses server clockOffset and computes active remaining duration', () {
      final localNow = DateTime.utc(2026, 12, 16, 10, 0, 0);
      final json = {
        'state': 'active',
        'offeringId': 'promo_max',
        'discountBadgePercent': 62,
        'spunAt': '2026-12-16T10:05:00.000Z',
        'expiresAt': '2026-12-17T10:05:00.000Z',
        'serverNow': '2026-12-16T10:05:00.000Z',
      };

      final parsed = PromoSpinState.fromJson(json, localNow: localNow);
      expect(parsed.clockOffset, const Duration(minutes: 5));
      expect(parsed.effectiveNow(localNow), DateTime.utc(2026, 12, 16, 10, 5));
      expect(parsed.displayDiscountPercent, 62);
      expect(parsed.markRedeemed().eligibility, PromoSpinEligibility.redeemed);
      expect(parsed.markExpired().eligibility, PromoSpinEligibility.expired);
    });
  });

  group('PaywallCatalog promo & Stage-1 discount guard', () {
    test('hides discount percent when anchor price <= promo price', () {
      final anchorAnnual = _pkg(
        identifier: r'$rc_annual',
        type: PackageType.annual,
        productId: 'pro_yearly:pro-yearly',
        price: 49000,
        priceString: 'Rp49.000',
      );
      final samePromoAnnual = _pkg(
        identifier: r'$rc_annual',
        type: PackageType.annual,
        productId: 'pro_yearly:pro-yearly-max',
        price: 49000,
        priceString: 'Rp49.000',
        offeringId: 'promo_max',
      );
      final stage2Anchor = _pkg(
        identifier: r'$rc_annual',
        type: PackageType.annual,
        productId: 'pro_yearly:pro-yearly',
        price: 129000,
        priceString: 'Rp129.000',
      );

      expect(
        PaywallPriceFormatter.discountPercentFor(anchorAnnual, samePromoAnnual),
        isNull,
      );
      expect(
        PaywallPriceFormatter.discountPercentFor(stage2Anchor, samePromoAnnual),
        62,
      );

      final anchorCatalog = PaywallCatalog(
        annual: stage2Anchor,
        mainOfferingId: 'subs',
      );
      final promoOffering = Offering('promo_max', 'Max', const {}, [
        samePromoAnnual,
      ]);
      final promoCatalog = PaywallCatalog.withPromo(
        anchor: anchorCatalog,
        promo: promoOffering,
      );

      expect(promoCatalog.hasPromo, isTrue);
      expect(promoCatalog.annual?.storeProduct.price, 49000);
      expect(promoCatalog.anchorAnnual?.storeProduct.price, 129000);
      expect(promoCatalog.revertToAnchor().hasPromo, isFalse);
      expect(promoCatalog.revertToAnchor().annual?.storeProduct.price, 129000);
    });
  });

  group('SpinWheelMath', () {
    test('always lands promo_max on 62% slices and promo_30 on 30%+ slices', () {
      final rng = math.Random(123);
      for (var i = 0; i < 40; i++) {
        final maxAngle = SpinWheelMath.targetAngleForOffering(
          'promo_max',
          random: rng,
        );
        expect(SpinWheelMath.sliceIndexForAngle(maxAngle), anyOf(0, 4));

        final off30Angle = SpinWheelMath.targetAngleForOffering(
          'promo_30',
          random: rng,
        );
        expect(SpinWheelMath.sliceIndexForAngle(off30Angle), anyOf(1, 3));
      }
    });
  });

  group('Promo widgets', () {
    Widget wrap(Widget child) => MaterialApp(
      locale: const Locale('id'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: Scaffold(body: child),
      ),
    );

    testWidgets(
      'ExportProPromptDialog shows spin CTA and returns ExportPromptAction.openSpin when available',
      (tester) async {
        ExportPromptAction? action;
        await tester.pumpWidget(
          wrap(
            Builder(
              builder: (context) => ElevatedButton(
                onPressed: () async {
                  action = await showDialog<ExportPromptAction>(
                    context: context,
                    builder: (_) => const ExportProPromptDialog(
                      state: ExportPromptState.exhausted(),
                      promoSpin: PromoSpinState(
                        eligibility: PromoSpinEligibility.available,
                      ),
                    ),
                  );
                },
                child: const Text('open'),
              ),
            ),
          ),
        );

        await tester.tap(find.text('open'));
        await tester.pumpAndSettle();

        expect(find.text('diskon up to 62%', findRichText: true), findsOneWidget);
        expect(find.text('putar buat buka diskon'), findsOneWidget);

        await tester.tap(find.byKey(const Key('export_pro_prompt_cta')));
        await tester.pumpAndSettle();
        expect(action, ExportPromptAction.openSpin);
      },
    );

    testWidgets(
      'ExportProPromptDialog shows active countdown slot and claim CTA when promo active',
      (tester) async {
        await tester.pumpWidget(
          wrap(
            ExportProPromptDialog(
              state: const ExportPromptState.remaining(1),
              promoSpin: PromoSpinState(
                eligibility: PromoSpinEligibility.active,
                offeringId: 'promo_max',
                discountBadgePercent: 62,
                expiresAt: DateTime.now().add(const Duration(hours: 5)),
              ),
            ),
          ),
        );
        await tester.pump();
        expect(find.text('Diskon 62%', findRichText: true), findsOneWidget);
        expect(find.text('klaim diskon Pro'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'SpinOfferSheet completes reduced-motion spin and returns won PromoSpinState on claim',
      (tester) async {
        final won = PromoSpinState(
          eligibility: PromoSpinEligibility.active,
          offeringId: 'promo_max',
          discountBadgePercent: 62,
          spunAt: DateTime.now(),
          expiresAt: DateTime.now().add(const Duration(hours: 24)),
        );
        PromoSpinState? sheetResult;

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              promoSpinRepositoryProvider.overrideWithValue(
                _FakePromoSpinRepository(
                  statusResult: const PromoSpinState(
                    eligibility: PromoSpinEligibility.available,
                  ),
                  spinResult: won,
                ),
              ),
              promoSpinProvider.overrideWith(
                () => _FixedPromoSpinNotifier(
                  initial: const PromoSpinState(
                    eligibility: PromoSpinEligibility.available,
                  ),
                  afterSpin: won,
                ),
              ),
            ],
            child: wrap(
              Builder(
                builder: (context) => ElevatedButton(
                  onPressed: () async {
                    sheetResult = await SpinOfferSheet.show(
                      context,
                      source: 'test',
                    );
                  },
                  child: const Text('spin_open'),
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('spin_open'));
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('spin_now_cta')), findsOneWidget);
        await tester.tap(find.byKey(const Key('spin_now_cta')));
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('spin_won_percent')), findsOneWidget);
        expect(find.bySemanticsLabel('- 62 %'), findsOneWidget);
        expect(find.text('selamat! diskon kamu sudah aktif.'), findsOneWidget);

        await tester.tap(find.byKey(const Key('spin_claim_cta')));
        await tester.pumpAndSettle();
        expect(sheetResult?.offeringId, 'promo_max');
      },
    );
  });
}
