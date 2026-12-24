import 'dart:async';

import 'package:clever/core/services/analytics_service.dart';
import 'package:clever/data/datasources/remote_cv_datasource.dart';
import 'package:clever/domain/entities/cv_template.dart';
import 'package:clever/domain/entities/user_profile.dart';
import 'package:clever/domain/entities/wallet_transaction.dart';
import 'package:clever/l10n/generated/app_localizations.dart';
import 'package:clever/presentation/auth/providers/auth_state_provider.dart';
import 'package:clever/presentation/cv/pages/user_data_form_page.dart';
import 'package:clever/presentation/cv/providers/cv_generation_provider.dart';
import 'package:clever/presentation/paywall/models/paywall_models.dart';
import 'package:clever/presentation/paywall/pages/paywall_page.dart';
import 'package:clever/presentation/paywall/providers/paywall_controller.dart';
import 'package:clever/presentation/paywall/widgets/downsell_sheet.dart';
import 'package:clever/presentation/profile/providers/master_profile_provider.dart';
import 'package:clever/presentation/templates/pages/template_preview_page.dart';
import 'package:clever/presentation/templates/providers/template_provider.dart';
import 'package:clever/presentation/wallet/pages/transaction_history_page.dart';
import 'package:clever/presentation/wallet/providers/transaction_provider.dart';
import 'package:clever/presentation/wallet/utils/transaction_presenter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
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

class _FakeGateway implements PaywallGateway {
  final PaywallCatalog catalog;
  Future<bool> Function()? onRestore;

  _FakeGateway({required this.catalog, this.onRestore});

  @override
  Future<PaywallCatalog> fetchCatalog({String? promoOfferingId}) async =>
      catalog;

  @override
  Future<PurchaseOutcome> purchase(
    Package package, {
    required PaywallPlanTier tier,
    required PaywallCatalog catalog,
  }) async => const PurchaseCancelled();

  @override
  Future<bool> restorePurchases() =>
      onRestore != null ? onRestore!() : Future.value(false);
}

class _NoopAnalytics implements AnalyticsService {
  @override
  dynamic noSuchMethod(Invocation invocation) => Future<void>.value();
}

class _ControllableTxNotifier extends TransactionHistoryNotifier {
  bool shouldFail = true;
  int fetchCount = 0;

  @override
  Future<List<WalletTransaction>> build() async {
    fetchCount++;
    if (shouldFail) {
      throw ApiException(500, responseBody: '{"error":"server error"}');
    }
    return [
      WalletTransaction(
        id: 't1',
        type: 'subscription_update',
        amount: 0,
        productId: 'pro_monthly:pro-monthly',
        eventType: 'INITIAL_PURCHASE',
        status: 'active',
        timestamp: DateTime(2026, 12, 4, 10, 0),
        expiryDate: DateTime(2027, 1, 4),
      ),
    ];
  }

  @override
  Future<void> refresh() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      fetchCount++;
      if (shouldFail) {
        throw ApiException(500, responseBody: '{"error":"server error"}');
      }
      return [
        WalletTransaction(
          id: 't1',
          type: 'subscription_update',
          amount: 0,
          productId: 'pro_monthly:pro-monthly',
          eventType: 'INITIAL_PURCHASE',
          status: 'active',
          timestamp: DateTime(2026, 12, 4, 10, 0),
          expiryDate: DateTime(2027, 1, 4),
        ),
      ];
    });
  }
}

class _EmptyTxNotifier extends TransactionHistoryNotifier {
  @override
  Future<List<WalletTransaction>> build() async => const [];
}

class _StaticTxNotifier extends TransactionHistoryNotifier {
  final List<WalletTransaction> items;
  _StaticTxNotifier(this.items);

  @override
  Future<List<WalletTransaction>> build() async => items;
}

void main() {
  setUpAll(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    await dotenv.load(fileName: '.env');
    await initializeDateFormatting('en');
    await initializeDateFormatting('id');
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Templates High fixes', () {
    testWidgets(
      'TemplatePreviewPage shows Pro unlimited exports (not free exports left) for Pro users with <2 exports',
      (tester) async {
        const proTemplateWithUnusedFree = CVTemplate(
          id: 'ats',
          name: 'Clean ATS',
          description: 'ATS Friendly',
          thumbnailUrl: '',
          previewUrls: [],
          currentUsage: 0,
          maxFreeGenerations: 2,
          isSubscribed: true,
          supportsPhoto: false,
        );

        final container = ProviderContainer(
          overrides: [
            authStateProvider.overrideWith((ref) => Stream.value(null)),
            templatesProvider.overrideWith(
              (ref) async => [proTemplateWithUnusedFree],
            ),
          ],
        );
        addTearDown(container.dispose);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const MaterialApp(
              locale: Locale('en'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: TemplatePreviewPage(),
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));

        expect(find.text('Pro · unlimited exports'), findsOneWidget);
        expect(find.textContaining('free exports left'), findsNothing);
      },
    );
    test('refreshTemplatesAfterPurchase retries until subscription unlocks', () async {
      var calls = 0;
      final result = await refreshTemplatesAfterPurchase(
        invalidate: () {},
        readFuture: () async {
          calls++;
          return [
            CVTemplate(
              id: 'ats',
              name: 'ATS',
              description: 'ATS',
              thumbnailUrl: '',
              isSubscribed: calls >= 3,
            ),
          ];
        },
        retryDelays: const [Duration.zero, Duration.zero, Duration.zero],
      );

      expect(calls, 3);
      expect(result.single.isSubscribed, isTrue);
    });
  });

  group('Paywall High fixes', () {
    late Package annualPkg;
    late Package monthlyPkg;
    late Package weeklyPkg;
    late Package dayPassPkg;

    setUp(() {
      annualPkg = _pkg(
        identifier: r'$rc_annual',
        type: PackageType.annual,
        productId: 'pro_yearly:pro-yearly',
        price: 199000,
        priceString: 'Rp199.000',
        isPrepaid: false,
      );
      monthlyPkg = _pkg(
        identifier: r'$rc_monthly',
        type: PackageType.monthly,
        productId: 'pro_monthly:pro-monthly',
        price: 50000,
        priceString: 'Rp50.000',
        isPrepaid: false,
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
    });

    test('PaywallController.restore distinguishes error, empty, and restored', () async {
      var unlocked = 0;
      final gateway = _FakeGateway(
        catalog: PaywallCatalog(annual: annualPkg),
        onRestore: () => Future<bool>.error(Exception('billing offline')),
      );
      final controller = PaywallController(
        catalog: gateway.catalog,
        gateway: gateway,
        analytics: _NoopAnalytics(),
        onEntitlementUnlocked: () => unlocked++,
        source: PaywallSource.wallet,
      );
      addTearDown(controller.dispose);

      expect(await controller.restore(), RestoreOutcome.error);
      expect(unlocked, 0);

      gateway.onRestore = () async => false;
      expect(await controller.restore(), RestoreOutcome.empty);
      expect(unlocked, 0);

      gateway.onRestore = () async => true;
      expect(await controller.restore(), RestoreOutcome.restored);
      expect(unlocked, 1);
    });

    test('buildGoogleProductChangeInfo suppresses same base product and allows cross-product switch', () {
      // Cross-product switch (pro_monthly -> pro_yearly:pro-yearly) returns change info.
      final crossProduct = RevenueCatPaywallGateway.buildGoogleProductChangeInfo(
        currentProductIdentifier: 'pro_monthly',
        isActive: true,
        willRenew: true,
        targetPackage: annualPkg,
      );
      expect(crossProduct, isNotNull);
      expect(crossProduct!.oldProductIdentifier, 'pro_monthly');

      // Same base product (pro_yearly vs pro_yearly:pro-yearly) returns null.
      final sameBase = RevenueCatPaywallGateway.buildGoogleProductChangeInfo(
        currentProductIdentifier: 'pro_yearly',
        isActive: true,
        willRenew: true,
        targetPackage: annualPkg,
      );
      expect(sameBase, isNull);

      // Identical product identifier returns null.
      final sameExact = RevenueCatPaywallGateway.buildGoogleProductChangeInfo(
        currentProductIdentifier: 'pro_yearly:pro-yearly',
        isActive: true,
        willRenew: true,
        targetPackage: annualPkg,
      );
      expect(sameExact, isNull);

      // Prepaid target returns null.
      final prepaid = RevenueCatPaywallGateway.buildGoogleProductChangeInfo(
        currentProductIdentifier: 'pro_monthly',
        isActive: true,
        willRenew: true,
        targetPackage: dayPassPkg,
      );
      expect(prepaid, isNull);
    });

    test('RevenueCatPaywallGateway.purchase short-circuits already-active same plan without calling Play Billing', () async {
      var playBillingCalled = false;
      const activeEntitlement = EntitlementInfo(
        kJobHunterEntitlementId,
        true,
        true,
        '2026-12-01T00:00:00Z',
        '2026-12-01T00:00:00Z',
        'pro_yearly',
        false,
        expirationDate: '2027-12-01T00:00:00Z',
      );
      final activeCustomerInfo = CustomerInfo(
        const EntitlementInfos(
          {kJobHunterEntitlementId: activeEntitlement},
          {kJobHunterEntitlementId: activeEntitlement},
        ),
        const {},
        const ['pro_yearly'],
        const ['pro_yearly'],
        const [],
        '2026-12-01T00:00:00Z',
        'user-1',
        const {},
        '2026-12-08T00:00:00Z',
      );

      final gateway = RevenueCatPaywallGateway(
        getCustomerInfo: () async => activeCustomerInfo,
        executePurchase: (_) async {
          playBillingCalled = true;
          throw StateError('Play Billing must not be invoked for active same plan');
        },
      );

      final outcome = await gateway.purchase(
        annualPkg,
        tier: PaywallPlanTier.annual,
        catalog: PaywallCatalog(annual: annualPkg, monthly: monthlyPkg),
      );

      expect(playBillingCalled, isFalse);
      expect(outcome, isA<PurchaseSuccess>());
      final success = outcome as PurchaseSuccess;
      expect(success.alreadyActive, isTrue);
      expect(success.data.tier, PaywallPlanTier.annual);
      expect(
        success.data.expirationDate,
        DateTime.parse('2027-12-01T00:00:00Z'),
      );
    });

    testWidgets(
      'PaywallPage with downsell-only catalog opens DownsellSheet instead of no-products dead-end',
      (tester) async {
        final downsellOnlyCatalog = PaywallCatalog(
          weekly: weeklyPkg,
          dayPass: dayPassPkg,
          downsellOfferingId: 'downsell_v2',
        );
        final gateway = _FakeGateway(catalog: downsellOnlyCatalog);

        await tester.pumpWidget(
          ProviderScope(
            overrides: [templatesProvider.overrideWith((ref) async => const [])],
            child: MaterialApp(
              locale: const Locale('id'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: PaywallPage(
                catalog: downsellOnlyCatalog,
                source: PaywallSource.wallet,
                gateway: gateway,
                analytics: _NoopAnalytics(),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(DownsellSheet), findsOneWidget);
        expect(find.text('ambil mingguan · Rp29.000'), findsOneWidget);
      },
    );

    testWidgets(
      'PaywallPage updates isAlreadySubscribed reactively when templatesProvider finishes loading',
      (tester) async {
        final templatesCompleter = Completer<List<CVTemplate>>();
        final fullCatalog = PaywallCatalog(
          annual: annualPkg,
          monthly: monthlyPkg,
          weekly: weeklyPkg,
        );
        final gateway = _FakeGateway(catalog: fullCatalog);

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              templatesProvider.overrideWith((ref) => templatesCompleter.future),
            ],
            child: MaterialApp(
              locale: const Locale('id'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: PaywallPage(
                catalog: fullCatalog,
                source: PaywallSource.wallet,
                gateway: gateway,
                analytics: _NoopAnalytics(),
              ),
            ),
          ),
        );
        await tester.pump();

        // Templates resolve AFTER initState with isSubscribed: true.
        templatesCompleter.complete(const [
          CVTemplate(
            id: 'ats',
            name: 'ATS',
            description: 'ATS',
            thumbnailUrl: '',
            isSubscribed: true,
          ),
        ]);
        await tester.pumpAndSettle();

        // Closing paywall should NOT open DownsellSheet for a subscribed user.
        await tester.tap(find.byKey(const Key('paywall_close_button')));
        await tester.pumpAndSettle();
        expect(find.byType(DownsellSheet), findsNothing);
      },
    );
  });

  group('Wallet & Transaction History High fixes', () {
    testWidgets(
      'TransactionHistoryPage error state offers Retry CTA that reloads transactions',
      (tester) async {
        final notifier = _ControllableTxNotifier();

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              transactionHistoryProvider.overrideWith(() => notifier),
            ],
            child: const MaterialApp(
              locale: Locale('en'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: TransactionHistoryPage(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('retry'), findsOneWidget);

        notifier.shouldFail = false;
        await tester.tap(find.text('retry'));
        await tester.pumpAndSettle();

        expect(find.text('Pro · monthly'), findsOneWidget);
        expect(notifier.fetchCount, greaterThanOrEqualTo(2));
      },
    );

    testWidgets(
      'TransactionHistoryPage empty state includes Restore Purchases footer',
      (tester) async {
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              transactionHistoryProvider.overrideWith(_EmptyTxNotifier.new),
            ],
            child: const MaterialApp(
              locale: Locale('id'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: TransactionHistoryPage(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('belum ada transaksi'), findsOneWidget);
        expect(find.text('pulihkan pembelian'), findsOneWidget);
      },
    );

    test('TransactionHistoryNotifier throws ApiException on non-200 response', () async {
      final mockClient = MockClient(
        (_) async => http.Response('{"error":"unauthorized"}', 401),
      );
      final container = ProviderContainer(
        overrides: [
          authStateProvider.overrideWith((ref) => Stream.value(null)),
          transactionHistoryProvider.overrideWith(
            () => TransactionHistoryNotifier(httpClient: mockClient),
          ),
        ],
      );
      addTearDown(container.dispose);

      await container.read(authStateProvider.future);
      await expectLater(
        container.read(transactionHistoryProvider.future),
        throwsA(
          isA<ApiException>().having((e) => e.statusCode, 'statusCode', 401),
        ),
      );
    });

    test('TransactionPresenter formats UTC timestamps in local timezone', () {
      final utcTime = DateTime.utc(2026, 12, 31, 20, 30);
      final txn = WalletTransaction(
        id: 'tz-1',
        type: 'subscription_update',
        amount: 0,
        productId: 'pro_monthly',
        eventType: 'INITIAL_PURCHASE',
        status: 'active',
        timestamp: utcTime,
        expiryDate: DateTime.utc(2027, 1, 31, 20, 30),
      );

      final groups = TransactionPresenter.groupByMonth([txn], localeTag: 'en');
      final expectedMonth = DateFormat(
        'MMMM yyyy',
        'en',
      ).format(utcTime.toLocal()).toLowerCase();
      expect(groups.single.label, expectedMonth);
    });

    testWidgets(
      'TransactionHistoryPage only marks the newest INITIAL_PURCHASE row as active when duplicated',
      (tester) async {
        final futureExpiry = DateTime.now().add(const Duration(days: 30));
        final items = [
          WalletTransaction(
            id: 'tx-old',
            type: 'subscription_update',
            amount: 0,
            productId: 'pro_yearly:pro-yearly',
            eventType: 'INITIAL_PURCHASE',
            status: 'active',
            timestamp: DateTime(2026, 12, 1, 10, 0),
            expiryDate: futureExpiry,
          ),
          WalletTransaction(
            id: 'tx-new',
            type: 'subscription_update',
            amount: 0,
            productId: 'pro_yearly:pro-yearly',
            eventType: 'INITIAL_PURCHASE',
            status: 'active',
            timestamp: DateTime(2026, 12, 5, 10, 0),
            expiryDate: futureExpiry,
          ),
        ];

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              transactionHistoryProvider.overrideWith(
                () => _StaticTxNotifier(items),
              ),
            ],
            child: const MaterialApp(
              locale: Locale('id'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: TransactionHistoryPage(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('aktif'), findsOneWidget);
        expect(find.text('berakhir'), findsOneWidget);
      },
    );

    testWidgets(
      'TransactionHistoryPage marks zero rows active when a newer EXPIRATION sits on top of INITIAL_PURCHASE',
      (tester) async {
        final futureExpiry = DateTime.now().add(const Duration(days: 30));
        final items = [
          WalletTransaction(
            id: 'tx-purchase',
            type: 'subscription_update',
            amount: 0,
            productId: 'pro_yearly:pro-yearly',
            eventType: 'INITIAL_PURCHASE',
            status: 'active',
            timestamp: DateTime(2026, 12, 1, 10, 0),
            expiryDate: futureExpiry,
          ),
          WalletTransaction(
            id: 'tx-expired',
            type: 'subscription_update',
            amount: 0,
            productId: 'pro_yearly:pro-yearly',
            eventType: 'EXPIRATION',
            status: 'expired',
            timestamp: DateTime(2026, 12, 6, 10, 0),
            expiryDate: DateTime(2026, 12, 6, 10, 0),
          ),
        ];

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              transactionHistoryProvider.overrideWith(
                () => _StaticTxNotifier(items),
              ),
            ],
            child: const MaterialApp(
              locale: Locale('id'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: TransactionHistoryPage(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('aktif'), findsNothing);
        expect(find.text('berakhir'), findsNWidgets(2));
      },
    );
  });

  group('CV Review High fixes', () {
    testWidgets(
      'UserDataFormPage validation summary sheet refreshes preview on dismiss without mutating master profile',
      (tester) async {
        const master = UserProfile(
          fullName: 'Siti Aminah',
          email: 'siti@test.com',
        );

        final container = ProviderContainer(
          overrides: [
            authStateProvider.overrideWith((ref) => Stream.value(null)),
          ],
        );
        addTearDown(container.dispose);
        await container.read(masterProfileProvider.notifier).saveProfile(master);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const MaterialApp(
              locale: Locale('en'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: UserDataFormPage(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Tap Continue while summary is empty -> opens summary sheet.
        await tester.tap(find.text('continue: choose template'));
        await tester.pumpAndSettle();

        // Type summary then close with X (draft-only, not Save).
        await tester.enterText(
          find.byType(TextFormField),
          'Tailored draft-only summary',
        );
        await tester.tap(find.byIcon(Icons.close_rounded));
        await tester.pumpAndSettle();

        // Preview row immediately reflects typed summary, and cvCreationProvider synced.
        expect(find.text('Tailored draft-only summary'), findsOneWidget);
        expect(
          container.read(cvCreationProvider).summary,
          'Tailored draft-only summary',
        );
        expect(container.read(masterProfileProvider), master);
      },
    );
  });
}
