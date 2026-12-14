import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_micro_interactions/flutter_micro_interactions.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/theme/clever/clever_colors.dart';
import '../../../core/theme/clever/clever_dimensions.dart';
import '../../../core/theme/clever/clever_motion.dart';
import '../../../core/theme/clever/clever_typography.dart';
import '../../common/widgets/clever/clever_lottery_text.dart';
import '../models/paywall_models.dart';

/// Design tokens scoped to the v2.0 Paywall visual direction approved in Figma
/// (`Paywall Redesign (v2.0)`, `812:1232`), paired cleanly with [CleverColors].
abstract final class PaywallPalette {
  static const Color mintAccent = Color(0xFF00C8B3);
  static const Color ctaEspresso = Color(0xFF332B2B);
  static const Color proGradientStart = Color(0xFF014BAA);
  static const Color proGradientEnd = Color(0xFF001E44);
  static const Color switchTrackOff = Color(0xFFD5D3C4);
  static const Color sheetScrim = Color(0x73282B4A);
  static const Color ctaShadow = Color(0x38282B4A);

  static const Color _upperLuminosity = Color(0xFFFFF8F0);
  static const Color skyCore = Color(0xFF4F8BFF);
  static const Color skyFade = Color(0xFF6FA3FF);
  static const Color warmGold = Color(0xFFF7CF6B);
  static const Color _limeCore = Color(0xFF44FF00);
  static const Color _coralFade = Color(0xFFEC6F52);
  static const Color _bluePeek = Color(0xFF0066FF);

  static const List<Color> confetti = [
    mintAccent,
    warmGold,
    skyFade,
    Color(0xFFA7DFD0),
    Color(0xFFF5B895),
    Color(0xFFC7BFF0),
    _upperLuminosity,
  ];
}

/// Sculpted prismatic radial-dome canvas backdrop matching Screen 1 & Screen 2.
/// Zero glassmorphism or gaussian blur — pure radial/linear gradients over [CleverColors.bgCanvas].
class PaywallPrismaticBackdrop extends StatelessWidget {
  final double intensity;

  const PaywallPrismaticBackdrop({super.key, this.intensity = 1.0});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(end: intensity.clamp(0.0, 1.0)),
        duration: CleverMotion.transition,
        curve: CleverMotion.transitionCurve,
        builder: (context, value, _) {
          return RepaintBoundary(
            child: CustomPaint(
              painter: _FullScreenPrismaticPainter(intensity: value),
              child: const SizedBox.expand(),
            ),
          );
        },
      ),
    );
  }
}

class _FullScreenPrismaticPainter extends CustomPainter {
  final double intensity;

  const _FullScreenPrismaticPainter({required this.intensity});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // 1. Upper luminosity lift (#FFF8F0 65% → #EEEBDA 0%).
    final liftRect = Rect.fromLTWH(0, 0, w, h * 0.275);
    final liftPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          PaywallPalette._upperLuminosity.withValues(alpha: 0.65),
          CleverColors.bgCanvas.withValues(alpha: 0),
        ],
      ).createShader(liftRect);
    canvas.drawRect(liftRect, liftPaint);

    // 2. Top sky-blue radial dome.
    _drawRadialEllipse(
      canvas,
      center: Offset(w * 0.5, -h * 0.006),
      rx: w * 0.55,
      ry: h * 0.126,
      colors: [
        PaywallPalette.skyCore.withValues(alpha: 0.44),
        PaywallPalette.skyFade.withValues(alpha: 0.22),
        PaywallPalette.skyFade.withValues(alpha: 0),
      ],
      stops: const [0.0, 0.45, 1.0],
    );

    if (intensity > 0.01) {
      // 3. Bottom warm gold domes (left & right).
      _drawRadialEllipse(
        canvas,
        center: Offset(-w * 0.23, h * 0.895),
        rx: w * 0.65,
        ry: h * 0.11,
        colors: [
          PaywallPalette.warmGold.withValues(alpha: 0.75 * intensity),
          PaywallPalette.warmGold.withValues(alpha: 0.42 * intensity),
          PaywallPalette.warmGold.withValues(alpha: 0),
        ],
        stops: const [0.0, 0.5, 1.0],
      );
      _drawRadialEllipse(
        canvas,
        center: Offset(w * 1.23, h * 0.86),
        rx: w * 0.65,
        ry: h * 0.11,
        colors: [
          PaywallPalette.warmGold.withValues(alpha: 0.75 * intensity),
          PaywallPalette.warmGold.withValues(alpha: 0.42 * intensity),
          PaywallPalette.warmGold.withValues(alpha: 0),
        ],
        stops: const [0.0, 0.5, 1.0],
      );

      // 4. Bottom lime-to-coral edge wings.
      _drawRadialEllipse(
        canvas,
        center: Offset(-w * 0.025, h * 0.86),
        rx: w * 0.32,
        ry: h * 0.089,
        colors: [
          PaywallPalette._limeCore.withValues(alpha: 0.46 * intensity),
          PaywallPalette._coralFade.withValues(alpha: 0),
        ],
        stops: const [0.0, 1.0],
      );
      _drawRadialEllipse(
        canvas,
        center: Offset(w * 0.915, h * 0.91),
        rx: w * 0.32,
        ry: h * 0.089,
        colors: [
          PaywallPalette._limeCore.withValues(alpha: 0.46 * intensity),
          PaywallPalette._coralFade.withValues(alpha: 0),
        ],
        stops: const [0.0, 1.0],
      );

      // 5. Subtle blue peek above right wing.
      _drawRadialEllipse(
        canvas,
        center: Offset(w * 0.85, h * 0.83),
        rx: w * 0.28,
        ry: h * 0.064,
        colors: [
          PaywallPalette._bluePeek.withValues(alpha: 0.28 * intensity),
          PaywallPalette._coralFade.withValues(alpha: 0),
        ],
        stops: const [0.0, 1.0],
      );
    }

    // 6. Center canvas melt arc keeping footer text crisp over Vanilla.
    _drawRadialEllipse(
      canvas,
      center: Offset(w * 0.5, h * 0.96),
      rx: w * 0.37,
      ry: h * 0.063,
      colors: [
        CleverColors.bgCanvas.withValues(alpha: 0.92),
        CleverColors.bgCanvas.withValues(alpha: 0.45),
        CleverColors.bgCanvas.withValues(alpha: 0),
      ],
      stops: const [0.0, 0.55, 1.0],
    );
  }

  @override
  bool shouldRepaint(covariant _FullScreenPrismaticPainter oldDelegate) =>
      oldDelegate.intensity != intensity;
}

/// Sculpted radial-dome glow inside `r44` Vanilla modal sheets (Screens 3 & 4).
class PaywallSheetPrismaticBackdrop extends StatelessWidget {
  const PaywallSheetPrismaticBackdrop({super.key});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: CustomPaint(
        painter: const _SheetPrismaticPainter(),
        child: const SizedBox.expand(),
      ),
    );
  }
}

class _SheetPrismaticPainter extends CustomPainter {
  const _SheetPrismaticPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Subtle top sky dome.
    _drawRadialEllipse(
      canvas,
      center: Offset(w * 0.5, -5),
      rx: w * 0.55,
      ry: 90,
      colors: [
        PaywallPalette.skyCore.withValues(alpha: 0.28),
        PaywallPalette.skyFade.withValues(alpha: 0),
      ],
      stops: const [0.0, 1.0],
    );

    // Bottom edge warm gold domes.
    _drawRadialEllipse(
      canvas,
      center: Offset(-w * 0.23, h - 72),
      rx: w * 0.65,
      ry: 95,
      colors: [
        PaywallPalette.warmGold.withValues(alpha: 0.65),
        PaywallPalette.warmGold.withValues(alpha: 0.35),
        PaywallPalette.warmGold.withValues(alpha: 0),
      ],
      stops: const [0.0, 0.5, 1.0],
    );
    _drawRadialEllipse(
      canvas,
      center: Offset(w * 1.23, h - 82),
      rx: w * 0.65,
      ry: 95,
      colors: [
        PaywallPalette.warmGold.withValues(alpha: 0.65),
        PaywallPalette.warmGold.withValues(alpha: 0.35),
        PaywallPalette.warmGold.withValues(alpha: 0),
      ],
      stops: const [0.0, 0.5, 1.0],
    );

    // Bottom edge lime wings.
    _drawRadialEllipse(
      canvas,
      center: Offset(-w * 0.025, h - 80),
      rx: w * 0.32,
      ry: 78,
      colors: [
        PaywallPalette._limeCore.withValues(alpha: 0.38),
        PaywallPalette._coralFade.withValues(alpha: 0),
      ],
      stops: const [0.0, 1.0],
    );
    _drawRadialEllipse(
      canvas,
      center: Offset(w * 0.915, h - 50),
      rx: w * 0.32,
      ry: 78,
      colors: [
        PaywallPalette._limeCore.withValues(alpha: 0.38),
        PaywallPalette._coralFade.withValues(alpha: 0),
      ],
      stops: const [0.0, 1.0],
    );

    // Center melt arc keeping bottom secondary link sharp.
    _drawRadialEllipse(
      canvas,
      center: Offset(w * 0.5, h - 12),
      rx: w * 0.37,
      ry: 55,
      colors: [
        CleverColors.bgCanvas.withValues(alpha: 0.92),
        CleverColors.bgCanvas.withValues(alpha: 0.45),
        CleverColors.bgCanvas.withValues(alpha: 0),
      ],
      stops: const [0.0, 0.55, 1.0],
    );
  }

  @override
  bool shouldRepaint(covariant _SheetPrismaticPainter oldDelegate) => false;
}

void _drawRadialEllipse(
  Canvas canvas, {
  required Offset center,
  required double rx,
  required double ry,
  required List<Color> colors,
  required List<double> stops,
}) {
  if (rx <= 0 || ry <= 0) return;
  canvas.save();
  canvas.translate(center.dx, center.dy);
  canvas.scale(rx, ry);
  final paint = Paint()
    ..shader = RadialGradient(
      colors: colors,
      stops: stops,
    ).createShader(Rect.fromCircle(center: Offset.zero, radius: 1));
  canvas.drawCircle(Offset.zero, 1, paint);
  canvas.restore();
}

/// Gradient-masked `Pro` wordmark matching the Figma Pro pass header.
class ProWordmark extends StatelessWidget {
  final double fontSize;
  final double lineHeight;

  const ProWordmark({
    super.key,
    this.fontSize = 28,
    this.lineHeight = 32,
  });

  @override
  Widget build(BuildContext context) {
    return ShaderMask(
      blendMode: BlendMode.srcIn,
      shaderCallback: (bounds) => const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          PaywallPalette.proGradientStart,
          PaywallPalette.proGradientEnd,
        ],
      ).createShader(bounds),
      child: Text(
        'Pro',
        style: GoogleFonts.inter(
          fontSize: fontSize,
          height: lineHeight / fontSize,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.03 * fontSize,
          color: Colors.white,
        ),
      ),
    );
  }
}

/// Primary `#332B2B` `r20` CTA with optional soft midnight elevation shadow.
class PaywallPrimaryCta extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final bool isLoading;
  final int labelDirection;
  final bool elevated;

  const PaywallPrimaryCta({
    super.key,
    required this.label,
    required this.onTap,
    this.isLoading = false,
    this.labelDirection = 1,
    this.elevated = true,
  });

  @override
  Widget build(BuildContext context) {
    final interactive = onTap != null && !isLoading;
    return TapFeedback.scale(
      child: GestureDetector(
        onTap: interactive ? onTap : null,
        child: Container(
          height: 56,
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: CleverSpacing.space24),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: PaywallPalette.ctaEspresso,
            borderRadius: BorderRadius.circular(CleverRadius.field),
            boxShadow: elevated
                ? const [
                    BoxShadow(
                      color: PaywallPalette.ctaShadow,
                      blurRadius: 18,
                      offset: Offset(0, 8),
                    ),
                  ]
                : null,
          ),
          child: isLoading
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: CleverColors.textOnDark,
                  ),
                )
              : CleverLotterySwitcher(
                  alignment: Alignment.center,
                  direction: labelDirection,
                  travel: 22,
                  enabled: !CleverMotion.reduceMotion(context),
                  child: Text(
                    label,
                    key: ValueKey(label),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: CleverTypography.bodyStrong.copyWith(
                      color: CleverColors.textOnDark,
                    ),
                  ),
                ),
        ),
      ),
    );
  }
}

/// Mint-teal (`#00C8B3`) status or savings pill with forest-green (`#064734`) text.
class PaywallMintPill extends StatelessWidget {
  final String label;
  final bool dense;

  const PaywallMintPill({
    super.key,
    required this.label,
    this.dense = false,
  });

  @override
  Widget build(BuildContext context) {
    final fontSize = dense ? 11.0 : 12.0;
    final lineHeight = dense ? 14.0 : 16.0;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: dense ? 12 : 10,
        vertical: dense ? 4 : 3,
      ),
      decoration: BoxDecoration(
        color: PaywallPalette.mintAccent,
        borderRadius: BorderRadius.circular(CleverRadius.chip),
      ),
      child: Text(
        label,
        style: GoogleFonts.inter(
          fontSize: fontSize,
          height: lineHeight / fontSize,
          fontWeight: FontWeight.w600,
          color: CleverColors.textSuccess,
        ),
      ),
    );
  }
}

/// Warm peach context pill (`surfaceField` + `textAccent`) for secondary sheets.
class PaywallContextPill extends StatelessWidget {
  final String label;

  const PaywallContextPill({super.key, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: CleverColors.surfaceField,
        borderRadius: BorderRadius.circular(CleverRadius.chip),
      ),
      child: Text(
        label,
        style: GoogleFonts.inter(
          fontSize: 11,
          height: 14 / 11,
          fontWeight: FontWeight.w600,
          color: CleverColors.textAccent,
        ),
      ),
    );
  }
}

/// Hierarchical price numeral (`Rp199` large + `.000` smaller + optional `/minggu` suffix).
class PaywallPriceText extends StatelessWidget {
  final String priceString;
  final double majorSize;
  final double minorSize;
  final double lineHeight;
  final String? suffix;

  const PaywallPriceText({
    super.key,
    required this.priceString,
    this.majorSize = 38,
    this.minorSize = 22,
    this.lineHeight = 42,
    this.suffix,
  });

  @override
  Widget build(BuildContext context) {
    final (major, minor) = PaywallPriceFormatter.splitPrice(priceString);
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: major,
            style: GoogleFonts.inter(
              fontSize: majorSize,
              height: lineHeight / majorSize,
              fontWeight: FontWeight.w600,
              letterSpacing: -0.03 * majorSize,
              color: CleverColors.textPrimary,
            ),
          ),
          if (minor.isNotEmpty)
            TextSpan(
              text: minor,
              style: GoogleFonts.inter(
                fontSize: minorSize,
                height: lineHeight / minorSize,
                fontWeight: FontWeight.w600,
                letterSpacing: -0.01 * minorSize,
                color: CleverColors.textPrimary,
              ),
            ),
          if (suffix != null)
            TextSpan(
              text: ' $suffix',
              style: CleverTypography.label.copyWith(
                color: CleverColors.textSecondary,
              ),
            ),
        ],
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }
}

/// Centered drag handle matching Figma sheets (`47×4`, Midnight `r2`).
class PaywallSheetHandle extends StatelessWidget {
  const PaywallSheetHandle({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 47,
        height: 4,
        decoration: BoxDecoration(
          color: CleverColors.surfaceInverse,
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    );
  }
}

/// Minimalist falling confetti micro-feedback using Clever tokens & paywall accents.
/// Replaces the legacy `ConfettiOverlay` while keeping its fluid
/// circle + rotated ribbon physics across a finite 4s animation.
class PaywallConfettiOverlay extends StatefulWidget {
  final bool show;

  const PaywallConfettiOverlay({super.key, required this.show});

  @override
  State<PaywallConfettiOverlay> createState() => _PaywallConfettiOverlayState();
}

class _PaywallConfettiOverlayState extends State<PaywallConfettiOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late List<_ConfettiPiece> _pieces;
  final _random = math.Random(42);

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    );
    _pieces = _generatePieces(44);
    if (widget.show) _controller.forward();
  }

  @override
  void didUpdateWidget(covariant PaywallConfettiOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.show && !oldWidget.show) {
      _pieces = _generatePieces(44);
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  List<_ConfettiPiece> _generatePieces(int count) {
    return List.generate(count, (_) {
      return _ConfettiPiece(
        color:
            PaywallPalette.confetti[_random.nextInt(PaywallPalette.confetti.length)],
        x: _random.nextDouble(),
        startY: -0.10 - _random.nextDouble() * 0.25,
        size: 4 + _random.nextDouble() * 5.5,
        rotation: _random.nextDouble() * math.pi * 2,
        rotationSpeed: (_random.nextDouble() - 0.5) * 6,
        fallSpeed: 0.35 + _random.nextDouble() * 0.45,
        drift: (_random.nextDouble() - 0.5) * 0.14,
        isCircle: _random.nextBool(),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.show) return const SizedBox.shrink();

    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          return CustomPaint(
            size: Size.infinite,
            painter: _ConfettiPainter(
              pieces: _pieces,
              progress: _controller.value,
            ),
          );
        },
      ),
    );
  }
}

class _ConfettiPiece {
  final Color color;
  final double x;
  final double startY;
  final double size;
  final double rotation;
  final double rotationSpeed;
  final double fallSpeed;
  final double drift;
  final bool isCircle;

  const _ConfettiPiece({
    required this.color,
    required this.x,
    required this.startY,
    required this.size,
    required this.rotation,
    required this.rotationSpeed,
    required this.fallSpeed,
    required this.drift,
    required this.isCircle,
  });
}

class _ConfettiPainter extends CustomPainter {
  final List<_ConfettiPiece> pieces;
  final double progress;

  const _ConfettiPainter({required this.pieces, required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    for (final piece in pieces) {
      final t = (progress * piece.fallSpeed).clamp(0.0, 1.0);
      final y = (piece.startY + t * 1.25) * size.height;
      final x =
          piece.x * size.width +
          math.sin(progress * 4 + piece.x * 10) * piece.drift * size.width;
      final rot = piece.rotation + progress * piece.rotationSpeed;

      if (y < -piece.size || y > size.height + piece.size) continue;

      final paint = Paint()
        ..color = piece.color.withValues(alpha: (0.95 - t * 0.65).clamp(0.0, 1.0))
        ..style = PaintingStyle.fill;

      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(rot);

      if (piece.isCircle) {
        canvas.drawCircle(Offset.zero, piece.size * 0.4, paint);
      } else {
        final rect = RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset.zero,
            width: piece.size * 1.4,
            height: piece.size * 0.55,
          ),
          const Radius.circular(1),
        );
        canvas.drawRRect(rect, paint);
      }

      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
