import 'dart:convert';

import 'package:clever/core/theme/clever/clever_colors.dart';
import 'package:clever/data/datasources/remote_cv_datasource.dart';
import 'package:clever/domain/entities/completed_cv.dart';
import 'package:clever/domain/entities/user_profile.dart';
import 'package:clever/l10n/generated/app_localizations.dart';
import 'package:clever/presentation/auth/widgets/email_verification_bottom_sheet.dart';
import 'package:clever/presentation/common/widgets/clever/clever_dictate_panel.dart';
import 'package:clever/presentation/common/widgets/clever/clever_gender_chips.dart';
import 'package:clever/presentation/common/widgets/clever_cv_card.dart';
import 'package:clever/presentation/common/widgets/swipe_to_confirm_button.dart';
import 'package:clever/presentation/common/widgets/university_picker.dart';
import 'package:clever/presentation/common/widgets/voice_input_pill.dart';
import 'package:clever/presentation/cv/providers/cv_generation_provider.dart';
import 'package:clever/presentation/legal/data/clever_legal_doc.dart';
import 'package:clever/presentation/legal/pages/clever_legal_page.dart';
import 'package:clever/presentation/onboarding/providers/clever_welcome_provider.dart';
import 'package:clever/presentation/onboarding/providers/onboarding_provider.dart';
import 'package:clever/presentation/onboarding/widgets/clever_panel/clever_complete_step.dart';
import 'package:clever/presentation/onboarding/widgets/clever_panel/clever_header_step.dart';
import 'package:clever/presentation/onboarding/widgets/clever_welcome/clever_application_slider.dart';
import 'package:clever/presentation/onboarding/widgets/clever_welcome/clever_budget_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:speech_to_text/speech_recognition_error.dart';
import 'package:speech_to_text/speech_to_text.dart';

class _StubSpeech extends Fake implements SpeechToText {
  int listenCalls = 0;

  @override
  Future<bool> initialize({
    void Function(SpeechRecognitionError)? onError,
    void Function(String)? onStatus,
    dynamic debugLogging = false,
    Duration finalTimeout = SpeechToText.defaultFinalTimeout,
    List<SpeechConfigOption>? options,
  }) async => true;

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
    listenCalls++;
  }

  @override
  Future<void> stop() async {}

  @override
  Future<void> cancel() async {}
}

class _StubCVDataSource extends Fake implements RemoteCVDataSource {
  int parseCalls = 0;

  @override
  Future<Map<String, dynamic>> parseEntity({
    required String text,
    required String entityType,
  }) async {
    parseCalls++;
    return {};
  }
}

Widget _wrap(Widget child, {ProviderContainer? container}) {
  final app = MaterialApp(
    locale: const Locale('en'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(body: child),
  );
  if (container != null) {
    return UncontrolledProviderScope(container: container, child: app);
  }
  return ProviderScope(child: app);
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('High #1: CleverApplicationSlider icon alignment', () {
    testWidgets('all 3 stop icons align cleanly at -0.8, 0.0, +0.8', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          SizedBox(
            width: 320,
            child: CleverApplicationSlider(value: 10, onChanged: (_) {}),
          ),
        ),
      );
      await tester.pump();

      final aligns = tester
          .widgetList<Align>(
            find.descendant(
              of: find.byType(SliderTrack),
              matching: find.byType(Align),
            ),
          )
          .map((a) => (a.alignment as Alignment).x)
          .toList();

      expect(aligns, hasLength(3));
      expect(aligns[0], closeTo(-0.8, 0.001));
      expect(aligns[1], closeTo(0.0, 0.001));
      expect(aligns[2], closeTo(0.8, 0.001));
    });
  });

  group('High #2 & #3: Onboarding submit order, CV import merge, draft race & location', () {
    test('submit clears draft and runs beforeComplete BEFORE onboardingProvider flips true', () async {
      final container = ProviderContainer();
      container.listen(onboardingFormProvider, (_, _) {});
      addTearDown(container.dispose);

      final events = <String>[];
      container.listen<bool>(onboardingProvider, (_, next) {
        if (next) events.add('onboardingCompleted');
      });

      final notifier = container.read(onboardingFormProvider.notifier);
      await Future<void>.delayed(Duration.zero);
      notifier.updateName('Budi');
      await Future<void>.delayed(Duration.zero);

      await notifier.submit(
        beforeComplete: () {
          events.add('beforeComplete');
          expect(container.read(onboardingProvider), isFalse);
        },
      );

      expect(events, ['beforeComplete', 'onboardingCompleted']);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('onboarding_form_draft'), isNull);
    });

    test('populateFromImport merges Step 0 fields when scanned CV omits them', () async {
      final container = ProviderContainer();
      container.listen(onboardingFormProvider, (_, _) {});
      addTearDown(container.dispose);

      final notifier = container.read(onboardingFormProvider.notifier);
      await Future<void>.delayed(Duration.zero);

      notifier.updateName('Siti');
      notifier.updateEmail('siti@mail.id');
      notifier.updatePhone('081234');
      notifier.updateLocation('Jakarta');
      notifier.updateBirthDate('1998-05-01T00:00:00.000');
      notifier.updateGender('female');

      // Imported CV only supplies name and skills, omitting personal metadata.
      notifier.populateFromImport(
        const UserProfile(
          fullName: 'Siti Rahma',
          email: '',
          skills: [Skill(name: 'Flutter')],
        ),
      );

      final data = container.read(onboardingFormProvider).formData;
      expect(data.fullName, 'Siti Rahma');
      expect(data.email, 'siti@mail.id');
      expect(data.phoneNumber, '081234');
      expect(data.location, 'Jakarta');
      expect(data.birthDate, '1998-05-01T00:00:00.000');
      expect(data.gender, 'female');
      expect(data.skills.map((s) => s.name), ['Flutter']);
    });

    test('CleverWelcomeState.fromJson clamps step and early tap beats async _restore', () async {
      final clampedHigh = CleverWelcomeState.fromJson({'step': 99});
      final clampedLow = CleverWelcomeState.fromJson({'step': -5});
      expect(clampedHigh.step, CleverWelcomeState.stepCount - 1);
      expect(clampedLow.step, 0);

      SharedPreferences.setMockInitialValues({
        'clever_welcome_state_v1': jsonEncode(
          const CleverWelcomeState(
            step: 3,
            persona: CleverPersona.student,
          ).toJson(),
        ),
      });

      final container = ProviderContainer();
      addTearDown(container.dispose);
      final notifier = container.read(cleverWelcomeProvider.notifier);

      // Tap immediately before async _restore() resolves.
      notifier.selectPersona(CleverPersona.careerSwitcher);
      await Future<void>.delayed(Duration.zero);

      expect(container.read(cleverWelcomeProvider).persona, CleverPersona.careerSwitcher);
      expect(container.read(cleverWelcomeProvider).step, 0);
    });

    testWidgets('CleverHeaderStep renders location field wired to updateLocation', (
      tester,
    ) async {
      final container = ProviderContainer();
      container.listen(onboardingFormProvider, (_, _) {});
      addTearDown(container.dispose);

      await tester.pumpWidget(
        _wrap(
          SizedBox(height: 700, child: CleverHeaderStep(onNext: () {})),
          container: container,
        ),
      );
      await tester.pump();

      await tester.drag(
        find.byType(SingleChildScrollView),
        const Offset(0, -400),
      );
      await tester.pump();

      final locationField = find.byType(TextFormField).last;
      await tester.enterText(locationField, 'Bandung');
      await tester.pump();

      expect(container.read(onboardingFormProvider).formData.location, 'Bandung');
    });
  });

  group('High #4: CleverBudgetPicker sync & CleverCompleteStep back/isSaving', () {
    testWidgets('CleverBudgetPicker jumps wheel when selectedIndex updates', (
      tester,
    ) async {
      final labels = ['Rp0', 'Rp30k', 'Rp50k', 'Rp100k+'];
      int selected = 0;
      late StateSetter setHostState;

      await tester.pumpWidget(
        _wrap(
          StatefulBuilder(
            builder: (context, setState) {
              setHostState = setState;
              return CleverBudgetPicker(
                values: labels,
                selectedIndex: selected,
                onSelected: (_) {},
              );
            },
          ),
        ),
      );
      await tester.pump();

      setHostState(() => selected = 2);
      await tester.pump();

      final wheel = tester.widget<ListWheelScrollView>(
        find.byType(ListWheelScrollView),
      );
      final controller = wheel.controller! as FixedExtentScrollController;
      expect(controller.selectedItem, 2);
    });

    testWidgets('CleverCompleteStep wires back button and ignores double-submit while saving', (
      tester,
    ) async {
      final container = ProviderContainer();
      container.listen(onboardingFormProvider, (_, _) {});
      addTearDown(container.dispose);

      final notifier = container.read(onboardingFormProvider.notifier);
      notifier.updateName('Budi');
      notifier.skipToFinal();
      expect(container.read(onboardingFormProvider).currentPage, 6);

      var finishCalls = 0;
      await tester.pumpWidget(
        _wrap(
          CleverCompleteStep(onFinish: () => finishCalls++),
          container: container,
        ),
      );
      await tester.pump();

      final startPosition = tester.getCenter(find.byType(ElevatedButton));
      await tester.tapAt(startPosition);
      expect(finishCalls, 1);

      await tester.tap(find.byIcon(Icons.arrow_back));
      await tester.pump();
      expect(container.read(onboardingFormProvider).currentPage, 5);

      // While isSaving is true, tapping Start Now does nothing.
      notifier.state = notifier.state.copyWith(isSaving: true);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      await tester.tapAt(startPosition);
      await tester.pump();
      expect(finishCalls, 1);
    });
  });

  group('High #6 & #7: EmailVerificationBottomSheet error retention & CleverLegalPage didUpdateWidget', () {
    testWidgets('EmailVerificationBottomSheet stays open when onVerified throws', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          Builder(
            builder: (context) => ElevatedButton(
              onPressed: () => EmailVerificationBottomSheet.show(
                context,
                title: 'Delete',
                primaryButtonLabel: 'Confirm Delete',
                requireEmailVerification: false,
                showEmailHelpers: false,
                onVerified: () async => throw Exception('delete failed'),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      );

      await tester.tap(find.text('open'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byType(EmailVerificationBottomSheet), findsOneWidget);

      await tester.tap(find.text('Confirm Delete'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      // Sheet must remain open after onVerified throws.
      expect(find.byType(EmailVerificationBottomSheet), findsOneWidget);
    });

    testWidgets('CleverLegalPage updates displayed doc in didUpdateWidget', (
      tester,
    ) async {
      CleverLegalDoc current = CleverLegalDoc.privacy;
      late StateSetter setHostState;

      await tester.pumpWidget(
        _wrap(
          StatefulBuilder(
            builder: (context, setState) {
              setHostState = setState;
              return CleverLegalPage(doc: current);
            },
          ),
        ),
      );
      await tester.pump();

      final l10n = AppLocalizations.of(
        tester.element(find.byType(CleverLegalPage)),
      )!;
      expect(find.text(l10n.legalSwitchToTerms), findsOneWidget);

      setHostState(() => current = CleverLegalDoc.terms);
      await tester.pump();
      expect(find.text(l10n.legalSwitchToPrivacy), findsOneWidget);
    });
  });

  group('High #8: Common widgets & AI auth guards', () {
    testWidgets('CleverGenderChips uses high-contrast inverse fill on light canvas and canvas fill on dark', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          Column(
            children: [
              CleverGenderChips(selected: 'male', onSelect: (_) {}),
              CleverGenderChips(
                selected: 'male',
                onDark: true,
                onSelect: (_) {},
              ),
            ],
          ),
        ),
      );
      await tester.pump();

      final chips = find.byType(CleverGenderChips);
      final lightSelected = tester.widget<Container>(
        find.descendant(of: chips.first, matching: find.byType(Container)).first,
      );
      final darkSelected = tester.widget<Container>(
        find.descendant(of: chips.last, matching: find.byType(Container)).first,
      );

      expect(
        (lightSelected.decoration! as BoxDecoration).color,
        CleverColors.surfaceInverse,
      );
      expect(
        (darkSelected.decoration! as BoxDecoration).color,
        CleverColors.bgCanvas,
      );
    });

    testWidgets('CleverCvCard fires onTap callback', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        _wrap(
          SizedBox(
            width: 180,
            height: 240,
            child: CleverCvCard(
              cv: CompletedCV(
                id: 'c1',
                jobTitle: 'Engineer',
                templateId: 'ats',
                pdfPath: '',
                generatedAt: DateTime(2026, 1, 1),
              ),
              onTap: () => taps++,
            ),
          ),
        ),
      );
      await tester.pump();

      await tester.tap(find.byType(CleverCvCard));
      expect(taps, 1);
    });

    testWidgets('SwipeToConfirmButton resets thumb after synchronous onConfirm', (
      tester,
    ) async {
      var confirmed = 0;
      await tester.pumpWidget(
        _wrap(
          Padding(
            padding: const EdgeInsets.all(16),
            child: SwipeToConfirmButton(
              onConfirm: () => confirmed++,
              child: const Text('Slide'),
            ),
          ),
        ),
      );
      await tester.pump();

      await tester.drag(
        find.byIcon(Icons.keyboard_double_arrow_right_rounded),
        const Offset(600, 0),
      );
      await tester.pump();
      await tester.pump();

      expect(confirmed, 1);
      // Thumb is back instead of permanently stuck hidden.
      expect(
        find.byIcon(Icons.keyboard_double_arrow_right_rounded),
        findsOneWidget,
      );
    });

    testWidgets('UniversityPicker rejects whitespace-only input cleanly', (
      tester,
    ) async {
      final controller = TextEditingController(text: '   ');
      addTearDown(controller.dispose);
      final formKey = GlobalKey<FormState>();

      await tester.pumpWidget(
        _wrap(Form(key: formKey, child: UniversityPicker(controller: controller))),
      );
      await tester.pump();

      expect(formKey.currentState!.validate(), isFalse);
    });

    testWidgets('CleverDictatePanel and VoiceInputPill block listening when authCheck fails', (
      tester,
    ) async {
      final speech = _StubSpeech();
      final cvDs = _StubCVDataSource();
      var authChecks = 0;

      await tester.pumpWidget(
        ProviderScope(
          overrides: [remoteCVDataSourceProvider.overrideWithValue(cvDs)],
          child: MaterialApp(
            locale: const Locale('en'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: SingleChildScrollView(
                child: Column(
                  children: [
                    CleverDictatePanel(
                      entityType: 'experience',
                      items: const [],
                      speech: speech,
                      authCheck: (_) {
                        authChecks++;
                        return false;
                      },
                      onParsed: (_) {},
                    ),
                    SizedBox(
                      width: 300,
                      child: VoiceInputPill(
                        entityType: 'experience',
                        speech: speech,
                        authCheck: (_) {
                          authChecks++;
                          return false;
                        },
                        onParsed: (_) {},
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 500));

      await tester.tap(find.byIcon(Icons.mic_none));
      await tester.pump();
      await tester.tap(find.byType(VoiceInputPill));
      await tester.pump(const Duration(milliseconds: 500));

      expect(authChecks, 2);
      expect(speech.listenCalls, 0);
      expect(cvDs.parseCalls, 0);
    });
  });
}
