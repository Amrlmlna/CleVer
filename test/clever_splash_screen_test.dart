import 'dart:ui' as ui;

import 'package:clever/presentation/common/widgets/clever/clever_splash_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lottie/lottie.dart';

void main() {
  testWidgets(
    'SplashLogoSnap Lottie parses cleanly with 850ms duration, 512x512 bounds, and zero warnings',
    (WidgetTester tester) async {
      final composition = await AssetLottie(
        CleverSplashScreen.assetPath,
      ).load();
      expect(composition.duration, const Duration(milliseconds: 850));
      expect(composition.bounds.width, 512);
      expect(composition.bounds.height, 512);
      expect(composition.warnings, isEmpty);
    },
  );

  testWidgets(
    'SplashLogoSnap Lottie paints visible dark navy pixels at progress 0.0 and 0.5',
    (WidgetTester tester) async {
      final composition = await AssetLottie(
        CleverSplashScreen.assetPath,
      ).load();
      final controller = AnimationController(
        vsync: const TestVSync(),
        duration: composition.duration,
      );
      addTearDown(controller.dispose);

      final boundaryKey = GlobalKey();
      await tester.pumpWidget(
        MaterialApp(
          home: Center(
            child: RepaintBoundary(
              key: boundaryKey,
              child: ColoredBox(
                color: const Color(0xFFEEEBDA),
                child: SizedBox.square(
                  dimension: CleverSplashScreen.logoSize,
                  child: Lottie(
                    composition: composition,
                    controller: controller,
                    width: CleverSplashScreen.logoSize,
                    height: CleverSplashScreen.logoSize,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      for (final progress in [0.0, 0.5]) {
        controller.value = progress;
        await tester.pump();

        final darkPixelCount = await tester.runAsync(() async {
          final boundary =
              boundaryKey.currentContext!.findRenderObject()!
                  as RenderRepaintBoundary;
          final image = await boundary.toImage(pixelRatio: 1.0);
          final data = await image.toByteData(
            format: ui.ImageByteFormat.rawRgba,
          );
          final bytes = data!.buffer.asUint8List();
          var darkCount = 0;
          for (var i = 0; i < bytes.length; i += 4) {
            final r = bytes[i];
            final g = bytes[i + 1];
            final b = bytes[i + 2];
            final a = bytes[i + 3];
            if (r < 100 && g < 100 && b < 120 && a > 200) {
              darkCount++;
            }
          }
          image.dispose();
          return darkCount;
        });

        expect(
          darkPixelCount,
          greaterThan(500),
          reason: 'Expected visible logo strokes at progress $progress',
        );
      }
    },
  );

  testWidgets(
    'CleverSplashScreen plays full animation, notifies once, and calls onDismissed after fadeOut',
    (WidgetTester tester) async {
      var completed = 0;
      var dismissed = 0;

      Widget buildHost({required bool fadeOut}) => MaterialApp(
        home: CleverSplashScreen(
          fadeOut: fadeOut,
          onAnimationComplete: () => completed++,
          onDismissed: () => dismissed++,
        ),
      );

      await tester.pumpWidget(buildHost(fadeOut: false));

      // Allow AssetLottie load to complete; callback must not have fired yet.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 30));
      expect(find.byType(LottieBuilder), findsOneWidget);
      expect(completed, 0);

      // Fire startDelay (50ms) and advance mid-way through the 850ms animation.
      await tester.pump(const Duration(milliseconds: 60));
      await tester.pump(const Duration(milliseconds: 500));
      expect(completed, 0);

      // Finish the 850ms animation; onAnimationComplete fires once.
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump();
      expect(completed, 1);
      expect(dismissed, 0);

      // Trigger fadeOut and advance past fadeOutDuration (200ms).
      await tester.pumpWidget(buildHost(fadeOut: true));
      await tester.pump(const Duration(milliseconds: 220));
      expect(dismissed, 1);
    },
  );
}
