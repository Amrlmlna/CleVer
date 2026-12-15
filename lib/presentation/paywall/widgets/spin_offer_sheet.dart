import 'dart:async';
import 'dart:math' as math;

import 'package:clever/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_micro_interactions/flutter_micro_interactions.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:uuid/uuid.dart';

import '../../../core/services/analytics_service.dart';
import '../../../core/services/feedback_service.dart';
import '../../../core/theme/clever/clever_colors.dart';
import '../../../core/theme/clever/clever_dimensions.dart';
import '../../../core/theme/clever/clever_motion.dart';
import '../../../core/theme/clever/clever_typography.dart';
import '../../../core/utils/custom_snackbar.dart';
import '../models/promo_spin_models.dart';
import '../providers/promo_spin_provider.dart';
import 'paywall_visuals.dart';
import 'promo_countdown_text.dart';
import 'spin_wheel_painter.dart';

/// Two-phase promo spin experience matching Figma `01 · Spin Sheet (Ready)`
/// (`887:1804`) and `02 · Spin Sheet (Won)` (`887:1979`).
///
/// Returns the won [PromoSpinState] when claimed/dismissed after winning, or
/// `null` if the user dismissed before spinning.
class SpinOfferSheet extends ConsumerStatefulWidget {
  final String source;
  final AnalyticsService? analytics;

  const SpinOfferSheet({super.key, required this.source, this.analytics});

  static Future<PromoSpinState?> show(
    BuildContext context, {
    required String source,
    AnalyticsService? analytics,
  }) {
    final tracker = AnalyticsService.scoped(analytics ?? AnalyticsService(), {
      'spin_session_id': const Uuid().v4(),
      'source': source,
      'monetization_version': 2,
    });
    unawaited(tracker.trackSpinOffered(surface: source));
    return showModalBottomSheet<PromoSpinState>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      isDismissible: true,
      enableDrag: true,
      backgroundColor: Colors.transparent,
      barrierColor: PaywallPalette.sheetScrim,
      builder: (_) => SpinOfferSheet(source: source, analytics: tracker),
    );
  }

  @override
  ConsumerState<SpinOfferSheet> createState() => _SpinOfferSheetState();
}

class _SpinOfferSheetState extends ConsumerState<SpinOfferSheet>
    with TickerProviderStateMixin {
  late final AnimationController _wheelController;
  late final AnimationController _pointerKickController;

  double _wheelAngle = 0;
  double _pointerKickAngle = 0;
  int _lastPegIndex = SpinWheelMath.pegIndexForAngle(0);
  double _animStartAngle = 0;
  double _animEndAngle = 0;

  bool _closedExplicitly = false;
  String? _attemptId;
  bool _isSpinning = false;
  PromoSpinState? _wonState;

  static const Curve _decelCurve = Cubic(0.12, 0.85, 0.18, 1.0);

  AnalyticsService get _analytics => widget.analytics ?? AnalyticsService();

  @override
  void initState() {
    super.initState();
    _wheelController = AnimationController(vsync: this);
    _pointerKickController =
        AnimationController(
          vsync: this,
          duration: const Duration(milliseconds: 95),
        )..addListener(() {
          if (!mounted) return;
          final t = _pointerKickController.value;
          setState(() {
            _pointerKickAngle = -0.24 * (1 - Curves.easeOut.transform(t));
          });
        });
  }

  @override
  void dispose() {
    if (!_closedExplicitly && _wonState == null) {
      _analytics.trackEvent(
        'promo_spin_dismissed',
        properties: {
          'source': widget.source,
          'reason': _isSpinning ? 'during_spin' : 'route_closed',
          if (_attemptId != null) 'spin_attempt_id': _attemptId!,
        },
      );
    }
    _wheelController.dispose();
    _pointerKickController.dispose();
    super.dispose();
  }

  void _onWheelTick(double progress, {required bool isDecelerating}) {
    final angle =
        _animStartAngle +
        (_animEndAngle - _animStartAngle) *
            (isDecelerating ? _decelCurve.transform(progress) : progress);
    final peg = SpinWheelMath.pegIndexForAngle(angle);
    if (peg != _lastPegIndex) {
      _lastPegIndex = peg;
      _pointerKickController.forward(from: 0);
      CleverFeedback.wheelTick(heavy: isDecelerating && progress > 0.72);
    }
    if (mounted) {
      setState(() => _wheelAngle = angle);
    }
  }

  Future<void> _startSpin() async {
    if (_isSpinning || _wonState != null) return;
    final l10n = AppLocalizations.of(context)!;
    final reduceMotion = CleverMotion.reduceMotion(context);

    setState(() => _isSpinning = true);
    final id = _attemptId = const Uuid().v4();
    final attempt = AnalyticsService.scoped(_analytics, {
      'spin_attempt_id': id,
    });
    unawaited(attempt.trackSpinStarted(source: widget.source));
    CleverFeedback.tap();

    final spinFuture = ref.read(promoSpinProvider.notifier).spin();

    if (!reduceMotion) {
      _animStartAngle = _wheelAngle;
      _animEndAngle = _wheelAngle - 0.26;
      _wheelController.duration = const Duration(milliseconds: 220);
      void windUpListener() {
        final t = Curves.easeInOut.transform(_wheelController.value);
        if (mounted) {
          setState(
            () => _wheelAngle =
                _animStartAngle + (_animEndAngle - _animStartAngle) * t,
          );
        }
      }

      _wheelController.addListener(windUpListener);
      await _wheelController.forward(from: 0);
      _wheelController.removeListener(windUpListener);
    }

    PromoSpinState serverState;
    try {
      serverState = await spinFuture;
    } catch (error) {
      attempt.trackEvent('promo_spin_failed', properties: {
        'reason': error is TimeoutException ? 'timeout' : 'request_failed',
      });
      if (!mounted) return;
      setState(() => _isSpinning = false);
      CustomSnackBar.showError(context, l10n.paywallErrorGeneric);
      return;
    }

    if (!mounted) return;
    attempt.trackEvent('promo_spin_resolved', properties: serverState.analyticsFields);
    if (!serverState.isActive || serverState.offeringId == null) {
      attempt.trackEvent('promo_spin_failed', properties: {
        'reason': serverState.eligibility.name,
      });
      _closedExplicitly = true;
      Navigator.of(context).pop(null);
      return;
    }

    if (!reduceMotion) {
      _animStartAngle = _wheelAngle;
      _animEndAngle = SpinWheelMath.targetAngleForOffering(
        serverState.offeringId!,
      );
      _lastPegIndex = SpinWheelMath.pegIndexForAngle(_animStartAngle);
      _wheelController.duration = const Duration(milliseconds: 4200);

      void decelListener() =>
          _onWheelTick(_wheelController.value, isDecelerating: true);

      _wheelController.addListener(decelListener);
      await _wheelController.forward(from: 0);
      _wheelController.removeListener(decelListener);

      if (!mounted) return;
      await Future.delayed(const Duration(milliseconds: 350));
    }

    if (!mounted) return;
    CleverFeedback.celebrate();
    unawaited(
      AnalyticsService.scoped(
        attempt,
        serverState.analyticsFields,
      ).trackSpinWon(
        offeringId: serverState.offeringId!,
        discountPercent: serverState.displayDiscountPercent,
        source: widget.source,
      ),
    );
    setState(() {
      _isSpinning = false;
      _wonState = serverState;
    });
  }

  void _dismissBeforeSpin() {
    if (_isSpinning) return;
    CleverFeedback.selection();
    _closedExplicitly = true;
    _analytics.trackEvent(
      'promo_spin_dismissed',
      properties: {'source': widget.source, 'reason': 'close_button'},
    );
    Navigator.of(context).pop(null);
  }

  void _closeWithWin() {
    CleverFeedback.tap();
    Navigator.of(context).pop(_wonState);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final reduceMotion = CleverMotion.reduceMotion(context);
    final screenHeight = MediaQuery.sizeOf(context).height;

    return PopScope(
      canPop: !_isSpinning,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: screenHeight * 0.95),
        child: AnimatedSwitcher(
          duration: reduceMotion
              ? const Duration(milliseconds: 200)
              : const Duration(milliseconds: 360),
          switchInCurve: CleverMotion.easeOut,
          switchOutCurve: CleverMotion.exitCurve,
          child: _wonState == null
              ? _buildReadySheet(context, l10n)
              : _buildWonSheet(context, l10n, _wonState!),
        ),
      ),
    );
  }

  Widget _buildReadySheet(BuildContext context, AppLocalizations l10n) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    return ClipRRect(
      key: const ValueKey('spin_ready'),
      borderRadius: const BorderRadius.vertical(
        top: Radius.circular(CleverRadius.sheet),
      ),
      child: Container(
        width: double.infinity,
        color: CleverColors.bgCanvas,
        child: Stack(
          children: [
            const Positioned.fill(child: PaywallSheetPrismaticBackdrop()),
            SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                CleverSpacing.space24,
                CleverSpacing.space16,
                CleverSpacing.space24,
                28 + bottomInset,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(bottom: 2),
                    child: PaywallSheetHandle(),
                  ),
                  const SizedBox(height: CleverSpacing.space16),
                  Text(
                    l10n.spinReadyHeadline,
                    textAlign: TextAlign.left,
                    style: CleverTypography.h3.copyWith(
                      color: CleverColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: CleverSpacing.space16),
                  Text(
                    l10n.spinReadySubtitle,
                    textAlign: TextAlign.left,
                    style: CleverTypography.bodySm.copyWith(
                      fontSize: 14,
                      height: 20 / 14,
                      color: CleverColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: CleverSpacing.space16),
                  SizedBox(
                    height: 244,
                    child: Center(
                      child: SpinWheelWidget(
                        size: 212,
                        wheelAngle: _wheelAngle,
                        pointerKickAngle: _pointerKickAngle,
                        onHubTap: _isSpinning ? null : _startSpin,
                      ),
                    ),
                  ),
                  const SizedBox(height: 44),
                  PaywallPrimaryCta(
                    key: const Key('spin_now_cta'),
                    label: l10n.spinReadyCta,
                    isLoading: _isSpinning,
                    onTap: _isSpinning ? null : _startSpin,
                  ),
                  const SizedBox(height: CleverSpacing.space16),
                  Center(
                    child: TapFeedback.scale(
                      child: GestureDetector(
                        key: const Key('spin_dismiss_button'),
                        behavior: HitTestBehavior.opaque,
                        onTap: _isSpinning ? null : _dismissBeforeSpin,
                        child: Padding(
                          padding: const EdgeInsets.only(top: 2),
                          child: Text(
                            l10n.paywallNoThanks,
                            style: CleverTypography.label.copyWith(
                              color: CleverColors.textSecondary,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWonSheet(
    BuildContext context,
    AppLocalizations l10n,
    PromoSpinState won,
  ) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final screenHeight = MediaQuery.sizeOf(context).height;
    final reduceMotion = CleverMotion.reduceMotion(context);
    final pct = won.displayDiscountPercent;
    final burstHeight = (screenHeight - 490.0).clamp(200.0, 340.0);

    return ClipRRect(
      key: const ValueKey('spin_won'),
      borderRadius: const BorderRadius.vertical(
        top: Radius.circular(CleverRadius.sheet),
      ),
      child: Container(
        width: double.infinity,
        color: CleverColors.bgCanvas,
        child: Stack(
          children: [
            const Positioned.fill(child: _WonSheetGlowBackdrop()),
            SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                CleverSpacing.space24,
                CleverSpacing.space16,
                CleverSpacing.space24,
                28 + bottomInset,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(bottom: 2),
                    child: PaywallSheetHandle(),
                  ),
                  const SizedBox(height: CleverSpacing.space16),
                  Text(
                    l10n.spinWonTitle,
                    textAlign: TextAlign.left,
                    style: CleverTypography.h3.copyWith(
                      color: CleverColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: CleverSpacing.space16),
                  Text(
                    l10n.spinWonHeadline,
                    textAlign: TextAlign.left,
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      letterSpacing: -0.05 * 16,
                      color: CleverColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: CleverSpacing.space16),
                  TweenAnimationBuilder<double>(
                    tween: Tween<double>(
                      begin: reduceMotion ? 1.0 : 0.0,
                      end: 1.0,
                    ),
                    duration: const Duration(milliseconds: 750),
                    curve: const Cubic(0.16, 1.0, 0.3, 1.0),
                    builder: (context, progress, heroChild) {
                      final heroT = (progress / 0.55).clamp(0.0, 1.0);
                      return SizedBox(
                        height: burstHeight,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Positioned.fill(
                              child: CustomPaint(
                                painter: _MidnightRadialBurstPainter(
                                  progress: progress,
                                ),
                              ),
                            ),
                            Opacity(
                              opacity: heroT,
                              child: Transform.scale(
                                scale: 0.86 + 0.14 * heroT,
                                child: heroChild,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                    child: Semantics(
                      label: '- $pct %',
                      excludeSemantics: true,
                      child: Container(
                        key: const Key('spin_won_percent'),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '-',
                              style: GoogleFonts.inter(
                                fontSize: 84,
                                height: 98 / 84,
                                fontWeight: FontWeight.w700,
                                letterSpacing: -0.02 * 84,
                                color: CleverColors.textPrimary,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: Text(
                                '$pct',
                                style: GoogleFonts.inter(
                                  fontSize: 73,
                                  height: 85 / 73,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.02 * 73,
                                  color: CleverColors.textPrimary,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Padding(
                              padding: const EdgeInsets.only(top: 2),
                              child: Transform.rotate(
                                angle: 22 * math.pi / 180,
                                child: Text(
                                  '%',
                                  style: GoogleFonts.inter(
                                    fontSize: 34,
                                    height: 40 / 34,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: -0.02 * 34,
                                    color: CleverColors.textPrimary,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: CleverSpacing.space16),
                  Column(
                    children: [
                      Opacity(
                        opacity: 0.60,
                        child: Text(
                          l10n.spinWonExpiresIn,
                          textAlign: TextAlign.center,
                          style: GoogleFonts.inter(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            letterSpacing: -0.05 * 16,
                            color: CleverColors.textPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(height: 2),
                      if (won.expiresAt != null)
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: PromoCountdownText(
                            expiresAt: won.expiresAt!,
                            clockOffset: won.clockOffset,
                            spaced: true,
                            separatorColor: CleverColors.textPrimary.withValues(
                              alpha: 0.60,
                            ),
                            style: GoogleFonts.inter(
                              fontSize: 48,
                              fontWeight: FontWeight.w600,
                              letterSpacing: -0.05 * 48,
                              color: CleverColors.textPrimary,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: CleverSpacing.space16),
                  PaywallPrimaryCta(
                    key: const Key('spin_claim_cta'),
                    label: l10n.spinWonClaimCta,
                    onTap: _closeWithWin,
                  ),
                  const SizedBox(height: CleverSpacing.space16),
                  Center(
                    child: TapFeedback.scale(
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: _closeWithWin,
                        child: Padding(
                          padding: const EdgeInsets.only(top: 2),
                          child: Text(
                            l10n.spinWonSeeLater,
                            style: CleverTypography.label.copyWith(
                              color: CleverColors.textSecondary,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: CleverSpacing.space16),
                  Center(
                    child: TapFeedback.scale(
                      child: GestureDetector(
                        key: const Key('spin_won_close_button'),
                        behavior: HitTestBehavior.opaque,
                        onTap: _closeWithWin,
                        child: Container(
                          width: 36,
                          height: 36,
                          decoration: const BoxDecoration(
                            color: CleverColors.surfaceSelected,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.close_rounded,
                            size: 16,
                            color: CleverColors.textPrimary,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (!reduceMotion)
              const Positioned.fill(child: PaywallConfettiOverlay(show: true)),
          ],
        ),
      ),
    );
  }
}

/// Top sky dome + bottom canvas melt matching Figma `887:1984`/`887:1985`
/// (`LimeRight/LimeLeft` are hidden on `CongratsSheet`).
class _WonSheetGlowBackdrop extends StatelessWidget {
  const _WonSheetGlowBackdrop();

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: CustomPaint(
        painter: const _WonSheetGlowPainter(),
        child: const SizedBox.expand(),
      ),
    );
  }
}

class _WonSheetGlowPainter extends CustomPainter {
  const _WonSheetGlowPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    canvas.save();
    canvas.translate(w * 0.5, -5);
    canvas.scale(w * 0.55, 90);
    canvas.drawCircle(
      Offset.zero,
      1,
      Paint()
        ..shader = RadialGradient(
          colors: [
            PaywallPalette.skyCore.withValues(alpha: 0.28),
            PaywallPalette.skyFade.withValues(alpha: 0),
          ],
        ).createShader(Rect.fromCircle(center: Offset.zero, radius: 1)),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _WonSheetGlowPainter oldDelegate) => false;
}

/// Figma `890:2280` + `890:2288..2296`: 12 midnight radial rays fading cleanly
/// into Vanilla + 4 rotated Midnight 4-point star sparkles.
class _MidnightRadialBurstPainter extends CustomPainter {
  final double progress;

  const _MidnightRadialBurstPainter({this.progress = 1.0});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final rayT = (progress / 0.78).clamp(0.0, 1.0);
    final rayRadius =
        math.max(size.width, size.height) * 0.72 * (0.35 + 0.65 * rayT);
    final settleRotation = -16.0 * (1.0 - rayT) * (math.pi / 180);
    const rayCount = 12;
    const halfBeamRad = math.pi / 24;

    if (rayT > 0.01) {
      final rayPaint = Paint()
        ..shader = RadialGradient(
          colors: [
            CleverColors.textPrimary.withValues(alpha: 0.16 * rayT),
            CleverColors.textPrimary.withValues(alpha: 0.0),
          ],
        ).createShader(Rect.fromCircle(center: center, radius: rayRadius));

      for (var i = 0; i < rayCount; i++) {
        final angle =
            (2 * math.pi / rayCount) * i - math.pi / 2 + settleRotation;
        final p1 = Offset(
          center.dx + rayRadius * math.cos(angle - halfBeamRad),
          center.dy + rayRadius * math.sin(angle - halfBeamRad),
        );
        final p2 = Offset(
          center.dx + rayRadius * math.cos(angle + halfBeamRad),
          center.dy + rayRadius * math.sin(angle + halfBeamRad),
        );
        final path = Path()
          ..moveTo(center.dx, center.dy)
          ..lineTo(p1.dx, p1.dy)
          ..lineTo(p2.dx, p2.dy)
          ..close();
        canvas.drawPath(path, rayPaint);
      }
    }

    // 4 exact Figma 4-point sparkles in Midnight (#282B4A) framing hero text.
    final sparkles = [
      (Offset(center.dx - 75, center.dy - 88), 36.0, 21.0, 0.20, 0.90),
      (Offset(center.dx - 102, center.dy - 14), 21.0, -4.0, 0.32, 1.00),
      (Offset(center.dx + 106, center.dy + 42), 21.0, 10.0, 0.28, 0.95),
      (Offset(center.dx + 68, center.dy + 86), 36.0, -13.0, 0.24, 0.92),
    ];
    for (final (pos, starSize, deg, start, end) in sparkles) {
      final starT = ((progress - start) / (end - start)).clamp(0.0, 1.0);
      if (starT <= 0.01) continue;
      final sparklePaint = Paint()
        ..color = CleverColors.textPrimary.withValues(alpha: starT);
      _drawFigmaSparkle(
        canvas,
        pos,
        starSize * starT,
        deg * math.pi / 180,
        sparklePaint,
      );
    }
  }

  void _drawFigmaSparkle(
    Canvas canvas,
    Offset center,
    double size,
    double angleRad,
    Paint paint,
  ) {
    final w = size * (31.6 / 35.9);
    final h = size;
    final path = Path()
      ..moveTo(w * 0.5, h)
      ..cubicTo(w * 0.5, h * 0.588, w * 0.411, h * 0.499, 0, h * 0.49)
      ..cubicTo(w * 0.411, h * 0.499, w * 0.5, h * 0.409, w * 0.5, 0)
      ..cubicTo(w * 0.5, h * 0.412, w * 0.589, h * 0.499, w, h * 0.49)
      ..cubicTo(w * 0.592, h * 0.499, w * 0.5, h * 0.591, w * 0.5, h)
      ..close();

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(angleRad);
    canvas.translate(-w / 2, -h / 2);
    canvas.drawPath(path, paint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _MidnightRadialBurstPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
