import 'package:clever/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_micro_interactions/flutter_micro_interactions.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/clever/clever_colors.dart';
import '../../../core/theme/clever/clever_dimensions.dart';
import '../../../core/theme/clever/clever_typography.dart';
import '../../../core/utils/subscription_formatter.dart';
import '../../common/widgets/tinted_asset_icon.dart';
import '../../paywall/models/promo_spin_models.dart';
import '../../paywall/widgets/paywall_visuals.dart';
import '../../paywall/widgets/promo_countdown_text.dart';
import '../../wallet/utils/product_name_resolver.dart';
import '../../wallet/utils/transaction_presenter.dart';

/// Subscription card inside Profile Settings (`Subscription & History (v2.0)`,
/// Figma `822:1511` Pro & `822:1539` Free). Renders directly on the Vanilla
/// canvas with a `1px` `#C9C5B2` outline, `r24` corners, and subtle prismatic
/// edge glow accents.
class SubscriptionMembershipCard extends StatelessWidget {
  final bool isLoading;
  final bool hasError;
  final VoidCallback? onRetry;
  final bool isSubscribed;
  final DateTime? subscriptionExpiry;
  final String? subscriptionType;
  final int usedFreeExports;
  final int maxFreeExports;
  final PromoSpinState? promoSpin;
  final VoidCallback onUpgrade;
  final VoidCallback? onSpin;
  final VoidCallback onManagePlan;
  final VoidCallback onOpenHistory;

  const SubscriptionMembershipCard({
    super.key,
    required this.isLoading,
    this.hasError = false,
    this.onRetry,
    required this.isSubscribed,
    required this.subscriptionExpiry,
    required this.subscriptionType,
    required this.usedFreeExports,
    required this.maxFreeExports,
    this.promoSpin,
    required this.onUpgrade,
    this.onSpin,
    required this.onManagePlan,
    required this.onOpenHistory,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(CleverRadius.card),
        border: Border.all(color: CleverColors.borderSubtle, width: 1),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(CleverRadius.card - 1),
        child: isLoading
            ? const _LoadingCardBody()
            : hasError
            ? _ErrorCardBody(onRetry: onRetry, onOpenHistory: onOpenHistory)
            : (isSubscribed ? _buildProCard(context) : _buildFreeCard(context)),
      ),
    );
  }

  Widget _buildProCard(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final localeTag = Localizations.localeOf(context).toLanguageTag();
    final now = DateTime.now();
    final isLifetime = TransactionPresenter.isLifetimeExpiry(
      subscriptionExpiry,
      now,
    );
    final tierSuffix = isLifetime
        ? l10n.subscriptionTierLifetime
        : ProductNameResolver.resolveTierSuffix(subscriptionType, l10n);

    final expiryHeadline = isLifetime
        ? l10n.subscriptionActiveLifetime
        : (subscriptionExpiry != null
              ? l10n.subscriptionActiveUntilDate(
                  DateFormat('d MMM y', localeTag)
                      .format(subscriptionExpiry!)
                      .toLowerCase(),
                )
              : l10n.txStatusActive);

    final remaining = (!isLifetime && subscriptionExpiry != null)
        ? SubscriptionFormatter.formatRemainingTime(subscriptionExpiry!, l10n)
        : '';
    final perksCopy = remaining.isNotEmpty
        ? l10n.subscriptionProPerksSummary(remaining)
        : l10n.subscriptionProPerksOnly;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRect(
          child: CustomPaint(
            painter: const _MembershipGlowPainter.pro(),
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      const ProWordmark(fontSize: 20, lineHeight: 24),
                      if (tierSuffix != null) ...[
                        const SizedBox(width: 6),
                        Text(
                          '· $tierSuffix',
                          style: GoogleFonts.inter(
                            fontSize: 15,
                            height: 22 / 15,
                            fontWeight: FontWeight.w500,
                            letterSpacing: -0.01 * 15,
                            color: CleverColors.textSecondary,
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    expiryHeadline,
                    style: CleverTypography.label.copyWith(
                      color: CleverColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    perksCopy,
                    style: CleverTypography.caption.copyWith(
                      color: CleverColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        _hairlineDivider(),
        if (!isLifetime)
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 13, 13, 13),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TapFeedback.scale(
                  child: GestureDetector(
                    onTap: onManagePlan,
                    behavior: HitTestBehavior.opaque,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          l10n.subscriptionManagePlan,
                          style: CleverTypography.labelWeight(
                            FontWeight.w600,
                          ).copyWith(color: CleverColors.textLink),
                        ),
                        const SizedBox(width: 2),
                        const Icon(
                          Icons.chevron_right_rounded,
                          size: 16,
                          color: CleverColors.textLink,
                        ),
                      ],
                    ),
                  ),
                ),
                Container(
                  width: 1,
                  height: 16,
                  color: CleverColors.textPrimary.withValues(alpha: 0.14),
                ),
                TapFeedback.scale(
                  child: GestureDetector(
                    onTap: onOpenHistory,
                    behavior: HitTestBehavior.opaque,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.receipt_long_outlined,
                          size: 15,
                          color: CleverColors.textPrimary,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          l10n.transactionHistory,
                          style: CleverTypography.label.copyWith(
                            color: CleverColors.textPrimary,
                          ),
                        ),
                        const SizedBox(width: 6),
                        const TintedAssetIcon(
                          asset: 'assets/images/home/ic_arrow_down_right.png',
                          color: CleverColors.textPrimary,
                          size: 18,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          )
        else
          _HistoryFooterRow(
            label: l10n.transactionHistory,
            onTap: onOpenHistory,
          ),
      ],
    );
  }

  Widget _buildFreeCard(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final safeMax = maxFreeExports > 0 ? maxFreeExports : 1;
    final clampedUsed = usedFreeExports.clamp(0, safeMax);
    final progress = (clampedUsed / safeMax).clamp(0.0, 1.0);
    final isExhausted = clampedUsed >= safeMax;
    final isPromoActive = promoSpin?.isActive ?? false;
    final isSpinReady = !isPromoActive && (promoSpin?.canSpin ?? false);

    final String ctaLabel = isPromoActive
        ? l10n.profilePromoCtaClaim
        : isSpinReady
        ? l10n.profilePromoCtaSpin
        : l10n.subscriptionUpgradeCta;
    final VoidCallback ctaTap = isSpinReady ? (onSpin ?? onUpgrade) : onUpgrade;

    return CustomPaint(
      painter: const _MembershipGlowPainter.free(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Flexible(
                      child: Text(
                        l10n.subscriptionPlanFree,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: CleverTypography.h3.copyWith(
                          fontSize: 18,
                          height: 24 / 18,
                          color: CleverColors.textPrimary,
                        ),
                      ),
                    ),
                    if (isPromoActive && promoSpin?.expiresAt != null) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: CleverColors.surfaceField,
                          borderRadius: BorderRadius.circular(
                            CleverRadius.chip,
                          ),
                        ),
                        child: PromoCountdownText(
                          expiresAt: promoSpin!.expiresAt!,
                          clockOffset: promoSpin!.clockOffset,
                          spaced: false,
                          prefix: l10n.profilePromoCountdownPill,
                          style: CleverTypography.microWeight(
                            FontWeight.w600,
                          ).copyWith(color: CleverColors.textAccent),
                        ),
                      ),
                    ] else if (isSpinReady) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: CleverColors.surfaceField,
                          borderRadius: BorderRadius.circular(
                            CleverRadius.chip,
                          ),
                        ),
                        child: Text(
                          l10n.profilePromoSpinReadyPill,
                          maxLines: 1,
                          style: CleverTypography.microWeight(
                            FontWeight.w600,
                          ).copyWith(color: CleverColors.textAccent),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(CleverRadius.chip),
                  child: Container(
                    height: 5,
                    width: double.infinity,
                    color: CleverColors.surfaceSelected,
                    alignment: Alignment.centerLeft,
                    child: FractionallySizedBox(
                      widthFactor: progress,
                      child: Container(
                        decoration: BoxDecoration(
                          color: isExhausted
                              ? CleverColors.bgAction
                              : CleverColors.surfaceInverse,
                          borderRadius: BorderRadius.circular(
                            CleverRadius.chip,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  l10n.subscriptionFreeQuotaUsed(clampedUsed, safeMax),
                  style: CleverTypography.caption.copyWith(
                    color: CleverColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  l10n.subscriptionFreeUpgradeDesc,
                  style: CleverTypography.caption.copyWith(
                    fontSize: 13,
                    height: 19 / 13,
                    color: CleverColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 12),
                TapFeedback.scale(
                  child: GestureDetector(
                    onTap: ctaTap,
                    behavior: HitTestBehavior.opaque,
                    child: Container(
                      height: 46,
                      width: double.infinity,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: PaywallPalette.ctaEspresso,
                        borderRadius: BorderRadius.circular(CleverRadius.field),
                      ),
                      child: Text(
                        ctaLabel,
                        style: CleverTypography.bodyStrong.copyWith(
                          fontSize: 15,
                          height: 20 / 15,
                          color: CleverColors.textOnDark,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          _hairlineDivider(),
          _HistoryFooterRow(
            label: l10n.transactionHistory,
            onTap: onOpenHistory,
          ),
        ],
      ),
    );
  }

  Widget _hairlineDivider() {
    return Container(
      height: 1,
      color: CleverColors.textPrimary.withValues(alpha: 0.1),
    );
  }
}

class _HistoryFooterRow extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _HistoryFooterRow({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return TapFeedback.scale(
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 13, 13, 13),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.receipt_long_outlined,
                    size: 16,
                    color: CleverColors.textPrimary,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    label,
                    style: CleverTypography.label.copyWith(
                      color: CleverColors.textPrimary,
                    ),
                  ),
                ],
              ),
              const TintedAssetIcon(
                asset: 'assets/images/home/ic_arrow_down_right.png',
                color: CleverColors.textPrimary,
                size: 18,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ErrorCardBody extends StatelessWidget {
  final VoidCallback? onRetry;
  final VoidCallback onOpenHistory;

  const _ErrorCardBody({required this.onRetry, required this.onOpenHistory});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  l10n.errorGeneric,
                  style: CleverTypography.label.copyWith(
                    color: CleverColors.textSecondary,
                  ),
                ),
              ),
              if (onRetry != null) ...[
                const SizedBox(width: 12),
                TapFeedback.scale(
                  child: GestureDetector(
                    onTap: onRetry,
                    behavior: HitTestBehavior.opaque,
                    child: Text(
                      l10n.retry,
                      style: CleverTypography.bodyStrong.copyWith(
                        color: CleverColors.textLink,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        Container(
          height: 1,
          color: CleverColors.textPrimary.withValues(alpha: 0.1),
        ),
        _HistoryFooterRow(
          label: l10n.transactionHistory,
          onTap: onOpenHistory,
        ),
      ],
    );
  }
}

class _LoadingCardBody extends StatelessWidget {
  const _LoadingCardBody();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 112,
            height: 22,
            decoration: BoxDecoration(
              color: CleverColors.surfaceSelected,
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          const SizedBox(height: 12),
          Container(
            width: 220,
            height: 14,
            decoration: BoxDecoration(
              color: CleverColors.surfaceSelected,
              borderRadius: BorderRadius.circular(6),
            ),
          ),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            height: 12,
            decoration: BoxDecoration(
              color: CleverColors.surfaceSelected,
              borderRadius: BorderRadius.circular(6),
            ),
          ),
        ],
      ),
    );
  }
}

class _MembershipGlowPainter extends CustomPainter {
  final Color skyColor;
  final double skyOpacity;
  final Color goldColor;
  final double goldOpacity;

  const _MembershipGlowPainter.pro()
    : skyColor = const Color(0xFF4F8BFF),
      skyOpacity = 0.40,
      goldColor = const Color(0xFFFFB600),
      goldOpacity = 0.50;

  const _MembershipGlowPainter.free()
    : skyColor = const Color(0xFF4F8BFF),
      skyOpacity = 0.20,
      goldColor = const Color(0xFFF7CF6B),
      goldOpacity = 0.34;

  @override
  void paint(Canvas canvas, Size size) {
    _drawEllipse(
      canvas,
      center: Offset(size.width * 0.78, 8),
      rx: 115,
      ry: 75,
      colors: [
        skyColor.withValues(alpha: skyOpacity),
        const Color(0xFF6FA3FF).withValues(alpha: 0),
      ],
    );

    _drawEllipse(
      canvas,
      center: Offset(size.width * 0.96, size.height + 6),
      rx: 105,
      ry: 65,
      colors: [
        goldColor.withValues(alpha: goldOpacity),
        const Color(0xFFF7CF6B).withValues(alpha: 0),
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
  bool shouldRepaint(covariant _MembershipGlowPainter oldDelegate) =>
      oldDelegate.skyOpacity != skyOpacity ||
      oldDelegate.goldOpacity != goldOpacity;
}
