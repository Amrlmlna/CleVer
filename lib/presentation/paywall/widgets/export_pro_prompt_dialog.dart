import 'dart:async';
import 'dart:ui' as ui;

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
import '../../home/providers/paywall_provider.dart';
import '../../templates/providers/template_provider.dart';
import '../models/paywall_models.dart';
import '../models/promo_spin_models.dart';
import '../providers/promo_spin_provider.dart';
import 'paywall_visuals.dart';
import 'promo_countdown_text.dart';
import 'spin_wheel_painter.dart';

/// Layered Pro pass conversion modal (`Export / Pro Prompt`, Figma `876:1692`).
///
/// Surfaces remaining free export quota, exhausted quota, or device-limit
/// blocks in Clever's Pro language before routing into [PaywallPage].
class ExportProPromptDialog extends StatelessWidget {
  final ExportPromptState state;

  /// Optional future slot inside the open area of the upper Pro pass card
  /// (e.g. countdowns, discount chips, or timely promo details).
  final Widget? passSlot;

  /// Optional promo spin state injected by [show] or tests without requiring a
  /// [ProviderScope] around standalone dialog widget tests.
  final PromoSpinState? promoSpin;

  const ExportProPromptDialog({
    super.key,
    required this.state,
    this.passSlot,
    this.promoSpin,
  });

  static String analyticsStateName(ExportPromptState state) =>
      switch (state.kind) {
        ExportPromptKind.remaining => 'remaining',
        ExportPromptKind.exhausted => 'exhausted',
        ExportPromptKind.deviceLimit => 'device_limit',
      };

  static Map<String, Object> attribution(String? attemptId) => {
    'prompt_id': const Uuid().v4(),
    'monetization_version': 2,
    if (attemptId != null) 'attempt_id': attemptId,
  };

  static Future<ExportPromptAction> show(
    BuildContext context, {
    required ExportPromptState state,
    required String surface,
    Map<String, Object>? attribution,
    Widget? passSlot,
    AnalyticsService? analytics,
  }) async {
    final stateName = analyticsStateName(state);
    final fields =
        attribution ?? ExportProPromptDialog.attribution(state.attemptId);
    fields['prompt_state'] = stateName;
    fields['prompt_surface'] = surface;
    final tracker = AnalyticsService.scoped(
      analytics ?? AnalyticsService(),
      fields,
    );
    var shown = false;
    Widget render(PromoSpinState? spin) {
      final cta = spin?.canSpin == true
          ? 'open_spin'
          : spin?.isActive == true
          ? 'claim_promo'
          : 'see_plans';
      fields['cta_type'] = cta;
      fields['spin_state'] = spin?.eligibility.name ?? 'unknown';
      if (!shown) {
        shown = true;
        unawaited(
          tracker.trackExportProPromptShown(
            state: stateName,
            surface: surface,
            remainingCount: state.remainingCount,
          ),
        );
        if (state.kind == ExportPromptKind.deviceLimit) {
          tracker.trackEvent(
            'device_limit_reached',
            properties: {'surface': surface},
          );
        }
      }
      return ExportProPromptDialog(
        state: state,
        passSlot: passSlot,
        promoSpin: spin,
      );
    }

    final hasProviderScope =
        context.findAncestorWidgetOfExactType<UncontrolledProviderScope>() !=
        null;

    final result = await showGeneralDialog<ExportPromptAction>(
      context: context,
      useRootNavigator: true,
      barrierDismissible: true,
      barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
      barrierColor: CleverColors.scrim,
      transitionDuration: CleverMotion.sheet,
      pageBuilder: (_, _, _) => (passSlot == null && hasProviderScope)
          ? Consumer(
              builder: (_, ref, _) =>
                  render(ref.watch(promoSpinProvider).valueOrNull),
            )
          : render(null),
      transitionBuilder: (dialogContext, animation, _, child) {
        final isReverse = animation.status == AnimationStatus.reverse;
        final curve = isReverse ? CleverMotion.exitCurve : CleverMotion.easeOut;
        final curved = CurvedAnimation(parent: animation, curve: curve);
        if (CleverMotion.reduceMotion(dialogContext)) {
          return FadeTransition(opacity: curved, child: child);
        }
        return FadeTransition(
          opacity: curved,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.94, end: 1.0).animate(curved),
            child: child,
          ),
        );
      },
    );

    final action = result ?? ExportPromptAction.dismissed;
    if (action == ExportPromptAction.seeProPlans ||
        action == ExportPromptAction.openSpin) {
      unawaited(
        tracker.trackExportProPromptCtaTapped(
          state: stateName,
          surface: surface,
          remainingCount: state.remainingCount,
        ),
      );
    } else {
      unawaited(
        tracker.trackExportProPromptDismissed(
          state: stateName,
          surface: surface,
          remainingCount: state.remainingCount,
        ),
      );
    }
    return action;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    final (badgeLabel, title, body) = switch (state.kind) {
      ExportPromptKind.remaining => (
        l10n.exportPromptBadgeQuota,
        l10n.exportPromptRemainingTitle(state.remainingCount ?? 1),
        l10n.exportPromptRemainingBody,
      ),
      ExportPromptKind.exhausted => (
        l10n.exportPromptBadgeQuota,
        l10n.exportPromptExhaustedTitle,
        l10n.exportPromptExhaustedBody,
      ),
      ExportPromptKind.deviceLimit => (
        l10n.exportPromptBadgeDevice,
        l10n.exportPromptDeviceTitle,
        l10n.exportPromptDeviceBody,
      ),
    };

    final effectivePromo = promoSpin;
    final bool isPromoActive =
        passSlot == null && (effectivePromo?.isActive ?? false);
    final bool isSpinReady =
        passSlot == null &&
        !isPromoActive &&
        (effectivePromo?.canSpin ?? false);

    final Widget? resolvedPassSlot =
        passSlot ??
        (isPromoActive
            ? _ActivePromoPassSlot(spin: effectivePromo!, l10n: l10n)
            : isSpinReady
            ? _SpinReadyPassSlot(l10n: l10n)
            : null);

    final String ctaLabel = isPromoActive
        ? l10n.exportPromptCtaClaimPromo
        : isSpinReady
        ? l10n.exportPromptCtaSpin
        : l10n.exportPromptCta;

    final ExportPromptAction ctaAction = isSpinReady
        ? ExportPromptAction.openSpin
        : ExportPromptAction.seeProPlans;

    return SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: CleverSpacing.space24,
            vertical: CleverSpacing.space16,
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 338),
            child: Material(
              type: MaterialType.transparency,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Positioned(
                        top: 129,
                        left: 0,
                        right: 0,
                        height: 124,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: CleverColors.surfaceSelected,
                            borderRadius: BorderRadius.circular(
                              CleverRadius.card,
                            ),
                            border: Border.all(
                              color: CleverColors.borderSubtle,
                              width: CleverStrokes.hairline,
                            ),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: CleverSpacing.space16,
                        ),
                        child: Container(
                          height: 216,
                          decoration: BoxDecoration(
                            color: CleverColors.bgCanvas,
                            borderRadius: BorderRadius.circular(
                              CleverRadius.card,
                            ),
                            border: Border.all(
                              color: CleverColors.surfaceOnDark,
                              width: CleverStrokes.hairline,
                            ),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(
                              CleverRadius.card - 1,
                            ),
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                const CustomPaint(
                                  painter: _ProPassGlowPainter(),
                                ),
                                Padding(
                                  padding: EdgeInsets.fromLTRB(
                                    CleverSpacing.space24,
                                    20,
                                    CleverSpacing.space24,
                                    isSpinReady ? 0 : 36,
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.center,
                                        children: [
                                          const ProWordmark(
                                            fontSize: 28,
                                            lineHeight: 32,
                                          ),
                                          const SizedBox(
                                            width: CleverSpacing.space8,
                                          ),
                                          Flexible(
                                            child: Opacity(
                                              opacity: 0.60,
                                              child: Padding(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal:
                                                          CleverSpacing.space12,
                                                    ),
                                                child: Text(
                                                  badgeLabel,
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: GoogleFonts.inter(
                                                    fontSize: 16,
                                                    height: 19 / 16,
                                                    fontWeight: FontWeight.w600,
                                                    letterSpacing: -0.05 * 16,
                                                    color: CleverColors
                                                        .textPrimary,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      if (resolvedPassSlot != null) ...[
                                        SizedBox(
                                          height: isSpinReady
                                              ? 7
                                              : CleverSpacing.space16,
                                        ),
                                        Expanded(child: resolvedPassSlot),
                                      ],
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(top: 184),
                        child: CustomPaint(
                          painter: const _EnvelopeCardPainter(),
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(
                              CleverSpacing.space24,
                              28,
                              CleverSpacing.space24,
                              CleverSpacing.space24,
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Text(
                                  title,
                                  textAlign: TextAlign.center,
                                  style: CleverTypography.h3.copyWith(
                                    color: CleverColors.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: CleverSpacing.space8),
                                Text(
                                  body,
                                  textAlign: TextAlign.center,
                                  style: CleverTypography.bodySm.copyWith(
                                    color: CleverColors.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: 20),
                                PaywallPrimaryCta(
                                  key: const Key('export_pro_prompt_cta'),
                                  label: ctaLabel,
                                  elevated: false,
                                  onTap: () {
                                    CleverFeedback.tap();
                                    Navigator.of(context).pop(ctaAction);
                                  },
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: CleverSpacing.space16),
                  Center(
                    child: Semantics(
                      button: true,
                      label: l10n.close,
                      excludeSemantics: true,
                      child: TapFeedback.scale(
                        child: GestureDetector(
                          key: const Key('export_pro_prompt_close'),
                          behavior: HitTestBehavior.opaque,
                          onTap: () {
                            CleverFeedback.selection();
                            Navigator.of(
                              context,
                            ).pop(ExportPromptAction.dismissed);
                          },
                          child: Container(
                            width: CleverSizes.touchMin,
                            height: CleverSizes.touchMin,
                            decoration: const BoxDecoration(
                              color: CleverColors.surfaceSelected,
                              shape: BoxShape.circle,
                            ),
                            child: const Center(
                              child: CustomPaint(
                                size: Size(10, 10),
                                painter: _CloseIconPainter(
                                  CleverColors.textPrimary,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Consumes any queued post-export prompt on Home or DraftFolderPage and routes
/// CTA taps through [presentPaywall] with [PaywallSource.postExport].
Future<bool> consumePendingExportPrompt(
  BuildContext context,
  WidgetRef ref, {
  required String surface,
  PaywallPresenter? presentPaywall,
  AnalyticsService? analytics,
}) async {
  final prompt = ref.read(pendingExportPromptProvider);
  if (prompt == null || !context.mounted) return false;

  final PaywallPresenter presenter =
      presentPaywall ?? ref.read<PaywallPresenter>(paywallPresenterProvider);
  ref.read(pendingExportPromptProvider.notifier).state = null;

  final attribution = ExportProPromptDialog.attribution(prompt.attemptId);
  final action = await ExportProPromptDialog.show(
    context,
    attribution: attribution,
    state: prompt,
    surface: surface,
    analytics: analytics,
  );

  if ((action == ExportPromptAction.seeProPlans ||
          action == ExportPromptAction.openSpin) &&
      context.mounted) {
    final purchased = await presenter(
      context,
      source: PaywallSource.postExport,
      attribution: attribution,
      openSpinImmediately: action == ExportPromptAction.openSpin,
    );
    if (purchased && context.mounted) {
      ref.read(deviceLimitReachedProvider.notifier).clear();
      ref.invalidate(templatesProvider);
    }
  }

  return true;
}

class _ActivePromoPassSlot extends StatelessWidget {
  final PromoSpinState spin;
  final AppLocalizations l10n;

  const _ActivePromoPassSlot({required this.spin, required this.l10n});

  @override
  Widget build(BuildContext context) {
    final pct = spin.displayDiscountPercent;
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text.rich(
          TextSpan(
            style: GoogleFonts.inter(
              fontSize: 18.85,
              height: 24 / 18.85,
              fontWeight: FontWeight.w600,
              color: CleverColors.textPrimary,
            ),
            children: [
              TextSpan(text: l10n.exportPromptPromoPrefix),
              TextSpan(
                text: '$pct%',
                style: const TextStyle(color: CleverColors.bgAction),
              ),
            ],
          ),
          textAlign: TextAlign.center,
          maxLines: 1,
        ),
        if (spin.expiresAt != null) ...[
          const SizedBox(height: 2),
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: PromoCountdownText(
                expiresAt: spin.expiresAt!,
                clockOffset: spin.clockOffset,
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
          ),
        ],
      ],
    );
  }
}

class _SpinReadyPassSlot extends StatelessWidget {
  final AppLocalizations l10n;

  const _SpinReadyPassSlot({required this.l10n});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text.rich(
          TextSpan(
            style: GoogleFonts.inter(
              fontSize: 18.85,
              height: 24 / 18.85,
              fontWeight: FontWeight.w600,
              color: CleverColors.textPrimary,
            ),
            children: [
              TextSpan(text: l10n.exportPromptSpinPrefix),
              const TextSpan(
                text: '62%',
                style: TextStyle(color: CleverColors.bgAction),
              ),
            ],
          ),
          textAlign: TextAlign.center,
          maxLines: 1,
        ),
        const SizedBox(height: 7),
        Expanded(
          child: OverflowBox(
            maxHeight: 240,
            alignment: Alignment.topCenter,
            child: ImageFiltered(
              imageFilter: ui.ImageFilter.blur(
                sigmaX: 1.2,
                sigmaY: 1.2,
                tileMode: ui.TileMode.decal,
              ),
              child: const SpinWheelWidget(
                size: 212,
                showPointer: true,
                showCenterHub: true,
                hubText: 'Pro',
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ProPassGlowPainter extends CustomPainter {
  const _ProPassGlowPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    _drawEllipse(
      canvas,
      center: Offset(w * (245 / 306), h * (-13.5 / 216)),
      rx: w * (175 / 306),
      ry: h * (126.5 / 216),
      colors: [
        PaywallPalette.skyCore.withValues(alpha: 0.78),
        PaywallPalette.skyFade.withValues(alpha: 0),
      ],
    );

    _drawEllipse(
      canvas,
      center: Offset(w * (2.5 / 306), h * (187 / 216)),
      rx: w * (176.5 / 306),
      ry: h * (101 / 216),
      colors: [
        PaywallPalette.warmGold.withValues(alpha: 0.68),
        PaywallPalette.warmGold.withValues(alpha: 0),
      ],
    );
  }

  void _drawEllipse(
    Canvas canvas, {
    required Offset center,
    required double rx,
    required double ry,
    required List<Color> colors,
  }) {
    if (rx <= 0 || ry <= 0) return;
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.scale(rx, ry);
    final paint = Paint()
      ..shader = RadialGradient(
        colors: colors,
        stops: const [0.0, 1.0],
      ).createShader(Rect.fromCircle(center: Offset.zero, radius: 1));
    canvas.drawCircle(Offset.zero, 1, paint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _ProPassGlowPainter oldDelegate) => false;
}

class _EnvelopeCardPainter extends CustomPainter {
  const _EnvelopeCardPainter();

  @override
  void paint(Canvas canvas, Size size) {
    const r = CleverRadius.card;
    const crestLift = 11.0;
    final w = size.width;
    final h = size.height;
    final crestW = (w - 2 * r).clamp(0.0, double.infinity);

    final path = Path()
      ..moveTo(0, r)
      ..arcToPoint(const Offset(r, 0), radius: const Radius.circular(r))
      ..cubicTo(
        r + crestW * (32 / 290),
        0,
        r + crestW * (92 / 290),
        -crestLift,
        w / 2,
        -crestLift,
      )
      ..cubicTo(
        r + crestW * (198 / 290),
        -crestLift,
        r + crestW * (258 / 290),
        0,
        w - r,
        0,
      )
      ..arcToPoint(Offset(w, r), radius: const Radius.circular(r))
      ..lineTo(w, h - r)
      ..arcToPoint(Offset(w - r, h), radius: const Radius.circular(r))
      ..lineTo(r, h)
      ..arcToPoint(Offset(0, h - r), radius: const Radius.circular(r))
      ..close();

    canvas.save();
    canvas.translate(0, -5);
    final shadowPaint = Paint()
      ..color = const Color(0x40000000)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7.5);
    canvas.drawPath(path, shadowPaint);
    canvas.restore();

    canvas.drawPath(path, Paint()..color = CleverColors.surfaceRaised);
  }

  @override
  bool shouldRepaint(covariant _EnvelopeCardPainter oldDelegate) => false;
}

class _CloseIconPainter extends CustomPainter {
  final Color color;

  const _CloseIconPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    canvas.drawLine(Offset.zero, Offset(size.width, size.height), paint);
    canvas.drawLine(Offset(size.width, 0), Offset(0, size.height), paint);
  }

  @override
  bool shouldRepaint(covariant _CloseIconPainter oldDelegate) =>
      oldDelegate.color != color;
}
