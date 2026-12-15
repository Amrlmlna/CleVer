import 'dart:async';
import 'dart:convert';

import 'package:clever/core/services/analytics_service.dart';
import 'package:clever/data/datasources/remote_cv_datasource.dart';
import 'package:clever/data/datasources/remote_user_datasource.dart';
import 'package:clever/domain/entities/cv_data.dart';
import 'package:clever/domain/entities/user_profile.dart';
import 'package:clever/l10n/generated/app_localizations.dart';
import 'package:clever/presentation/auth/providers/auth_state_provider.dart';
import 'package:clever/presentation/common/widgets/clever/clever_button.dart';
import 'package:clever/presentation/common/widgets/clever/clever_nav_action_bar.dart';
import 'package:clever/presentation/cv/providers/cv_generation_provider.dart';
import 'package:clever/presentation/drafts/providers/draft_provider.dart';
import 'package:clever/presentation/notification/pages/notification_page.dart';
import 'package:clever/presentation/onboarding/providers/clever_welcome_provider.dart';
import 'package:clever/presentation/paywall/models/paywall_models.dart';
import 'package:clever/presentation/paywall/providers/paywall_controller.dart';
import 'package:clever/presentation/profile/providers/profile_controller.dart';
import 'package:clever/presentation/profile/providers/profile_state.dart';
import 'package:clever/presentation/profile/widgets/experience_bottom_sheet.dart';
import 'package:clever/presentation/support/pages/feedback_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget _wrapApp(Widget child) {
  return ProviderScope(
    overrides: [authStateProvider.overrideWith((ref) => Stream.value(null))],
    child: MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: child,
    ),
  );
}

class _DelayedSuccessGateway implements PaywallGateway {
  final Completer<PurchaseOutcome> completer = Completer<PurchaseOutcome>();

  @override
  Future<PaywallCatalog> fetchCatalog({String? promoOfferingId}) async =>
      const PaywallCatalog();

  @override
  Future<PurchaseOutcome> purchase(
    Package package, {
    required PaywallPlanTier tier,
    required PaywallCatalog catalog,
  }) => completer.future;

  @override
  Future<bool> restorePurchases() async => false;
}

class _NoopAnalytics implements AnalyticsService {
  @override
  dynamic noSuchMethod(Invocation invocation) => Future<void>.value();
}

void main() {
  setUpAll(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    await dotenv.load(fileName: '.env');
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Wave 2 HIGH state fixes', () {
    test('CleverWelcomeState defaults budget to under20k so step 1 can continue', () {
      const s = CleverWelcomeState(step: 1);
      expect(s.budget, CleverBudget.under20k);
      expect(s.canContinue, isTrue);

      final restored = CleverWelcomeState.fromJson({'step': 1});
      expect(restored.budget, CleverBudget.under20k);
      expect(restored.canContinue, isTrue);
    });

    test('CVCreationState defaults selectedStyle to lowercase ats', () {
      const state = CVCreationState();
      expect(state.selectedStyle, 'ats');
    });

    test('ProfileState.hasChanges detects birthDate, gender, and photoUrl from null baseline', () {
      expect(
        ProfileState(
          initialProfile: null,
          currentProfile: const UserProfile(
            fullName: '',
            email: '',
            birthDate: '2000-01-01',
          ),
        ).hasChanges,
        isTrue,
      );
      expect(
        ProfileState(
          initialProfile: null,
          currentProfile: const UserProfile(
            fullName: '',
            email: '',
            gender: 'male',
          ),
        ).hasChanges,
        isTrue,
      );
      expect(
        ProfileState(
          initialProfile: null,
          currentProfile: const UserProfile(
            fullName: '',
            email: '',
            photoUrl: 'https://example.com/a.jpg',
          ),
        ).hasChanges,
        isTrue,
      );
    });

    test('ProfileController.discardChanges resets to empty profile when initialProfile is null', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final ctrl = container.read(profileControllerProvider.notifier);
      ctrl.updateName('Temporary');
      expect(container.read(profileControllerProvider).currentProfile.fullName, 'Temporary');

      ctrl.discardChanges();
      expect(container.read(profileControllerProvider).currentProfile.fullName, isEmpty);
      expect(container.read(profileControllerProvider).hasChanges, isFalse);
    });

    test('DraftsNotifier.deleteDraftsByIds removes untitled drafts accurately', () async {
      final d1 = CVData(
        id: 'u-1',
        userProfile: const UserProfile(fullName: 'A', email: 'a@b.c'),
        summary: 's1',
        styleId: 'ats',
        createdAt: DateTime(2026, 1, 1),
        jobTitle: '',
        jobDescription: 'desc',
      );
      final d2 = CVData(
        id: 'named-1',
        userProfile: const UserProfile(fullName: 'A', email: 'a@b.c'),
        summary: 's2',
        styleId: 'ats',
        createdAt: DateTime(2026, 1, 2),
        jobTitle: 'Backend Engineer',
        jobDescription: 'desc',
      );

      SharedPreferences.setMockInitialValues({
        'cv_drafts': jsonEncode([d1.toJson(), d2.toJson()]),
      });

      final container = ProviderContainer(
        overrides: [authStateProvider.overrideWith((ref) => Stream.value(null))],
      );
      addTearDown(container.dispose);

      await container.read(draftsProvider.future);
      await container.read(draftsProvider.notifier).deleteDraftsByIds(['u-1']);
      final remaining = container.read(draftsProvider).value!;
      expect(remaining.map((d) => d.id), ['named-1']);
    });

    test('PaywallController tolerates dispose mid-purchase without throwing or firing callback', () async {
      final ctx = PresentedOfferingContext('main_v2', null, null);
      final pkg = Package(
        r'$rc_monthly',
        PackageType.monthly,
        StoreProduct('pro_monthly', 'Monthly', 'Monthly', 50000, 'Rp50.000', 'IDR'),
        ctx,
      );
      final gateway = _DelayedSuccessGateway();
      var unlockedCalled = 0;

      final controller = PaywallController(
        catalog: PaywallCatalog(monthly: pkg),
        gateway: gateway,
        analytics: _NoopAnalytics(),
        onEntitlementUnlocked: () => unlockedCalled++,
        source: PaywallSource.wallet,
      );

      final purchaseFuture = controller.purchase(fromDownsell: false);
      controller.dispose();
      gateway.completer.complete(
        PurchaseSuccess(
          PaywallSuccessData(package: pkg, tier: PaywallPlanTier.monthly),
        ),
      );
      await purchaseFuture;
      expect(unlockedCalled, 0);
    });

    test('RemoteUserDataSource.deleteAccount throws ApiException on non-200', () async {
      final client = MockClient(
        (_) async => http.Response(
          jsonEncode({'code': 'ACTIVE_SUBSCRIPTION_GUARD', 'error': 'Active pass'}),
          400,
        ),
      );
      final ds = RemoteUserDataSource(httpClient: client);
      expect(
        () => ds.deleteAccount(),
        throwsA(
          isA<ApiException>()
              .having((e) => e.statusCode, 'statusCode', 400)
              .having((e) => e.errorCode, 'errorCode', 'ACTIVE_SUBSCRIPTION_GUARD'),
        ),
      );
    });
  });

  group('Wave 2 HIGH UI fixes', () {
    testWidgets('NotificationPage shows back button', (tester) async {
      await tester.pumpWidget(_wrapApp(const NotificationPage()));
      await tester.pump(const Duration(milliseconds: 200));

      expect(find.byIcon(Icons.arrow_back_rounded), findsOneWidget);
    });

    testWidgets('FeedbackPage rejects messages shorter than 5 characters', (tester) async {
      await tester.pumpWidget(_wrapApp(const FeedbackPage()));
      await tester.pump(const Duration(milliseconds: 200));

      final l10n = AppLocalizations.of(tester.element(find.byType(FeedbackPage)))!;
      await tester.enterText(find.byType(TextFormField).first, 'hi');
      final submitFinder = find.byType(CleverButton);
      await tester.ensureVisible(submitFinder);
      await tester.tap(submitFinder);
      await tester.pump();

      expect(find.text(l10n.writeSomething), findsOneWidget);
    });

    testWidgets('ExperienceBottomSheet blocks saving empty fields from voice mode', (tester) async {
      Experience? result;
      await tester.pumpWidget(
        _wrapApp(
          Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () async {
                  result = await ExperienceBottomSheet.show(context);
                },
                child: const Text('open'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      // Switch to voice (Dictate) mode, tap Save with empty fields -> switches back & validates
      await tester.tap(find.byIcon(Icons.graphic_eq));
      await tester.pump(const Duration(milliseconds: 200));
      final saveFinder = find
          .descendant(
            of: find.byType(CleverNavActionBar),
            matching: find.byType(ElevatedButton),
          )
          .last;
      await tester.ensureVisible(saveFinder);
      await tester.tap(saveFinder);
      await tester.pump(const Duration(milliseconds: 200));

      expect(find.byType(ExperienceBottomSheet), findsOneWidget);
      expect(result, isNull);
    });
  });
}
