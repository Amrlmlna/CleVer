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
    'CleverSplashOverlay notifies ready, completes snap animation, and unmounts',
    (WidgetTester tester) async {
      var readyCalls = 0;

      await tester.pumpWidget(
        MaterialApp(
          home: CleverSplashOverlay(
            enableHaptics: false,
            onSplashReady: () => readyCalls++,
            child: const Scaffold(body: Center(child: Text('home'))),
          ),
        ),
      );

      // Allow AssetLottie to load and schedule its post-frame ready callback.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 20));
      expect(readyCalls, 1);
      expect(find.byType(LottieBuilder), findsOneWidget);

      // Advance past the 850ms Lottie duration + 240ms fade-out.
      await tester.pump(const Duration(milliseconds: 900));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump();

      expect(find.byType(LottieBuilder), findsNothing);
      expect(find.text('home'), findsOneWidget);
      expect(readyCalls, 1);
    },
  );

  testWidgets(
    'CleverSplashOverlay skips animation cleanly when animations are disabled',
    (WidgetTester tester) async {
      var readyCalls = 0;

      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: MaterialApp(
            home: CleverSplashOverlay(
              enableHaptics: false,
              onSplashReady: () => readyCalls++,
              child: const Scaffold(body: Center(child: Text('home'))),
            ),
          ),
        ),
      );

      await tester.pump();
      await tester.pump(const Duration(milliseconds: 20));
      expect(readyCalls, 1);

      // Advance past the 250ms reduced-motion hold + 240ms fade-out.
      await tester.pump(const Duration(milliseconds: 260));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump();

      expect(find.byType(LottieBuilder), findsNothing);
      expect(find.text('home'), findsOneWidget);
      expect(readyCalls, 1);
    },
  );
}
