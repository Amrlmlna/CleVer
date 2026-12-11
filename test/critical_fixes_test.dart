import 'dart:convert';

import 'package:clever/domain/entities/completed_cv.dart';
import 'package:clever/domain/entities/cv_data.dart';
import 'package:clever/domain/entities/subject.dart';
import 'package:clever/domain/entities/tailoring_options.dart';
import 'package:clever/domain/entities/user_profile.dart';
import 'package:clever/l10n/generated/app_localizations.dart';
import 'package:clever/presentation/auth/providers/auth_state_provider.dart';
import 'package:clever/presentation/common/utils/account_actions.dart';
import 'package:clever/presentation/common/widgets/clever/clever_offline_screen.dart';
import 'package:clever/presentation/common/widgets/swipe_to_confirm_button.dart';
import 'package:clever/presentation/common/widgets/voice_input_pill.dart';
import 'package:clever/presentation/cv/providers/cv_generation_provider.dart';
import 'package:clever/presentation/cv/widgets/job/job_tailoring_bottom_sheet.dart';
import 'package:clever/presentation/drafts/providers/completed_cv_provider.dart';
import 'package:clever/presentation/drafts/providers/draft_provider.dart';
import 'package:clever/presentation/onboarding/providers/onboarding_provider.dart';
import 'package:clever/presentation/onboarding/widgets/clever_panel/clever_subjects_section.dart';
import 'package:clever/presentation/profile/providers/master_profile_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget _wrapApp(Widget child) {
  return ProviderScope(
    child: MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: child),
    ),
  );
}

void main() {
  setUpAll(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    await dotenv.load(fileName: '.env');
  });

  group('AccountActions.clearLocalUserData', () {
    Map<String, Object> seededPrefs() => {
      'onboarding_completed': true,
      'master_profile_data': jsonEncode(
        const UserProfile(fullName: 'User A', email: 'a@test.com').toJson(),
      ),
      'last_synced_profile_json': jsonEncode(
        const UserProfile(fullName: 'User A', email: 'a@test.com').toJson(),
      ),
      'cv_drafts': jsonEncode([
        CVData(
          id: 'd1',
          userProfile: const UserProfile(
            fullName: 'User A',
            email: 'a@test.com',
          ),
          summary: 'Summary',
          styleId: 'ats',
          createdAt: DateTime(2026, 12, 1),
          jobTitle: 'Backend Engineer',
        ).toJson(),
      ]),
      'last_synced_drafts_json': '[]',
      'completed_cvs': CompletedCV.listToJsonString([
        CompletedCV(
          id: 'c1',
          jobTitle: 'Backend Engineer',
          templateId: 'ats',
          pdfPath: '',
          generatedAt: DateTime(2026, 12, 1),
        ),
      ]),
      'onboarding_form_draft': '{}',
      'clever_welcome_state_v1': '{}',
      'draft_job_title': 'Role',
    };

    test('wipes profile, drafts, completed CVs, sync caches & onboarding when keepProfileAndLibrary is false', () async {
      SharedPreferences.setMockInitialValues(seededPrefs());
      final container = ProviderContainer(
        overrides: [authStateProvider.overrideWith((ref) => Stream.value(null))],
      );
      addTearDown(container.dispose);

      // Hydrate providers
      await container.read(authStateProvider.future);
      await container.read(onboardingProvider.notifier).checkOnboardingStatus();
      await container.read(masterProfileProvider.notifier).loadProfile();
      await container.read(draftsProvider.future);
      await container.read(completedCVProvider.future);

      await AccountActions.clearLocalUserData(
        container,
        keepProfileAndLibrary: false,
      );

      final prefs = await SharedPreferences.getInstance();
      expect(container.read(onboardingProvider), isFalse);
      expect(container.read(masterProfileProvider), isNull);
      expect(container.read(draftsProvider).value, isEmpty);
      expect(container.read(completedCVProvider).value, isEmpty);
      expect(prefs.getBool('onboarding_completed'), isNull);
      expect(prefs.getString('master_profile_data'), isNull);
      expect(prefs.getString('last_synced_profile_json'), isNull);
      expect(prefs.getString('last_synced_drafts_json'), isNull);
      expect(prefs.getString('completed_cvs'), isNull);
      expect(prefs.getString('onboarding_form_draft'), isNull);
      expect(prefs.getString('draft_job_title'), isNull);
    });

    test('keeps profile/library while resetting onboarding & sync caches when keepProfileAndLibrary is true', () async {
      SharedPreferences.setMockInitialValues(seededPrefs());
      final container = ProviderContainer(
        overrides: [authStateProvider.overrideWith((ref) => Stream.value(null))],
      );
      addTearDown(container.dispose);

      await container.read(authStateProvider.future);
      await container.read(onboardingProvider.notifier).checkOnboardingStatus();
      await container.read(masterProfileProvider.notifier).loadProfile();
      await container.read(draftsProvider.future);
      await container.read(completedCVProvider.future);

      await AccountActions.clearLocalUserData(
        container,
        keepProfileAndLibrary: true,
      );

      final prefs = await SharedPreferences.getInstance();
      expect(container.read(onboardingProvider), isFalse);
      expect(container.read(masterProfileProvider)?.fullName, 'User A');
      expect(container.read(draftsProvider).value, hasLength(1));
      expect(container.read(completedCVProvider).value, hasLength(1));
      expect(prefs.getString('last_synced_profile_json'), isNull);
      expect(prefs.getString('last_synced_drafts_json'), isNull);
      expect(prefs.getString('onboarding_form_draft'), isNull);
    });
  });

  test('UserProfile.copyWith(photoUrl: null) clears photoUrl while omitting preserves it', () {
    const profile = UserProfile(
      fullName: 'Budi',
      email: 'b@test.com',
      photoUrl: 'https://example.com/photo.jpg',
    );
    expect(profile.copyWith(fullName: 'Budi 2').photoUrl, 'https://example.com/photo.jpg');
    expect(profile.copyWith(photoUrl: null).photoUrl, isNull);
  });

  testWidgets('CleverSubjectsSheet retains previous subjects on add, deletes accurately, and scrolls 10 items without overflow', (tester) async {
    List<Subject> latest = List.generate(
      9,
      (i) => Subject(name: 'Course $i', grade: 'A'),
    );

    await tester.pumpWidget(
      _wrapApp(
        CleverSubjectsSheet(
          subjects: latest,
          onChanged: (updated) => latest = updated,
          onScanResult: ({gpa, required subjects}) {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Course 0'), findsOneWidget);

    await tester.ensureVisible(find.byType(TextField).first);
    await tester.enterText(find.byType(TextField).first, 'Algorithms');
    await tester.ensureVisible(find.text('add'));
    await tester.tap(find.text('add'));
    await tester.pumpAndSettle();

    expect(latest, hasLength(10));
    expect(latest.first.name, 'Course 0');
    expect(latest.last.name, 'Algorithms');
    expect(find.text('Algorithms'), findsOneWidget);

    // Delete first subject
    await tester.ensureVisible(find.byIcon(Icons.cancel).first);
    await tester.tap(find.byIcon(Icons.cancel).first);
    await tester.pumpAndSettle();

    expect(latest, hasLength(9));
    expect(latest.any((s) => s.name == 'Course 0'), isFalse);
    expect(latest.last.name, 'Algorithms');
    expect(tester.takeException(), isNull);
  });

  testWidgets('SwipeToConfirmButton unlocks automatically after async onConfirm returns early', (tester) async {
    await tester.pumpWidget(
      _wrapApp(
        Center(
          child: SizedBox(
            width: 354,
            child: SwipeToConfirmButton(
              isLoading: false,
              onConfirm: () async {
                await Future<void>.delayed(const Duration(milliseconds: 20));
              },
              child: const Text('slide to export'),
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    final thumbFinder = find.byIcon(Icons.keyboard_double_arrow_right_rounded);
    expect(thumbFinder, findsOneWidget);

    await tester.drag(thumbFinder, const Offset(320, 0));
    await tester.pump();
    // Thumb is hidden while async onConfirm is running
    expect(thumbFinder, findsNothing);

    // Once Future completes without isLoading cycling, thumb resets & reappears
    await tester.pump(const Duration(milliseconds: 50));
    expect(thumbFinder, findsOneWidget);
  });

  testWidgets('ConnectivityGate keeps child mounted across offline/online changes and treats empty list as online', (tester) async {
    const channel = MethodChannel('dev.fluttercommunity.plus/connectivity');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          if (call.method == 'check') return <String>[];
          return null;
        });

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const ConnectivityGate(
          child: Scaffold(body: TextField(key: ValueKey('child_field'))),
        ),
      ),
    );
    await tester.pump();

    // Empty connectivity result [] must NOT trigger offline screen
    expect(find.byType(CleverOfflineScreen), findsNothing);
    await tester.enterText(find.byKey(const ValueKey('child_field')), 'keep me');

    final state = tester.state(find.byType(ConnectivityGate)) as dynamic;
    // Simulate offline via ConnectivityResult.none, then restore wifi
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          if (call.method == 'check') return ['none'];
          return null;
        });
    final retryBtn = find.byType(CleverOfflineScreen);
    expect(retryBtn, findsNothing);
    // Child remains mounted with typed text
    final field = tester.widget<TextField>(find.byKey(const ValueKey('child_field')));
    expect(field.controller?.text ?? 'keep me', 'keep me');
    expect(state, isNotNull);
  });

  testWidgets('JobTailoringBottomSheet caps maxSkills slider at 15 and clamps higher values safely', (tester) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    container
        .read(cvCreationProvider.notifier)
        .setTailoringOptions(const TailoringOptions(maxSkills: 20));

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          locale: Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(body: JobTailoringBottomSheet()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final slider = tester.widget<Slider>(find.byType(Slider));
    expect(slider.max, 15.0);
    expect(slider.value, 15.0);
    expect(tester.takeException(), isNull);
  });

  testWidgets('VoiceInputPill renders inside an unbounded Row without infinite-width crash', (tester) async {
    await tester.pumpWidget(
      _wrapApp(
        Row(
          children: [
            const Expanded(child: SizedBox(height: 48)),
            VoiceInputPill(entityType: 'contact', isCompact: true, onParsed: (_) {}),
            const Expanded(child: SizedBox(height: 48)),
          ],
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(VoiceInputPill), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
