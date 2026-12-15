import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/theme/clever/clever_colors.dart';
import 'paywall_visuals.dart';

/// Shared geometry and physics helpers for Clever's 6-slice promo spin wheel
/// (`01 · Spin Sheet (Ready)` `887:1962`).
abstract final class SpinWheelMath {
  static const int sliceCount = 6;
  static const double sliceAngle = 2 * math.pi / sliceCount;

  static int pegIndexForAngle(double radians) =>
      ((radians + sliceAngle / 2) / sliceAngle).floor();

  static int sliceIndexForAngle(double radians) {
    final normalized =
        ((-radians % (2 * math.pi)) + 2 * math.pi) % (2 * math.pi);
    return ((normalized + sliceAngle / 2) / sliceAngle).floor() % sliceCount;
  }

  /// Resolves a clockwise target angle (in radians, with 6 full revolutions)
  /// that lands squarely inside a slice belonging to [offeringId] (`promo_max`
  /// -> `62%` slice 0/4; `promo_30` -> `30%+` slice 1/3) with +/-18deg jitter.
  static double targetAngleForOffering(
    String offeringId, {
    math.Random? random,
  }) {
    final rng = random ?? math.Random();
    final candidateSlices = offeringId == 'promo_max'
        ? const [0, 4]
        : const [1, 3];
    final targetSlice = candidateSlices[rng.nextInt(candidateSlices.length)];
    final baseTarget =
        ((-targetSlice * sliceAngle) % (2 * math.pi) + 2 * math.pi) %
        (2 * math.pi);
    final jitterRadians = ((rng.nextDouble() * 2 - 1) * 18.0) * (math.pi / 180);
    return 6 * 2 * math.pi + baseTarget + jitterRadians;
  }
}

class _WheelSliceSpec {
  final Color fill;
  final String label;
  final Color textColor;
  final bool isJackpot;

  const _WheelSliceSpec(
    this.fill,
    this.label,
    this.textColor, {
    this.isJackpot = false,
  });
}

const List<_WheelSliceSpec> _wheelSlices = [
  _WheelSliceSpec(Color(0xFFEC5E27), '62%', Color(0xFFF8F3F0), isJackpot: true),
  _WheelSliceSpec(Color(0xFFF5EBD0), '30%+', Color(0xFF064734)),
  _WheelSliceSpec(Color(0xFF282B4A), '50%+', Color(0xFFF8F3F0)),
  _WheelSliceSpec(Color(0xFFF5EBD0), '30%+', Color(0xFF282B4A)),
  _WheelSliceSpec(Color(0xFFEC5E27), '62%', Color(0xFFF8F3F0), isJackpot: true),
  _WheelSliceSpec(Color(0xFF282B4A), '50%+', Color(0xFFEEEBDA)),
];

/// Parameterized spin wheel widget matching Figma `887:1962`, `890:2388`, and
/// `889:2198` — reused across interactive `01`, pre-spin banner `00a/00b`, and
/// export prompt `07`.
class SpinWheelWidget extends StatelessWidget {
  final double size;
  final double wheelAngle;
  final double pointerKickAngle;
  final bool showPointer;
  final bool showCenterHub;
  final String? hubText;
  final VoidCallback? onHubTap;

  const SpinWheelWidget({
    super.key,
    this.size = 212,
    this.wheelAngle = 0,
    this.pointerKickAngle = 0,
    this.showPointer = true,
    this.showCenterHub = true,
    this.hubText,
    this.onHubTap,
  });

  @override
  Widget build(BuildContext context) {
    final scale = size / 212.0;
    final bezelSize = 224.0 * scale;
    final pointerHeight = 20.0 * scale;
    final pointerWidth = 24.0 * scale;
    final topPad = showPointer ? 14.0 * scale : 0.0;
    final hubSize = 46.0 * scale;

    return SizedBox(
      width: bezelSize,
      height: bezelSize + topPad,
      child: Stack(
        alignment: Alignment.topCenter,
        clipBehavior: Clip.none,
        children: [
          Positioned(
            top: topPad,
            width: bezelSize,
            height: bezelSize,
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: CleverColors.surfaceRaised,
                border: Border.all(
                  color: CleverColors.borderSubtle,
                  width: math.max(1.5, 2.0 * scale),
                ),
              ),
              padding: EdgeInsets.all((bezelSize - size) / 2),
              child: Transform.rotate(
                angle: wheelAngle,
                child: CustomPaint(
                  size: Size.square(size),
                  painter: const _SpinWheelSlicesPainter(),
                ),
              ),
            ),
          ),
          if (showCenterHub)
            Positioned(
              top: topPad + (bezelSize - hubSize) / 2,
              width: hubSize,
              height: hubSize,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onHubTap,
                child: Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: PaywallPalette.ctaEspresso,
                    border: Border.all(
                      color: CleverColors.surfaceRaised,
                      width: math.max(2.0, 3.0 * scale),
                    ),
                  ),
                  alignment: Alignment.center,
                  padding: hubText == null
                      ? EdgeInsets.all(hubSize * 0.04)
                      : EdgeInsets.zero,
                  child: hubText != null
                      ? Text(
                          hubText!,
                          style: GoogleFonts.inter(
                            fontSize: 13.0 * scale,
                            height: 16 / 13,
                            fontWeight: FontWeight.w600,
                            color: CleverColors.surfaceOnDark,
                          ),
                        )
                      : Image.asset(
                          'assets/icon/logo_mark_mono.png',
                          color: CleverColors.surfaceOnDark,
                          fit: BoxFit.contain,
                          errorBuilder: (_, _, _) => Icon(
                            Icons.touch_app_rounded,
                            size: hubSize * 0.5,
                            color: CleverColors.surfaceOnDark,
                          ),
                        ),
                ),
              ),
            ),
          if (showPointer)
            Positioned(
              top: 0,
              width: pointerWidth,
              height: pointerHeight,
              child: Transform.rotate(
                angle: pointerKickAngle,
                alignment: Alignment.topCenter,
                child: CustomPaint(
                  size: Size(pointerWidth, pointerHeight),
                  painter: const _WheelPointerPainter(),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _SpinWheelSlicesPainter extends CustomPainter {
  const _SpinWheelSlicesPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    final scale = size.width / 212.0;
    final rect = Rect.fromCircle(center: center, radius: radius);

    final fillPaint = Paint()..style = PaintingStyle.fill;

    for (var i = 0; i < SpinWheelMath.sliceCount; i++) {
      final slice = _wheelSlices[i];
      final startAngle = -math.pi / 2 + (i - 0.5) * SpinWheelMath.sliceAngle;

      fillPaint.color = slice.fill;
      canvas.drawArc(
        rect,
        startAngle,
        SpinWheelMath.sliceAngle,
        true,
        fillPaint,
      );

      // Draw crisp label upright along each slice's radial bisector matching Figma placement.
      final midAngle = -math.pi / 2 + i * SpinWheelMath.sliceAngle;
      final labelRadius = radius * 0.62;
      final labelPos = Offset(
        center.dx + labelRadius * math.cos(midAngle),
        center.dy + labelRadius * math.sin(midAngle),
      );
      final tp = TextPainter(
        text: TextSpan(
          text: slice.label,
          style: GoogleFonts.inter(
            fontSize: (slice.isJackpot ? 18.0 : 14.0) * scale,
            height: slice.isJackpot ? 22 / 18 : 18 / 14,
            fontWeight: FontWeight.w700,
            color: slice.textColor,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(labelPos.dx - tp.width / 2, labelPos.dy - tp.height / 2));
    }
  }

  @override
  bool shouldRepaint(covariant _SpinWheelSlicesPainter oldDelegate) => false;
}

class _WheelPointerPainter extends CustomPainter {
  const _WheelPointerPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final path = Path()
      ..moveTo(w * 0.08, h * 0.08)
      ..quadraticBezierTo(w * 0.5, 0, w * 0.92, h * 0.08)
      ..lineTo(w * 0.54, h * 0.90)
      ..quadraticBezierTo(w * 0.5, h * 0.98, w * 0.46, h * 0.90)
      ..close();

    canvas.drawPath(
      path,
      Paint()
        ..color = PaywallPalette.ctaEspresso
        ..style = PaintingStyle.fill,
    );
    canvas.drawPath(
      path,
      Paint()
        ..color = CleverColors.surfaceRaised
        ..strokeWidth = 2.0
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke,
    );
  }

  @override
  bool shouldRepaint(covariant _WheelPointerPainter oldDelegate) => false;
}
