import 'package:clever/core/providers/feedback_provider.dart';
import 'package:clever/core/router/clever_route_transitions.dart';
import 'package:clever/core/services/feedback_service.dart';
import 'package:clever/core/theme/clever/clever_colors.dart';
import 'package:clever/core/theme/clever/clever_dimensions.dart';
import 'package:clever/core/theme/clever/clever_motion.dart';
import 'package:clever/l10n/generated/app_localizations.dart';
import 'package:clever/presentation/auth/providers/auth_state_provider.dart';
import 'package:clever/presentation/common/widgets/clever/clever_button.dart';
import 'package:clever/presentation/common/widgets/clever/clever_text_field.dart';
import 'package:clever/presentation/common/widgets/location_picker.dart';
import 'package:clever/presentation/cv/widgets/form/summary_section.dart';
import 'package:clever/presentation/cv/widgets/job/job_input_hero_card.dart';
import 'package:clever/presentation/profile_settings/pages/profile_settings_page.dart';
import 'package:clever/presentation/templates/providers/template_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  setUp(() {
    CleverFeedback.resetForTesting();
    SharedPreferences.setMockInitialValues({});
  });

  tearDown(() {
    CleverFeedback.resetForTesting();
  });

  Widget wrap(
    Widget child, {
    Locale locale = const Locale('en'),
    bool disableAnimations = false,
  }) {
    return MediaQuery(
      data: MediaQueryData(disableAnimations: disableAnimations),
      child: MaterialApp(
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: child),
      ),
    );
  }

  group('CleverMotion & route transitions', () {
    testWidgets('CleverMotion.reduceMotion reflects MediaQuery disableAnimations', (
      tester,
    ) async {
      late bool normalReduce;
      late bool disabledReduce;

      await tester.pumpWidget(
        wrap(
          Builder(
            builder: (context) {
              normalReduce = CleverMotion.reduceMotion(context);
              return const SizedBox.shrink();
            },
          ),
          disableAnimations: false,
        ),
      );
      expect(normalReduce, isFalse);

      await tester.pumpWidget(
        wrap(
          Builder(
            builder: (context) {
              disabledReduce = CleverMotion.reduceMotion(context);
              return const SizedBox.shrink();
            },
          ),
          disableAnimations: true,
        ),
      );
      expect(disabledReduce, isTrue);
    });

    for (final kind in CleverTransitionKind.values) {
      for (final reduceMotion in [false, true]) {
        testWidgets(
          'buildCleverPage($kind, reduceMotion=$reduceMotion) transitions cleanly',
          (tester) async {
            final router = GoRouter(
              initialLocation: '/a',
              routes: [
                GoRoute(
                  path: '/a',
                  pageBuilder: (context, state) => buildCleverPage(
                    state: state,
                    kind: kind,
                    child: Scaffold(
                      body: Center(
                        child: CleverButton(
                          label: 'GO_B',
                          onTap: () => context.push('/b'),
                        ),
                      ),
                    ),
                  ),
                ),
                GoRoute(
                  path: '/b',
                  pageBuilder: (context, state) => buildCleverPage(
                    state: state,
                    kind: kind,
                    child: const Scaffold(
                      body: Center(child: Text('PAGE_B')),
                    ),
                  ),
                ),
              ],
            );

            await tester.pumpWidget(
              MediaQuery(
                data: MediaQueryData(disableAnimations: reduceMotion),
                child: MaterialApp.router(routerConfig: router),
              ),
            );
            await tester.pumpAndSettle();

            await tester.tap(find.text('GO_B'));
            await tester.pump();
            await tester.pump(const Duration(milliseconds: 120));
            await tester.pumpAndSettle();

            expect(find.text('PAGE_B'), findsOneWidget);
            expect(tester.takeException(), isNull);
          },
        );
      }
    }
  });

  group('CleverFeedback 3-tier engine & settings toggle', () {
    test('notification & celebrate play audio cues, obey soundEnabled and 80ms cooldown', () {
      final played = <String>[];
      var now = DateTime(2026, 12, 8, 5, 0, 0);
      CleverFeedback.clock = () => now;
      CleverFeedback.debugPlaySoundOverride = played.add;

      // Tactile-only methods never trigger audio.
      CleverFeedback.selection();
      CleverFeedback.tap();
      CleverFeedback.success();
      CleverFeedback.error();
      expect(played, isEmpty);

      // Notification plays ping.
      CleverFeedback.notification();
      expect(played, ['notification_ping']);

      // Triggering within 80ms cooldown is debounced.
      now = now.add(const Duration(milliseconds: 40));
      CleverFeedback.celebrate();
      expect(played, ['notification_ping']);

      // After 80ms cooldown, celebrate plays chime.
      now = now.add(const Duration(milliseconds: 50));
      CleverFeedback.celebrate();
      expect(played, ['notification_ping', 'success_chime']);

      // When muted, audio cues are suppressed.
      CleverFeedback.hydrateSoundEnabled(false);
      now = now.add(const Duration(milliseconds: 200));
      CleverFeedback.notification();
      CleverFeedback.celebrate();
      expect(played, ['notification_ping', 'success_chime']);
    });

    testWidgets('ProfileSettingsPage toggles soundEffectsProvider and persists preference', (
      tester,
    ) async {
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
              return MaterialApp(
                locale: const Locale('en'),
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                supportedLocales: AppLocalizations.supportedLocales,
                home: ProfileSettingsPage(onClose: () {}),
              );
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      final ctx = tester.element(find.byType(ProfileSettingsPage));
      final l10n = AppLocalizations.of(ctx)!;
      final rowFinder = find.text(l10n.profileRowSoundEffects);
      expect(rowFinder, findsOneWidget);
      expect(capturedRef.read(soundEffectsProvider), isTrue);
      expect(CleverFeedback.soundEnabled, isTrue);

      await tester.ensureVisible(rowFinder);
      await tester.pumpAndSettle();
      await tester.tap(rowFinder);
      await tester.pumpAndSettle();

      expect(capturedRef.read(soundEffectsProvider), isFalse);
      expect(CleverFeedback.soundEnabled, isFalse);

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool(CleverFeedback.prefsKey), isFalse);
    });
  });

  group('Seamless CleverTextField focus & form polish', () {
    testWidgets(
      'CleverTextField animates to Midnight Indigo focus (not orange) and unfocuses on tap outside',
      (tester) async {
        final focusNode = FocusNode();
        addTearDown(focusNode.dispose);

        await tester.pumpWidget(
          wrap(
            Column(
              children: [
                const SizedBox(height: 60),
                CleverTextField(
                  hintText: 'Email',
                  focusNode: focusNode,
                  surface: CleverFieldSurface.outline,
                ),
                const SizedBox(height: 120),
                const Text('OUTSIDE_AREA'),
              ],
            ),
          ),
        );

        InputDecoration readDecoration() {
          final textField = tester.widget<TextField>(find.byType(TextField));
          return textField.decoration!;
        }

        // Idle state has 1px subtle border.
        final idleBorder = readDecoration().enabledBorder as OutlineInputBorder;
        expect(idleBorder.borderSide.width, CleverStrokes.hairline);

        // Focus field and verify focus-in animation lerps smoothly mid-flight.
        await tester.tap(find.byType(TextField));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 70));
        expect(focusNode.hasFocus, isTrue);

        final midDecoration = readDecoration();
        final midEnabled = midDecoration.enabledBorder as OutlineInputBorder;
        final midFocused = midDecoration.focusedBorder as OutlineInputBorder;
        expect(midFocused, equals(midEnabled));
        expect(midFocused.borderSide.width, greaterThan(CleverStrokes.hairline));
        expect(midFocused.borderSide.width, lessThan(1.75));

        await tester.pumpAndSettle();
        final focusedBorder = readDecoration().focusedBorder as OutlineInputBorder;
        expect(focusedBorder.borderSide.color, CleverColors.surfaceInverse);
        expect(focusedBorder.borderSide.color, isNot(CleverColors.bgAction));
        expect(focusedBorder.borderSide.width, closeTo(1.75, 0.01));

        // Tapping outside dismisses focus.
        await tester.tap(find.text('OUTSIDE_AREA'));
        await tester.pumpAndSettle();
        expect(focusNode.hasFocus, isFalse);
      },
    );

    testWidgets(
      'multiline CleverTextField on raised surface uses CleverRadius.field (20) instead of pill',
      (tester) async {
        await tester.pumpWidget(
          wrap(
            const CleverTextField(
              hintText: 'Message',
              surface: CleverFieldSurface.raised,
              maxLines: 5,
            ),
          ),
        );

        final textField = tester.widget<TextField>(find.byType(TextField));
        final border =
            textField.decoration!.enabledBorder as OutlineInputBorder;
        expect(
          border.borderRadius,
          BorderRadius.circular(CleverRadius.field),
        );
      },
    );

    testWidgets(
      'SummarySection & LocationPicker use CleverTextField and LocationPicker selects options',
      (tester) async {
        final summaryCtrl = TextEditingController();
        final locCtrl = TextEditingController();
        addTearDown(summaryCtrl.dispose);
        addTearDown(locCtrl.dispose);

        await tester.pumpWidget(
          wrap(
            Column(
              children: [
                SummarySection(controller: summaryCtrl),
                const SizedBox(height: 16),
                LocationPicker(controller: locCtrl),
              ],
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(CleverTextField), findsNWidgets(2));

        // Ensure Autocomplete selection works cleanly with unfocusOnTapOutside=false.
        final locField = find.descendant(
          of: find.byType(LocationPicker),
          matching: find.byType(TextField),
        );
        await tester.enterText(locField, 'Jakarta');
        await tester.pumpAndSettle();

        final firstOption = find.byType(InkWell).first;
        await tester.tap(firstOption);
        await tester.pumpAndSettle();
        expect(locCtrl.text.toLowerCase(), contains('jakarta'));
      },
    );

    testWidgets(
      'JobInputHeroCard disables autofocus and advances company field with TextInputAction.next',
      (tester) async {
        final posCtrl = TextEditingController();
        final compCtrl = TextEditingController();
        addTearDown(posCtrl.dispose);
        addTearDown(compCtrl.dispose);

        await tester.pumpWidget(
          wrap(
            JobInputHeroCard(
              controller: posCtrl,
              companyController: compCtrl,
              hintText: '',
            ),
          ),
        );
        await tester.pumpAndSettle();

        final fields = tester.widgetList<CleverTextField>(
          find.byType(CleverTextField),
        ).toList();
        expect(fields.length, 2);
        expect(fields[0].autofocus, isFalse);
        expect(fields[0].textInputAction, TextInputAction.next);
        expect(fields[1].textInputAction, TextInputAction.next);
      },
    );
  });
}
