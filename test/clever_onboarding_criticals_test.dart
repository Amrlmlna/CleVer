import 'dart:async';

import 'package:clever/core/router/app_router.dart';
import 'package:clever/core/router/app_routes.dart';
import 'package:clever/data/datasources/remote_cv_datasource.dart';
import 'package:clever/domain/entities/app_user.dart';
import 'package:clever/domain/entities/user_profile.dart';
import 'package:clever/l10n/generated/app_localizations.dart';
import 'package:clever/presentation/auth/pages/clever_auth_loading_page.dart';
import 'package:clever/presentation/auth/pages/clever_login_page.dart';
import 'package:clever/presentation/auth/providers/auth_state_provider.dart';
import 'package:clever/presentation/common/utils/account_actions.dart';
import 'package:clever/presentation/common/widgets/clever/clever_dictate_panel.dart';
import 'package:clever/presentation/common/widgets/clever/clever_sheet.dart';
import 'package:clever/presentation/common/widgets/voice_input_pill.dart';
import 'package:clever/presentation/cv/providers/cv_generation_provider.dart';
import 'package:clever/presentation/onboarding/pages/clever_career_bank_intro_page.dart';
import 'package:clever/presentation/onboarding/pages/clever_welcome_questionnaire_page.dart';
import 'package:clever/presentation/onboarding/providers/clever_welcome_provider.dart';
import 'package:clever/presentation/onboarding/providers/onboarding_provider.dart';
import 'package:clever/presentation/profile/providers/master_profile_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:speech_to_text/speech_recognition_error.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';

class _FakeSpeechToText extends Fake implements SpeechToText {
  void Function(String status)? _onStatus;
  SpeechResultListener? _onResult;
  int stopCalls = 0;
  int cancelCalls = 0;

  @override
  Future<bool> initialize({
    void Function(SpeechRecognitionError)? onError,
    void Function(String)? onStatus,
    dynamic debugLogging = false,
    Duration finalTimeout = SpeechToText.defaultFinalTimeout,
    List<SpeechConfigOption>? options,
  }) async {
    _onStatus = onStatus;
    return true;
  }

  @override
  Future listen({
    SpeechResultListener? onResult,
    Duration? listenFor,
    Duration? pauseFor,
    String? localeId,
    SpeechSoundLevelChange? onSoundLevelChange,
    dynamic cancelOnError = false,
    dynamic partialResults = true,
    dynamic onDevice = false,
    dynamic listenMode = ListenMode.confirmation,
    dynamic sampleRate = 0,
    SpeechListenOptions? listenOptions,
  }) async {
    _onResult = onResult;
  }

  void emitTranscript(String words) {
    _onResult?.call(
      SpeechRecognitionResult([SpeechRecognitionWords(words, null, 1.0)], false),
    );
  }

  @override
  Future<void> stop() async {
    stopCalls++;
    // Mirrors the real plugin firing notListening synchronously during stop().
    _onStatus?.call('notListening');
  }

  @override
  Future<void> cancel() async {
    cancelCalls++;
    _onStatus?.call('notListening');
  }
}

class _CountingCVDataSource extends Fake implements RemoteCVDataSource {
  int parseCalls = 0;
  final List<String> parsedTexts = [];

  @override
  Future<Map<String, dynamic>> parseEntity({
    required String text,
    required String entityType,
  }) async {
    parseCalls++;
    parsedTexts.add(text);
    return {'jobTitle': text};
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('posthog_flutter'),
          (call) async => null,
        );
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Critical #3: returning user auth redirect passes through loading', () {
    testWidgets(
      'signing in on /login redirects through CleverAuthLoadingPage to /home when cloud profile exists',
      (tester) async {
        final authStream = StreamController<AppUser?>.broadcast();
        addTearDown(authStream.close);

        final refresh = ChangeNotifier();
        addTearDown(refresh.dispose);

        bool authed = false;
        bool onboarded = false;

        final router = GoRouter(
          initialLocation: AppRoutes.login,
          refreshListenable: refresh,
          redirect: (_, state) => resolveRedirect(
            location: state.uri.path,
            onboardingCompleted: onboarded,
            isAuthenticated: authed,
          ),
          routes: [
            GoRoute(
              path: AppRoutes.login,
              builder: (_, _) => const CleverLoginPage(),
            ),
            GoRoute(
              path: AppRoutes.onboardingLoading,
              builder: (_, _) => const CleverAuthLoadingPage(),
            ),
            GoRoute(
              path: AppRoutes.onboardingSteps,
              builder: (_, _) => const CleverWelcomeQuestionnairePage(),
            ),
            GoRoute(
              path: AppRoutes.home,
              builder: (_, _) => const Scaffold(body: Text('HOME_SENTINEL')),
            ),
          ],
        );

        const cloudProfile = UserProfile(
          fullName: 'Returning User',
          email: 'returning@test.com',
        );

        final container = ProviderContainer(
          overrides: [
            authStateProvider.overrideWith((ref) => authStream.stream),
            masterProfileProvider.overrideWith(
              (ref) => MasterProfileNotifier(initialState: cloudProfile),
            ),
          ],
        );
        addTearDown(container.dispose);

        container.listen<AsyncValue<AppUser?>>(authStateProvider, (_, next) {
          authed = next.value != null;
          refresh.notifyListeners();
        });
        container.listen<bool>(onboardingProvider, (_, next) {
          onboarded = next;
          refresh.notifyListeners();
        });

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp.router(
              routerConfig: router,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
            ),
          ),
        );
        await tester.pump();
        expect(find.byType(CleverLoginPage), findsOneWidget);

        // Simulate successful sign-in while onboardingCompleted == false.
        authStream.add(
          const AppUser(uid: 'u-ret', email: 'returning@test.com'),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));
        await tester.pump(const Duration(milliseconds: 400));

        expect(find.text('HOME_SENTINEL'), findsOneWidget);
        expect(container.read(onboardingProvider), isTrue);
      },
    );

    testWidgets(
      'fresh user without cloud profile routes /login -> CleverAuthLoadingPage -> /onboarding/steps without looping',
      (tester) async {
        final authStream = StreamController<AppUser?>.broadcast();
        addTearDown(authStream.close);

        final refresh = ChangeNotifier();
        addTearDown(refresh.dispose);

        bool authed = false;
        bool onboarded = false;

        final router = GoRouter(
          initialLocation: AppRoutes.login,
          refreshListenable: refresh,
          redirect: (_, state) => resolveRedirect(
            location: state.uri.path,
            onboardingCompleted: onboarded,
            isAuthenticated: authed,
          ),
          routes: [
            GoRoute(
              path: AppRoutes.login,
              builder: (_, _) => const CleverLoginPage(),
            ),
            GoRoute(
              path: AppRoutes.onboardingLoading,
              builder: (_, _) => const CleverAuthLoadingPage(),
            ),
            GoRoute(
              path: AppRoutes.onboardingSteps,
              builder: (_, _) => const CleverWelcomeQuestionnairePage(),
            ),
            GoRoute(
              path: AppRoutes.home,
              builder: (_, _) => const Scaffold(body: Text('HOME_SENTINEL')),
            ),
          ],
        );

        final container = ProviderContainer(
          overrides: [
            authStateProvider.overrideWith((ref) => authStream.stream),
            masterProfileProvider.overrideWith(
              (ref) => MasterProfileNotifier(initialState: null),
            ),
          ],
        );
        addTearDown(container.dispose);

        container.listen<AsyncValue<AppUser?>>(authStateProvider, (_, next) {
          authed = next.value != null;
          refresh.notifyListeners();
        });
        container.listen<bool>(onboardingProvider, (_, next) {
          onboarded = next;
          refresh.notifyListeners();
        });

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp.router(
              routerConfig: router,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
            ),
          ),
        );
        await tester.pump();
        expect(find.byType(CleverLoginPage), findsOneWidget);

        authStream.add(const AppUser(uid: 'u-new', email: 'new@test.com'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));
        await tester.pump(const Duration(milliseconds: 400));

        expect(find.byType(CleverWelcomeQuestionnairePage), findsOneWidget);
        expect(container.read(onboardingProvider), isFalse);
      },
    );
  });

  group('Critical #7: CleverCareerBankIntroPage disposes _sheet cleanly', () {
    testWidgets('completion lowers the sheet and going back restores it', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(440, 760);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      final container = ProviderContainer();
      addTearDown(container.dispose);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            locale: Locale('id'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: CleverCareerBankIntroPage(),
          ),
        ),
      );
      await tester.pump();
      final form = container.read(onboardingFormProvider.notifier);
      for (var step = 0; step < 5; step++) {
        form.nextPage();
      }
      await tester.pump();
      await tester.tap(find.text('mulai sekarang'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 850));

      final handle = find.byType(CleverSheetHandle);
      final inputTop = tester.getTopLeft(handle).dy;
      form.skipToFinal();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      expect(tester.getTopLeft(handle).dy, closeTo(inputTop + 760 * 0.06, 1));
      expect(find.text('mulai').hitTestable(), findsOneWidget);

      form.prevPage();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      expect(tester.getTopLeft(handle).dy, closeTo(inputTop, 1));
      expect(tester.takeException(), isNull);
    });

    testWidgets('unmounting mid-animation throws zero active-ticker errors', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(822, 1800);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            locale: Locale('id'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: CleverCareerBankIntroPage(),
          ),
        ),
      );
      await tester.pump();

      // Start the 800ms sheet forward animation and unmount mid-flight.
      await tester.tap(find.text('mulai sekarang'));
      await tester.pump(const Duration(milliseconds: 100));

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();

      expect(tester.takeException(), isNull);
    });
  });

  group('Critical #8: voice dictation cancel & confirm races', () {
    testWidgets(
      'CleverDictatePanel Cancel never calls parseEntity and Confirm calls it once',
      (tester) async {
        final speech = _FakeSpeechToText();
        final cvDs = _CountingCVDataSource();
        final parsed = <Map<String, dynamic>>[];

        await tester.pumpWidget(
          ProviderScope(
            overrides: [remoteCVDataSourceProvider.overrideWithValue(cvDs)],
            child: MaterialApp(
              locale: const Locale('en'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: Scaffold(
                body: SingleChildScrollView(
                  child: CleverDictatePanel(
                    entityType: 'experience',
                    items: const [],
                    speech: speech,
                    onParsed: parsed.add,
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pump();

        // 1. Start listening, speak, then tap Cancel (X).
        await tester.tap(find.byIcon(Icons.mic_none));
        await tester.pump();
        speech.emitTranscript('Senior Engineer at Acme');
        await tester.pump();

        await tester.tap(find.byIcon(Icons.close));
        await tester.pump();

        expect(speech.cancelCalls, 1);
        expect(cvDs.parseCalls, 0);
        expect(parsed, isEmpty);

        // 2. Start listening again, speak, then tap Confirm (check).
        await tester.tap(find.byIcon(Icons.mic_none));
        await tester.pump();
        speech.emitTranscript('Staff Engineer at Beta');
        await tester.pump();

        await tester.tap(find.byIcon(Icons.check));
        await tester.pump();

        expect(speech.stopCalls, 1);
        expect(cvDs.parseCalls, 1);
        expect(parsed, hasLength(1));
        expect(parsed.single['jobTitle'], 'Staff Engineer at Beta');
      },
    );

    testWidgets(
      'VoiceInputPill stop triggers parseEntity at most once when notListening fires',
      (tester) async {
        final speech = _FakeSpeechToText();
        final cvDs = _CountingCVDataSource();
        final parsed = <Map<String, dynamic>>[];

        await tester.pumpWidget(
          ProviderScope(
            overrides: [remoteCVDataSourceProvider.overrideWithValue(cvDs)],
            child: MaterialApp(
              locale: const Locale('en'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: Scaffold(
                body: Center(
                  child: VoiceInputPill(
                    entityType: 'experience',
                    speech: speech,
                    onParsed: parsed.add,
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pump();

        // Tap to start listening.
        await tester.tap(find.byType(VoiceInputPill));
        await tester.pump();
        speech.emitTranscript('Product Manager');
        await tester.pump();

        // Tap to stop & process (FakeSpeechToText fires notListening inside stop()).
        await tester.tap(find.byType(VoiceInputPill));
        await tester.pump(const Duration(milliseconds: 500));

        expect(speech.stopCalls, 1);
        expect(cvDs.parseCalls, 1);
        expect(parsed, hasLength(1));
      },
    );
  });

  group('Critical #9: clearLocalUserData resets cleverWelcomeProvider in memory', () {
    test(
      'wipes persisted welcome state and resets in-memory step to 0 & consented to false',
      () async {
        final container = ProviderContainer(
          overrides: [
            authStateProvider.overrideWith((ref) => Stream.value(null)),
          ],
        );
        addTearDown(container.dispose);

        await container.read(authStateProvider.future);
        final welcome = container.read(cleverWelcomeProvider.notifier);
        await Future<void>.delayed(Duration.zero);

        welcome.selectPersona(CleverPersona.jobSeeker);
        welcome.next(); // step 1
        welcome.selectBudget(CleverBudget.around50k);
        welcome.next(); // step 2
        welcome.selectSingleCv(true);
        welcome.next(); // step 3
        welcome.setApplicationsPerDay(50);
        welcome.next(); // step 4
        welcome.toggleReason(CleverReason.manualTemplate);
        welcome.next(); // step 5
        welcome.next(); // step 6
        welcome.setConsented(true);
        await Future<void>.delayed(Duration.zero);

        expect(container.read(cleverWelcomeProvider).step, 6);
        expect(container.read(cleverWelcomeProvider).consented, isTrue);

        await AccountActions.clearLocalUserData(
          container,
          keepProfileAndLibrary: false,
        );

        final after = container.read(cleverWelcomeProvider);
        expect(after.step, 0);
        expect(after.consented, isFalse);
        expect(after.persona, isNull);
        expect(after.reasons, isEmpty);

        final prefs = await SharedPreferences.getInstance();
        expect(prefs.getString('clever_welcome_state_v1'), isNull);
      },
    );
  });
}
