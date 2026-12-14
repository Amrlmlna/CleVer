import 'dart:convert';

import 'package:clever/l10n/generated/app_localizations.dart';
import 'package:clever/presentation/onboarding/pages/clever_welcome_questionnaire_page.dart';
import 'package:clever/presentation/onboarding/providers/clever_welcome_provider.dart';
import 'package:clever/presentation/onboarding/widgets/clever_welcome/clever_application_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Walks the notifier to the consent step with every answer given.
void seedFinalStep(CleverWelcomeNotifier notifier) {
  notifier
    ..selectPersona(CleverPersona.student)
    ..next()
    ..selectBudget(CleverBudget.under20k)
    ..next()
    ..selectSingleCv(true)
    ..next()
    ..next() // applications-per-day keeps its default
    ..toggleReason(CleverReason.companyResearch)
    ..next()
    ..next(); // social proof
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('CleverWelcomeState json round-trip', () {
    test('preserves every field', () {
      const state = CleverWelcomeState(
        step: 4,
        persona: CleverPersona.jobSeeker,
        budget: CleverBudget.around50k,
        hasSingleCv: false,
        applicationsPerDay: 42,
        reasons: {CleverReason.manualTemplate, CleverReason.repeatedForms},
        consented: true,
        discoverySource: CleverDiscoverySource.tiktok,
      );

      final restored = CleverWelcomeState.fromJson(
        jsonDecode(jsonEncode(state.toJson())) as Map<String, dynamic>,
      );

      expect(restored.step, state.step);
      expect(restored.persona, state.persona);
      expect(restored.budget, state.budget);
      expect(restored.hasSingleCv, state.hasSingleCv);
      expect(restored.applicationsPerDay, state.applicationsPerDay);
      expect(restored.reasons, state.reasons);
      expect(restored.consented, state.consented);
      expect(restored.discoverySource, CleverDiscoverySource.tiktok);
    });

    test('saved agreement step still leads to the optional discovery step', () {
      final restored = CleverWelcomeState.fromJson({
        'step': 6,
        'consented': true,
      });

      expect(restored.currentStep, CleverWelcomeStep.agreement);
      expect(restored.isComplete, isFalse);
      expect(restored.discoverySource, isNull);
    });

    test('falls back to defaults on unknown values', () {
      final restored = CleverWelcomeState.fromJson({
        'step': 'bogus',
        'persona': 'nope',
        'reasons': 'nope',
      });

      expect(restored.step, 0);
      expect(restored.persona, isNull);
      expect(restored.reasons, isEmpty);
    });
  });

  group('CleverWelcomeNotifier gating', () {
    late ProviderContainer container;
    late CleverWelcomeNotifier notifier;

    setUp(() {
      container = ProviderContainer();
      notifier = container.read(cleverWelcomeProvider.notifier);
    });

    tearDown(() => container.dispose());

    test('cannot advance without answering', () {
      expect(notifier.state.canContinue, isFalse);
      notifier.next();
      expect(notifier.state.step, 0);
    });

    test('advances after answering and steps back', () {
      notifier.selectPersona(CleverPersona.student);
      notifier.next();
      expect(notifier.state.step, 1);
      notifier.back();
      expect(notifier.state.step, 0);
    });

    test('multi-select toggles reasons both ways', () {
      notifier.toggleReason(CleverReason.repromptAi);
      notifier.toggleReason(CleverReason.manualTemplate);
      expect(notifier.state.reasons.length, 2);
      notifier.toggleReason(CleverReason.repromptAi);
      expect(notifier.state.reasons, {CleverReason.manualTemplate});
    });

    test('final step is gated on both consents', () {
      seedFinalStep(notifier);

      expect(notifier.state.step, 6);
      expect(notifier.state.canContinue, isFalse);
      notifier.next();
      expect(notifier.state.step, 6);

      notifier.setConsented(true);
      expect(notifier.state.canContinue, isTrue);
      notifier.next();
      expect(notifier.state.currentStep, CleverWelcomeStep.discovery);
      expect(notifier.state.isComplete, isTrue);
    });
  });

  testWidgets('application slider snaps to the three stops', (tester) async {
    int? selected;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CleverApplicationSlider(
            value: 50,
            onChanged: (v) => selected = v,
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 400));

    final track = tester.getRect(find.byType(SliderTrack));
    await tester.tapAt(Offset(track.left + track.width - 2, track.center.dy));
    await tester.pump(const Duration(milliseconds: 400));
    expect(selected, 100);

    await tester.tapAt(Offset(track.left + 2, track.center.dy));
    await tester.pump(const Duration(milliseconds: 400));
    expect(selected, 10);
  });

  testWidgets('questionnaire page advances and fires onCompleted', (
    tester,
  ) async {
    final seeded = CleverWelcomeNotifier();
    seedFinalStep(seeded);

    var completed = 0;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [cleverWelcomeProvider.overrideWith((ref) => seeded)],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: CleverWelcomeQuestionnairePage(onCompleted: () => completed++),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('7/9'), findsOneWidget);
    expect(find.byType(Checkbox), findsOneWidget);
    expect(find.textContaining('read more', findRichText: true), findsOneWidget);

    // Final step's next control is the staging icon-only pill.
    final nextButton = find.ancestor(
      of: find.byIcon(Icons.arrow_outward).last,
      matching: find.byType(ElevatedButton),
    );
    await tester.tap(nextButton);
    await tester.pump(const Duration(milliseconds: 400));
    expect(completed, 0);

    await tester.tap(find.byType(Checkbox));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(nextButton);
    await tester.pump(const Duration(milliseconds: 400));
    expect(completed, 0);
    expect(
      find.text('where did you first hear about CleverCV?'),
      findsOneWidget,
    );
    await tester.tap(find.text('TikTok'));
    await tester.pump();
    await tester.tap(find.widgetWithText(ElevatedButton, 'next'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(completed, 1);
  });

  testWidgets('discovery can be skipped without selecting a source', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 640);
    addTearDown(tester.view.reset);
    final seeded = CleverWelcomeNotifier();
    seedFinalStep(seeded);
    seeded
      ..setConsented(true)
      ..next();

    var completed = 0;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [cleverWelcomeProvider.overrideWith((ref) => seeded)],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: const TextScaler.linear(1.3)),
            child: child!,
          ),
          home: CleverWelcomeQuestionnairePage(onCompleted: () => completed++),
        ),
      ),
    );

    expect(find.text('8/9'), findsOneWidget);
    final next = tester.widget<ElevatedButton>(
      find.widgetWithText(ElevatedButton, 'next'),
    );
    expect(next.onPressed, isNull);
    await tester.tap(find.text('skip'));
    await tester.pump();
    expect(completed, 1);
    expect(seeded.state.discoverySource, isNull);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'agreement step renders unified centered consent line with inline selengkapnya link',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(402, 874);
      addTearDown(tester.view.reset);

      final seeded = CleverWelcomeNotifier();
      seedFinalStep(seeded);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [cleverWelcomeProvider.overrideWith((ref) => seeded)],
          child: const MaterialApp(
            locale: Locale('id'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: CleverWelcomeQuestionnairePage(),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 400));

      expect(
        find.textContaining(
          'saya sudah memahami dan membaca selengkapnya',
          findRichText: true,
        ),
        findsOneWidget,
      );
      expect(
        find.widgetWithText(TextButton, 'baca selengkapnya'),
        findsNothing,
      );

      final consentRowRect = tester.getRect(
        find.ancestor(
          of: find.byType(Checkbox),
          matching: find.byType(Row),
        ).first,
      );
      final leftMargin = consentRowRect.left;
      final rightMargin = 402.0 - consentRowRect.right;
      expect((leftMargin - rightMargin).abs(), lessThanOrEqualTo(2.0));
    },
  );
}
