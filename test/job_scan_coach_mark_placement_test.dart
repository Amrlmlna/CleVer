import 'package:clever/core/router/clever_route_transitions.dart';
import 'package:clever/l10n/generated/app_localizations.dart';
import 'package:clever/presentation/cv/pages/job_input_page.dart';
import 'package:clever/presentation/dashboard/widgets/dashboard_tutorial_factory.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

GoRouter _buildRouter() {
  return GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => Scaffold(
          body: Center(
            child: ElevatedButton(
              onPressed: () => context.push('/create/job-input'),
              child: const Text('open job input'),
            ),
          ),
        ),
      ),
      GoRoute(
        path: '/create/job-input',
        pageBuilder: (context, state) => buildCleverPage(
          child: const JobInputPage(),
          state: state,
          kind: CleverTransitionKind.push,
        ),
      ),
    ],
  );
}

Widget _buildApp(GoRouter router) {
  return ProviderScope(
    child: MaterialApp.router(
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: router,
    ),
  );
}

Future<void> _pumpFor(WidgetTester tester, Duration total) async {
  const step = Duration(milliseconds: 50);
  var elapsed = Duration.zero;
  while (elapsed < total) {
    await tester.pump(step);
    elapsed += step;
  }
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets(
    'JobInputPage waits for push transition so scan coach mark aligns with scan button',
    (tester) async {
      final router = _buildRouter();
      addTearDown(router.dispose);

      await tester.pumpWidget(_buildApp(router));
      await tester.pump();

      await tester.tap(find.text('open job input'));
      await tester.pump();

      // Mid-260ms horizontal slide-in: coach mark must not appear yet.
      await _pumpFor(tester, const Duration(milliseconds: 100));
      expect(find.byType(CoachMarkPopoverCard), findsNothing);
      expect(
        find.byWidgetPredicate(
          (w) => w.runtimeType.toString() == 'TutorialCoachMarkWidget',
        ),
        findsNothing,
      );

      // Past 260ms slide + 600ms focus animation + 300ms bubble fade.
      await _pumpFor(tester, const Duration(milliseconds: 1200));

      expect(find.byType(CoachMarkPopoverCard), findsOneWidget);

      final scanButtonFinder = find.ancestor(
        of: find.byIcon(Icons.document_scanner_rounded),
        matching: find.byType(IconButton),
      );
      expect(scanButtonFinder, findsOneWidget);
      final scanRect = tester.getRect(scanButtonFinder);

      final targetHitboxFinder = find.descendant(
        of: find.byWidgetPredicate(
          (w) => w.runtimeType.toString() == 'AnimatedFocusLight',
        ),
        matching: find.byWidgetPredicate(
          (w) => w is Container && w.color == Colors.transparent,
        ),
      );
      expect(targetHitboxFinder, findsOneWidget);
      final hitboxRect = tester.getRect(targetHitboxFinder);

      expect(hitboxRect.center.dx, closeTo(scanRect.center.dx, 1.0));
      expect(hitboxRect.center.dy, closeTo(scanRect.center.dy, 1.0));

      final bubbleFinder = find.byType(CoachMarkPopoverCard);
      final bubbleRect = tester.getRect(bubbleFinder);
      expect(bubbleRect.top, greaterThan(scanRect.bottom));

      final bubbleWidget = tester.widget<CoachMarkPopoverCard>(bubbleFinder);
      final expectedCaretX =
          (scanRect.center.dx - 16.0).clamp(28.0, bubbleRect.width - 28.0);
      expect(bubbleWidget.caretCenterX, closeTo(expectedCaretX, 1.0));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Popping JobInputPage mid-transition cancels pending coach mark without errors',
    (tester) async {
      final router = _buildRouter();
      addTearDown(router.dispose);

      await tester.pumpWidget(_buildApp(router));
      await tester.pump();

      await tester.tap(find.text('open job input'));
      await tester.pump();
      await _pumpFor(tester, const Duration(milliseconds: 80));

      router.pop();
      await _pumpFor(tester, const Duration(milliseconds: 1000));

      expect(
        find.byWidgetPredicate(
          (w) => w.runtimeType.toString() == 'TutorialCoachMarkWidget',
        ),
        findsNothing,
      );
      expect(tester.takeException(), isNull);
    },
  );
}
