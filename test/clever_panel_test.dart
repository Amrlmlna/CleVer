import 'dart:convert';

import 'package:clever/l10n/generated/app_localizations.dart';
import 'package:clever/presentation/onboarding/providers/onboarding_provider.dart';
import 'package:clever/presentation/onboarding/widgets/clever_panel/clever_header_step.dart';
import 'package:clever/presentation/profile/widgets/experience_bottom_sheet.dart';
import 'package:clever/presentation/common/widgets/clever/clever_button.dart';
import 'package:clever/presentation/common/widgets/clever/clever_dictate_panel.dart';
import 'package:clever/presentation/onboarding/widgets/clever_panel/clever_experience_step.dart';
import 'package:clever/presentation/onboarding/widgets/clever_panel/clever_list_step_widgets.dart';
import 'package:clever/presentation/onboarding/widgets/clever_panel/clever_method_choice_step.dart';
import 'package:clever/presentation/onboarding/widgets/clever_panel/clever_complete_step.dart';
import 'package:clever/presentation/onboarding/widgets/clever_panel/clever_skills_step.dart';
import 'package:clever/domain/entities/user_profile.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('panel draft persistence', () {
    test('state round-trips through json', () {
      final state = OnboardingState(
        currentPage: 2,
        formData: UserProfile(
          fullName: 'Budi',
          email: 'budi@mail.id',
          phoneNumber: '0812',
          birthDate: '2001-01-22T00:00:00.000',
          gender: 'male',
          experience: [],
          education: [],
          skills: [],
          certifications: [],
        ),
      );

      final restored = OnboardingState.fromJson(
        jsonDecode(jsonEncode(state.toJson())) as Map<String, dynamic>,
      );

      expect(restored.currentPage, 2);
      expect(restored.formData.fullName, 'Budi');
      expect(restored.formData.phoneNumber, '0812');
      expect(restored.formData.gender, 'male');
    });

    test('hasAnyData reflects user input', () {
      final empty = OnboardingState(
        currentPage: 0,
        formData: UserProfile(
          fullName: '',
          email: '',
          experience: [],
          education: [],
          skills: [],
          certifications: [],
        ),
      );
      expect(empty.hasAnyData, isFalse);

      expect(
        empty
            .copyWith(formData: empty.formData.copyWith(fullName: 'Budi'))
            .hasAnyData,
        isTrue,
      );
      expect(
        empty
            .copyWith(formData: empty.formData.copyWith(gender: 'male'))
            .hasAnyData,
        isTrue,
      );
    });

    test('notifier persists a draft that a fresh notifier restores', () async {
      final writer = ProviderContainer();
      writer.listen(onboardingFormProvider, (_, __) {});
      addTearDown(writer.dispose);
      final notifier = writer.read(onboardingFormProvider.notifier);
      await Future<void>.delayed(Duration.zero);

      notifier.updateName('Budi');
      notifier.updateGender('male');
      await Future<void>.delayed(Duration.zero);

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('onboarding_form_draft'), isNotNull);

      final reader = ProviderContainer();
      reader.listen(onboardingFormProvider, (_, __) {});
      addTearDown(reader.dispose);
      final restored = reader.read(onboardingFormProvider.notifier);
      await Future<void>.delayed(Duration.zero);
      expect(restored.state.formData.fullName, 'Budi');
      expect(restored.state.formData.gender, 'male');
    });

    test('discardDraft resets state and clears storage', () async {
      final container = ProviderContainer();
      container.listen(onboardingFormProvider, (_, __) {});
      addTearDown(container.dispose);
      final notifier = container.read(onboardingFormProvider.notifier);
      await Future<void>.delayed(Duration.zero);

      notifier.updateName('Budi');
      await Future<void>.delayed(Duration.zero);
      await notifier.discardDraft();

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('onboarding_form_draft'), isNull);
      expect(container.read(onboardingFormProvider).hasAnyData, isFalse);
    });
  });

  group('CleverHeaderStep', () {
    late ProviderContainer container;

    setUp(() {
      container = ProviderContainer();
      container.listen(onboardingFormProvider, (_, __) {});
    });

    tearDown(() => container.dispose());

    testWidgets('requires a name before advancing', (tester) async {
      var advanced = 0;
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            locale: const Locale('id'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(body: CleverHeaderStep(onNext: () => advanced++)),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 400));

      await tester.tap(find.text('lanjut'));
      await tester.pump();
      expect(advanced, 0);

      await tester.enterText(find.byType(TextFormField).first, 'Budi');
      await tester.pump();
      expect(container.read(onboardingFormProvider).formData.fullName, 'Budi');

      await tester.tap(find.text('lanjut'));
      await tester.pump();
      expect(advanced, 1);
    });

    testWidgets('gender chips write stable ids into the form state', (
      tester,
    ) async {
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            locale: const Locale('id'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(body: CleverHeaderStep(onNext: () {})),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 400));

      await tester.drag(
        find.byType(SingleChildScrollView),
        const Offset(0, -300),
      );
      await tester.pump(const Duration(milliseconds: 400));
      await tester.tap(find.text('wanita'));
      await tester.pump();
      expect(container.read(onboardingFormProvider).formData.gender, 'female');
    });
  });

  group('CleverMethodChoiceStep', () {
    testWidgets('cerita card advances to manual entry', (tester) async {
      var manual = false;
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('id'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: CleverMethodChoiceStep(
              onManualEntry: () => manual = true,
              onImportSuccess: (_) {},
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 400));

      await tester.tap(find.text('cerita'));
      await tester.pump();
      expect(manual, isTrue);
    });

    testWidgets('scan card opens the upload sheet', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('id'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: CleverMethodChoiceStep(
              onManualEntry: () {},
              onImportSuccess: (_) {},
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 400));

      await tester.tap(find.text('scan'));
      await tester.pumpAndSettle();
      expect(find.text('unggah foto'), findsOneWidget);
      expect(find.text('unggah file'), findsOneWidget);
    });
  });

  group('CleverExperienceStep', () {
    testWidgets('empty state shows dynamic skip label and opens add sheet', (
      tester,
    ) async {
      final container = ProviderContainer();
      container.listen(onboardingFormProvider, (_, __) {});
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            locale: const Locale('id'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(body: CleverExperienceStep(onNext: () {})),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.text('masih kosong nih'), findsOneWidget);
      expect(find.text('lewati'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.add));
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byType(ExperienceBottomSheet), findsOneWidget);
    });

    testWidgets(
      'empty state uses PNG asset that loads cleanly on compact 360x640 viewport',
      (tester) async {
        tester.view.physicalSize = const Size(720, 1280);
        tester.view.devicePixelRatio = 2.0;
        addTearDown(tester.view.reset);

        final container = ProviderContainer();
        container.listen(onboardingFormProvider, (_, __) {});
        addTearDown(container.dispose);

        final assetData = await rootBundle.load(
          'assets/images/EmptyStateImage.png',
        );
        final bytes = assetData.buffer.asUint8List();
        expect(bytes.length, greaterThan(4));
        expect(bytes.sublist(0, 4), [0x89, 0x50, 0x4E, 0x47]);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp(
              locale: const Locale('id'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: Scaffold(body: CleverExperienceStep(onNext: () {})),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 400));

        final emptyImageFinder = find.descendant(
          of: find.byType(CleverListEmptyState),
          matching: find.byType(Image),
        );
        expect(emptyImageFinder, findsOneWidget);
        final imageWidget = tester.widget<Image>(emptyImageFinder);
        expect(
          imageWidget.image,
          const AssetImage('assets/images/EmptyStateImage.png'),
        );
        expect(imageWidget.width, 207);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets('non-empty state lists entries with lanjut label', (
      tester,
    ) async {
      final container = ProviderContainer();
      container.listen(onboardingFormProvider, (_, __) {});
      addTearDown(container.dispose);
      container.read(onboardingFormProvider.notifier).updateExperience([
        const Experience(
          id: '1',
          jobTitle: 'software engineer',
          description: 'built things',
          companyName: 'Google',
          startDate: '2021',
        ),
      ]);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            locale: const Locale('id'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(body: CleverExperienceStep(onNext: () {})),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.text('software engineer'), findsOneWidget);
      expect(find.text('Google · 2021 – sekarang'), findsOneWidget);
      expect(find.text('lewati'), findsNothing);
      expect(find.text('lanjut'), findsOneWidget);
    });
  });

  group('ExperienceBottomSheet', () {
    testWidgets('opens on the ketik tab with uncaptured tips', (tester) async {
      Experience? saved;
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('id'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Builder(
              builder: (context) => Center(
                child: CleverButton(
                  label: 'buka',
                  onTap: () async {
                    saved = await ExperienceBottomSheet.show(context);
                  },
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 400));

      await tester.tap(find.text('buka'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      // Form tab is the default, and nothing is captured yet.
      expect(find.text('ketik'), findsOneWidget);
      expect(find.byIcon(Icons.do_not_disturb_on), findsNothing);

      // Switch to dikte: all four tips must be uncaptured.
      await tester.tap(find.text('dikte'));
      await tester.pump(const Duration(milliseconds: 400));

      // All four tips must be uncaptured on a fresh add.
      expect(find.byType(CleverDictatePanel), findsOneWidget);
      expect(find.byIcon(Icons.do_not_disturb_on), findsNWidgets(4));
      expect(find.byIcon(Icons.check_circle), findsNothing);
      expect(saved, isNull);
    });

    test('draft restores the page the user closed on', () async {
      final writer = ProviderContainer();
      writer.listen(onboardingFormProvider, (_, __) {});
      addTearDown(writer.dispose);
      final notifier = writer.read(onboardingFormProvider.notifier);
      await Future<void>.delayed(Duration.zero);

      notifier.updateName('Budi');
      notifier.nextPage(); // -> method choice (1)
      notifier.nextPage(); // -> experience (2)
      await Future<void>.delayed(Duration.zero);

      // Simulates an app restart: a brand-new container restores the draft.
      final reader = ProviderContainer();
      reader.listen(onboardingFormProvider, (_, __) {});
      addTearDown(reader.dispose);
      final restored = reader.read(onboardingFormProvider.notifier);
      await Future<void>.delayed(Duration.zero);

      expect(restored.state.currentPage, 2);
      expect(restored.state.formData.fullName, 'Budi');
    });
  });

  group('CleverCompleteStep', () {
    late ProviderContainer container;

    setUp(() {
      container = ProviderContainer();
      container.listen(onboardingFormProvider, (_, __) {});
    });

    tearDown(() => container.dispose());

    testWidgets('summary rows scroll instead of overflowing a short sheet', (
      tester,
    ) async {
      // The device that reported the overflow gave the step ~670px against
      // ~694px of fixed content; a 560px box forces the rows to scroll while
      // leaving room for the (Ahem-font, wider) fixed section.
      tester.view.physicalSize = const Size(822, 1800);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.reset);

      container.read(onboardingFormProvider.notifier).updateName('Budi');

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            locale: const Locale('id'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const Scaffold(
              body: Center(
                child: SizedBox(
                  width: 360,
                  height: 560,
                  child: CleverCompleteStep(onFinish: _noFinish),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.text('semua siap!'), findsOneWidget);
      expect(find.text('mulai'), findsOneWidget);
      // All five rows exist even though the box is shorter than their fixed
      // height — they scroll instead of blowing the column.
      expect(find.byType(Scrollable), findsWidgets);
    });

    testWidgets(
      'compact 360x640 summary keeps single-line labels with long name and counts',
      (tester) async {
        tester.view.physicalSize = const Size(720, 1280);
        tester.view.devicePixelRatio = 2.0;
        addTearDown(tester.view.reset);

        final notifier = container.read(onboardingFormProvider.notifier);
        notifier.updateName('RAHAYU SULISTIONINGSIH');
        notifier.updateExperience([
          for (var i = 0; i < 3; i++)
            Experience(
              id: 'exp-$i',
              jobTitle: 'Engineer $i',
              companyName: 'PT Maju',
              startDate: '2022-01',
              description: 'Did work',
            ),
        ]);
        notifier.updateEducation(const [
          Education(
            id: 'edu-0',
            degree: 'S1',
            schoolName: 'Universitas Indonesia',
            startDate: '2018-09',
          ),
        ]);
        notifier.updateCertifications([
          for (var i = 0; i < 2; i++)
            Certification(
              id: 'cert-$i',
              name: 'Cert $i',
              issuer: 'Issuer',
              date: DateTime(2024, 1, 1),
            ),
        ]);
        notifier.updateSkills([
          for (var i = 0; i < 4; i++) Skill(name: 'Skill $i'),
        ]);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp(
              locale: const Locale('id'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: const Scaffold(
                body: Center(
                  child: SizedBox(
                    width: 360,
                    height: 640,
                    child: CleverCompleteStep(onFinish: _noFinish),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 500));

        expect(find.text('5 dari 5'), findsOneWidget);
        expect(find.text('RAHAYU SULISTIONINGSIH'), findsOneWidget);
        expect(find.text('3 entri'), findsOneWidget);
        expect(find.text('1 entri'), findsOneWidget);
        expect(find.text('2 entri'), findsOneWidget);
        expect(find.text('4 entri'), findsOneWidget);
        expect(find.text('skill kamu apa aja?'), findsNothing);

        for (final label in [
          'informasi kontak',
          'pengalaman',
          'pendidikan',
          'sertifikasi',
          'keahlian',
        ]) {
          final finder = find.text(label);
          expect(finder, findsOneWidget);
          expect(tester.widget<Text>(finder).maxLines, 1);
        }
      },
    );
  });

  group('CleverSkillsStep (staging order)', () {
    late ProviderContainer container;

    setUp(() {
      container = ProviderContainer();
      container.listen(onboardingFormProvider, (_, __) {});
    });

    tearDown(() => container.dispose());

    testWidgets('title sits above the daftar header, non-empty chips render', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(822, 1800);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.reset);

      container.read(onboardingFormProvider.notifier).updateSkills([
        const Skill(name: 'public speaking'),
      ]);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            locale: const Locale('id'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const Scaffold(
              body: CleverSkillsStep(onNext: _noFinish),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 400));

      // Staging: h1 title + subtitle FIRST, then the daftar row — the old
      // build had the order reversed with no gap before the content.
      final titleTop = tester.getTopLeft(find.text('skill kamu apa aja?')).dy;
      final daftarTop = tester.getTopLeft(find.text('daftar')).dy;
      expect(titleTop, lessThan(daftarTop));
      expect(find.text('public speaking'), findsOneWidget);
    });
  });
}

void _noFinish() {}
