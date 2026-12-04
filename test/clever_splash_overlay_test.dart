import 'package:clever/presentation/common/widgets/clever/clever_splash_overlay.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lottie/lottie.dart';

void main() {
  testWidgets(
    'SplashLogoSnap Lottie parses cleanly with 850ms duration and 512x512 bounds',
    (WidgetTester tester) async {
      final composition = await AssetLottie(
        CleverSplashOverlay.assetPath,
      ).load();
      expect(composition.duration, const Duration(milliseconds: 850));
      expect(composition.bounds.width, 512);
      expect(composition.bounds.height, 512);
    },
  );

  testWidgets(
    'CleverSplashOverlay with preloaded composition notifies ready immediately, plays after startDelay, and unmounts cleanly',
    (WidgetTester tester) async {
      final composition = await AssetLottie(
        CleverSplashOverlay.assetPath,
      ).load();
      var readyCalls = 0;
      var completeCalls = 0;

      await tester.pumpWidget(
        MaterialApp(
          home: CleverSplashOverlay(
            preloadedComposition: composition,
            enableHaptics: false,
            onSplashReady: () => readyCalls++,
            onSplashComplete: () => completeCalls++,
            child: const Scaffold(body: Center(child: Text('home'))),
          ),
        ),
      );

      // Must release FlutterNativeSplash.preserve() synchronously during initState.
      expect(readyCalls, 1);
      expect(find.byType(Lottie), findsOneWidget);
      expect(completeCalls, 0);

      // Post-frame schedules startDelay (100ms), then forward (850ms) runs.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 110));
      await tester.pump(const Duration(milliseconds: 900));
      expect(completeCalls, 1);

      // Advance past fadeOutDuration (240ms) to unmount overlay.
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump();

      expect(find.byType(Lottie), findsNothing);
      expect(find.text('home'), findsOneWidget);
      expect(readyCalls, 1);
      expect(completeCalls, 1);
    },
  );

  testWidgets(
    'CleverSplashOverlay falls back to AssetLottie when not preloaded and unmounts cleanly',
    (WidgetTester tester) async {
      var readyCalls = 0;
      var completeCalls = 0;

      await tester.pumpWidget(
        MaterialApp(
          home: CleverSplashOverlay(
            enableHaptics: false,
            onSplashReady: () => readyCalls++,
            onSplashComplete: () => completeCalls++,
            child: const Scaffold(body: Center(child: Text('home'))),
          ),
        ),
      );

      // Allow AssetLottie load to complete and release native splash.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 20));
      expect(readyCalls, 1);
      expect(find.byType(LottieBuilder), findsOneWidget);

      // Advance past startDelay (100ms) + 850ms Lottie duration + 240ms fade-out.
      await tester.pump(const Duration(milliseconds: 110));
      await tester.pump(const Duration(milliseconds: 900));
      expect(completeCalls, 1);

      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump();

      expect(find.byType(LottieBuilder), findsNothing);
      expect(find.text('home'), findsOneWidget);
      expect(readyCalls, 1);
      expect(completeCalls, 1);
    },
  );

  testWidgets(
    'CleverSplashOverlay skips animation cleanly when animations are disabled',
    (WidgetTester tester) async {
      final composition = await AssetLottie(
        CleverSplashOverlay.assetPath,
      ).load();
      var readyCalls = 0;
      var completeCalls = 0;

      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: MaterialApp(
            home: CleverSplashOverlay(
              preloadedComposition: composition,
              enableHaptics: false,
              onSplashReady: () => readyCalls++,
              onSplashComplete: () => completeCalls++,
              child: const Scaffold(body: Center(child: Text('home'))),
            ),
          ),
        ),
      );

      expect(readyCalls, 1);

      // Post-frame schedules 250ms reduced-motion hold before fade-out.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 260));
      expect(completeCalls, 1);

      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump();

      expect(find.byType(Lottie), findsNothing);
      expect(find.text('home'), findsOneWidget);
      expect(readyCalls, 1);
      expect(completeCalls, 1);
    },
  );
}
