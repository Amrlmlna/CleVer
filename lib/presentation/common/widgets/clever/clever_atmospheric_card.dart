import 'package:flutter/material.dart';

import '../../../../core/theme/clever/clever_colors.dart';

/// Borderless `#FFF3E6` focal card with subtle top-right Sky + bottom-right Gold
/// radial glow matching the approved MembershipCard / Studio v3.2 Figma recipe.
class CleverAtmosphericCard extends StatelessWidget {
  const CleverAtmosphericCard({
    super.key,
    required this.child,
    this.borderRadius = 20.0,
    this.padding,
    this.color = CleverColors.surfaceRaised,
    this.border,
    this.skyOpacity = 0.34,
    this.goldOpacity = 0.40,
  });

  final Widget child;
  final double borderRadius;
  final EdgeInsetsGeometry? padding;
  final Color color;
  final BoxBorder? border;
  final double skyOpacity;
  final double goldOpacity;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(borderRadius);
    return ClipRRect(
      borderRadius: radius,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: color,
          borderRadius: radius,
          border: border,
        ),
        child: CustomPaint(
          painter: _AtmosphericGlowPainter(
            skyOpacity: skyOpacity,
            goldOpacity: goldOpacity,
          ),
          child: padding != null ? Padding(padding: padding!, child: child) : child,
        ),
      ),
    );
  }
}

class _AtmosphericGlowPainter extends CustomPainter {
  const _AtmosphericGlowPainter({
    required this.skyOpacity,
    required this.goldOpacity,
  });

  final double skyOpacity;
  final double goldOpacity;

  @override
  void paint(Canvas canvas, Size size) {
    _drawGlow(
      canvas,
      center: Offset(size.width * 0.80, 6),
      rx: size.width * 0.34,
      ry: (size.height * 0.90).clamp(48, 90),
      inner: const Color(0xFF4F8BFF).withValues(alpha: skyOpacity),
      outer: const Color(0xFF6FA3FF).withValues(alpha: 0),
    );
    _drawGlow(
      canvas,
      center: Offset(size.width * 0.96, size.height + 6),
      rx: size.width * 0.30,
      ry: (size.height * 0.80).clamp(44, 78),
      inner: const Color(0xFFFFB600).withValues(alpha: goldOpacity),
      outer: const Color(0xFFF7CF6B).withValues(alpha: 0),
    );
  }

  void _drawGlow(
    Canvas canvas, {
    required Offset center,
    required double rx,
    required double ry,
    required Color inner,
    required Color outer,
  }) {
    if (rx <= 0 || ry <= 0) return;
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.scale(rx, ry);
    final paint = Paint()
      ..shader = RadialGradient(
        colors: [inner, outer],
        stops: const [0.0, 1.0],
      ).createShader(Rect.fromCircle(center: Offset.zero, radius: 1));
    canvas.drawCircle(Offset.zero, 1, paint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _AtmosphericGlowPainter oldDelegate) =>
      oldDelegate.skyOpacity != skyOpacity ||
      oldDelegate.goldOpacity != goldOpacity;
}
