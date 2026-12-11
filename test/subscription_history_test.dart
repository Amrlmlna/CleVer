import 'package:clever/core/providers/locale_provider.dart';
import 'package:clever/core/router/app_router.dart';
import 'package:clever/core/router/app_routes.dart';
import 'package:clever/domain/entities/app_user.dart';
import 'package:clever/domain/entities/wallet_transaction.dart';
import 'package:clever/domain/repositories/auth_repository.dart';
import 'package:clever/l10n/generated/app_localizations.dart';
import 'package:clever/l10n/generated/app_localizations_id.dart';
import 'package:clever/presentation/auth/providers/auth_state_provider.dart';
import 'package:clever/presentation/common/widgets/clever/clever_confirm_sheet.dart';
import 'package:clever/presentation/common/widgets/tinted_asset_icon.dart';
import 'package:clever/presentation/onboarding/providers/onboarding_provider.dart';
import 'package:clever/presentation/profile_settings/pages/profile_settings_page.dart';
import 'package:clever/presentation/profile_settings/widgets/subscription_membership_card.dart';
import 'package:clever/presentation/templates/providers/template_provider.dart';
import 'package:clever/presentation/wallet/pages/transaction_history_page.dart';
import 'package:clever/presentation/wallet/providers/transaction_provider.dart';
import 'package:clever/presentation/wallet/utils/transaction_presenter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeTransactionHistoryNotifier extends TransactionHistoryNotifier {
  final List<WalletTransaction> items;

  _FakeTransactionHistoryNotifier(this.items);

  @override
  Future<List<WalletTransaction>> build() async => items;
}

class _FakeAuthRepository implements AuthRepository {
  int signOutCalls = 0;

  @override
  Stream<AppUser?> get authStateChanges => const Stream.empty();

  @override
  AppUser? get currentUser => null;

  @override
  Future<void> signOut() async {
    signOutCalls++;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => Future<void>.value();
}

void main() {
  setUpAll(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    dotenv.testLoad(fileInput: 'BASE_URL=https://api.test/api');
    await initializeDateFormatting('id');
  });

  group('WalletTransaction & TransactionPresenter normalization', () {
    test('fromJson parses productId and eventType', () {
      final txn = WalletTransaction.fromJson({
        'id': 'tx-1',
        'type': 'subscription_update',
        'amount': 0,
        'productId': 'pro_weekly:pro-weekly',
        'productDisplayName': 'Job Hunter Pass (1 Minggu)',
        'eventType': 'RENEWAL',
        'status': 'active',
        'timestamp': '2026-12-01T09:12:00.000Z',
        'expiryDate': '2026-12-08T09:12:00.000Z',
      });

      expect(txn.productId, 'pro_weekly:pro-weekly');
      expect(txn.eventType, 'RENEWAL');
    });

    test('normalizes raw IDs & RC events into readable labels', () {
      final l10n = AppLocalizationsId();
      final now = DateTime(2026, 12, 4, 15, 0);

      final activePurchase = WalletTransaction(
        id: 'tx-active',
        type: 'subscription_update',
        amount: 0,
        productId: 'pro_yearly:pro-yearly',
        eventType: 'INITIAL_PURCHASE',
        status: 'active',
        timestamp: DateTime(2026, 12, 4, 14, 20),
        expiryDate: DateTime(2027, 12, 3),
      );
      final presentedActive = TransactionPresenter.present(
        activePurchase,
        l10n,
        now: now,
        localeTag: 'id',
      );
      expect(presentedActive.title, 'Pro · tahunan');
      expect(presentedActive.subtitle, startsWith('pembelian baru · '));
      expect(presentedActive.activeUntilLine, 'aktif sampai 3 des 2027');
      expect(presentedActive.statusBadgeLabel, 'aktif');
      expect(presentedActive.visualState, TransactionVisualState.active);
      expect(presentedActive.title, isNot(contains('pro_yearly')));

      final canceledRenewal = WalletTransaction(
        id: 'tx-canceled',
        type: 'subscription_update',
        amount: 0,
        productId: 'pro_weekly:pro-weekly',
        eventType: 'CANCELLATION',
        status: 'canceled',
        timestamp: DateTime(2026, 12, 1, 9, 12),
        expiryDate: DateTime(2026, 12, 8),
      );
      final presentedCanceled = TransactionPresenter.present(
        canceledRenewal,
        l10n,
        now: now,
        localeTag: 'id',
      );
      expect(presentedCanceled.title, 'Pro · mingguan');
      expect(presentedCanceled.subtitle, startsWith('dibatalkan · '));
      expect(presentedCanceled.statusBadgeLabel, 'dibatalkan');
      expect(presentedCanceled.visualState, TransactionVisualState.canceled);
      expect(presentedCanceled.activeUntilLine, isNull);

      final expiredPass = WalletTransaction(
        id: 'tx-24h',
        type: 'subscription_update',
        amount: 0,
        productId: 'access_24h',
        eventType: 'NON_RENEWING_PURCHASE',
        status: 'expired',
        timestamp: DateTime(2026, 11, 10, 8, 5),
        expiryDate: DateTime(2026, 11, 11, 8, 5),
      );
      final presentedPass = TransactionPresenter.present(
        expiredPass,
        l10n,
        now: now,
        localeTag: 'id',
      );
      expect(presentedPass.title, 'Pass 24 jam');
      expect(presentedPass.subtitle, startsWith('pembelian baru · '));
      expect(presentedPass.statusBadgeLabel, 'berakhir');
      expect(presentedPass.visualState, TransactionVisualState.expired);
      expect(presentedPass.isDayPass, isTrue);

      final groups = TransactionPresenter.groupByMonth([
        expiredPass,
        activePurchase,
        canceledRenewal,
      ], localeTag: 'id');
      expect(groups.map((g) => g.label), ['desember 2026', 'november 2026']);
    });
  });

  group('SubscriptionMembershipCard widget', () {
    testWidgets('renders Pro Active card cleanly without top-right pill', (
      tester,
    ) async {
      var managed = false;
      var openedHistory = false;

      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('id'),
          home: Scaffold(
            body: Padding(
              padding: const EdgeInsets.all(16),
              child: SubscriptionMembershipCard(
                isLoading: false,
                isSubscribed: true,
                subscriptionExpiry: DateTime(2027, 12, 3),
                subscriptionType: 'yearly',
                usedFreeExports: 0,
                maxFreeExports: 2,
                onUpgrade: () {},
                onManagePlan: () => managed = true,
                onOpenHistory: () => openedHistory = true,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Pro'), findsOneWidget);
      expect(find.text('· tahunan'), findsOneWidget);
      expect(find.text('kelola paket'), findsOneWidget);
      expect(find.text('riwayat transaksi'), findsOneWidget);
      // Redundant status pill was removed in the revised Figma spec.
      expect(find.text('✓ aktif'), findsNothing);

      await tester.tap(find.text('kelola paket'));
      await tester.pump();
      expect(managed, isTrue);

      await tester.tap(find.text('riwayat transaksi'));
      await tester.pump();
      expect(openedHistory, isTrue);
    });

    testWidgets('renders Free Tier quota card and fires upgrade callback', (
      tester,
    ) async {
      var upgraded = false;

      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('id'),
          home: Scaffold(
            body: Padding(
              padding: const EdgeInsets.all(16),
              child: SubscriptionMembershipCard(
                isLoading: false,
                isSubscribed: false,
                subscriptionExpiry: null,
                subscriptionType: null,
                usedFreeExports: 1,
                maxFreeExports: 2,
                onUpgrade: () => upgraded = true,
                onManagePlan: () {},
                onOpenHistory: () {},
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('paket gratis'), findsOneWidget);
      expect(find.text('1 dari 2 ekspor gratis terpakai'), findsOneWidget);
      expect(find.text('upgrade ke Pro'), findsOneWidget);
      expect(find.text('riwayat transaksi'), findsOneWidget);
      expect(find.text('sisa 1 ekspor'), findsNothing);

      await tester.tap(find.text('upgrade ke Pro'));
      await tester.pump();
      expect(upgraded, isTrue);
    });
  });

  group('TransactionHistoryPage widget', () {
    testWidgets('renders normalized month groups and transparency footer', (
      tester,
    ) async {
      final items = [
        WalletTransaction(
          id: '1',
          type: 'subscription_update',
          amount: 0,
          productId: 'pro_yearly:pro-yearly',
          eventType: 'INITIAL_PURCHASE',
          status: 'active',
          timestamp: DateTime(2026, 12, 4, 14, 20),
          expiryDate: DateTime(2090, 12, 3),
        ),
        WalletTransaction(
          id: '2',
          type: 'subscription_update',
          amount: 0,
          productId: 'pro_weekly:pro-weekly',
          eventType: 'RENEWAL',
          status: 'expired',
          timestamp: DateTime(2026, 11, 18, 19, 45),
          expiryDate: DateTime(2026, 11, 25),
        ),
      ];

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            transactionHistoryProvider.overrideWith(
              () => _FakeTransactionHistoryNotifier(items),
            ),
          ],
          child: const MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: Locale('id'),
            home: TransactionHistoryPage(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('riwayat transaksi'), findsOneWidget);
      expect(find.text('desember 2026'), findsOneWidget);
      expect(find.text('november 2026'), findsOneWidget);
      expect(find.text('Pro · tahunan'), findsOneWidget);
      expect(find.text('Pro · mingguan'), findsOneWidget);
      expect(find.text('pembayaran diproses lewat Google Play'), findsOneWidget);
      expect(find.text('pulihkan pembelian'), findsOneWidget);
    });

    testWidgets('renders empty state when there are no transactions', (
      tester,
    ) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            transactionHistoryProvider.overrideWith(
              () => _FakeTransactionHistoryNotifier(const []),
            ),
          ],
          child: const MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: Locale('id'),
            home: TransactionHistoryPage(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('belum ada transaksi'), findsOneWidget);
      expect(find.text('lihat paket Pro'), findsOneWidget);
    });

    testWidgets(
      'routerProvider resolves AppRoutes.transactionHistory without GoException',
      (tester) async {
        late WidgetRef capturedRef;
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              authStateProvider.overrideWith((ref) => const Stream.empty()),
              onboardingProvider.overrideWith(
                (ref) => OnboardingNotifier(initialState: true),
              ),
              templatesProvider.overrideWith((ref) async => const []),
              transactionHistoryProvider.overrideWith(
                () => _FakeTransactionHistoryNotifier(const []),
              ),
            ],
            child: Consumer(
              builder: (context, ref, _) {
                capturedRef = ref;
                final router = ref.watch(routerProvider);
                return MaterialApp.router(
                  routerConfig: router,
                  localizationsDelegates:
                      AppLocalizations.localizationsDelegates,
                  supportedLocales: AppLocalizations.supportedLocales,
                  locale: const Locale('id'),
                );
              },
            ),
          ),
        );
        await tester.pump();

        capturedRef.read(routerProvider).push(AppRoutes.transactionHistory);
        await tester.pumpAndSettle();

        expect(find.byType(TransactionHistoryPage), findsOneWidget);
        expect(find.text('belum ada transaksi'), findsOneWidget);
      },
    );
  });

  group('ProfileSettingsPage inline language toggle', () {
    testWidgets('switches ID and EN inline without opening a bottom sheet', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({});
      late WidgetRef capturedRef;

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authStateProvider.overrideWith((ref) => Stream.value(null)),
            templatesProvider.overrideWith((ref) async => const []),
          ],
          child: Consumer(
            builder: (context, ref, _) {
              capturedRef = ref;
              final locale = ref.watch(localeNotifierProvider);
              return MaterialApp(
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                supportedLocales: AppLocalizations.supportedLocales,
                locale: locale,
                home: ProfileSettingsPage(onClose: () {}),
              );
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(capturedRef.read(localeNotifierProvider).languageCode, 'en');
      expect(find.text('ID'), findsOneWidget);
      expect(find.text('EN'), findsOneWidget);
      expect(find.byType(BottomSheet), findsNothing);
      expect(find.byType(ListTile), findsNothing);

      await tester.ensureVisible(find.text('ID'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('ID'));
      await tester.pumpAndSettle();

      expect(capturedRef.read(localeNotifierProvider).languageCode, 'id');
      expect(find.byType(BottomSheet), findsNothing);

      await tester.ensureVisible(find.text('EN'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('EN'));
      await tester.pumpAndSettle();

      expect(capturedRef.read(localeNotifierProvider).languageCode, 'en');
      expect(find.byType(BottomSheet), findsNothing);
    });
  });

  group('ProfileSettingsPage sign-out confirmation & root sheets', () {
    testWidgets(
      'tapping log out shows CleverConfirmSheet on root navigator and dismisses without signing out',
      (tester) async {
        SharedPreferences.setMockInitialValues({});
        final fakeAuthRepo = _FakeAuthRepository();
        final nestedNavKey = GlobalKey<NavigatorState>();

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              authRepositoryProvider.overrideWithValue(fakeAuthRepo),
              authStateProvider.overrideWith((ref) => Stream.value(null)),
              templatesProvider.overrideWith((ref) async => const []),
            ],
            child: MaterialApp(
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              locale: const Locale('en'),
              home: Stack(
                children: [
                  Navigator(
                    key: nestedNavKey,
                    onGenerateRoute: (_) => MaterialPageRoute<void>(
                      builder: (_) => ProfileSettingsPage(onClose: () {}),
                    ),
                  ),
                  const Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: SizedBox(key: Key('fake_bottom_nav'), height: 80),
                  ),
                ],
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final rootNav = Navigator.of(
          tester.element(find.byKey(const Key('fake_bottom_nav'))),
        );
        final nestedNav = nestedNavKey.currentState!;

        final logOutFinder = find.text('log out');
        await tester.ensureVisible(logOutFinder);
        await tester.pumpAndSettle();
        await tester.tap(logOutFinder);
        await tester.pumpAndSettle();

        expect(find.byType(CleverConfirmSheet), findsOneWidget);
        expect(find.text('log out?'), findsOneWidget);
        expect(
          find.text(
            "you'll need to sign in again to access your profile and saved cvs.",
          ),
          findsOneWidget,
        );
        expect(rootNav.canPop(), isTrue);
        expect(nestedNav.canPop(), isFalse);

        // Dismiss via close icon: signOut must NOT be called.
        await tester.tap(find.byIcon(Icons.close_rounded));
        await tester.pumpAndSettle();

        expect(find.byType(CleverConfirmSheet), findsNothing);
        expect(fakeAuthRepo.signOutCalls, 0);

        // Edit display name sheet also opens on the root navigator above bottom nav.
        final editIconFinder = find.byWidgetPredicate(
          (w) =>
              w is TintedAssetIcon &&
              w.asset == 'assets/images/home/ic_edit_pencil.png',
        );
        await tester.ensureVisible(editIconFinder);
        await tester.pumpAndSettle();
        await tester.tap(editIconFinder);
        await tester.pumpAndSettle();

        expect(find.text('edit name'), findsOneWidget);
        expect(rootNav.canPop(), isTrue);
        expect(nestedNav.canPop(), isFalse);
      },
    );
  });
}
