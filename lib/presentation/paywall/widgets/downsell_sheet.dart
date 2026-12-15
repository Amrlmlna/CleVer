import 'package:clever/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_micro_interactions/flutter_micro_interactions.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/theme/clever/clever_colors.dart';
import '../../../core/theme/clever/clever_dimensions.dart';
import '../../../core/theme/clever/clever_motion.dart';
import '../../../core/theme/clever/clever_typography.dart';
import '../models/paywall_models.dart';
import '../providers/paywall_controller.dart';
import 'paywall_visuals.dart';

enum DownsellAction { dismissAll, backToAnnual, purchased, pendingPayment }

/// Screen 3 (`03 · Downsell Sheet (Exit Offer)`, Figma `814:1579`).
class DownsellSheet extends StatelessWidget {
  final PaywallController controller;
  final void Function(String message) onError;

  const DownsellSheet({
    super.key,
    required this.controller,
    required this.onError,
  });

  static Future<DownsellAction> show(
    BuildContext context, {
    required PaywallController controller,
    required void Function(String message) onError,
  }) async {
    controller.markDownsellShown();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (controller.downsellVisible && context.mounted)
        controller.priceViewed(downsell: true);
    });
    final result = await showModalBottomSheet<DownsellAction>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: PaywallPalette.sheetScrim,
      builder: (_) => DownsellSheet(controller: controller, onError: onError),
    );
    return result ?? DownsellAction.dismissAll;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final state = controller.state;
        final catalog = state.catalog;
        final pkg = state.activeDownsellPackage;
        if (pkg == null) return const SizedBox.shrink();

        final hasBoth = catalog.weekly != null && catalog.dayPass != null;
        final isWeekly = state.selectedDownsellTier == PaywallPlanTier.weekly;
        final priceString = PaywallPriceFormatter.normalizeDisplayPrice(
          pkg.storeProduct.priceString,
        );
        final anchorPkg = isWeekly ? catalog.anchorWeekly : catalog.anchorDayPass;
        final discountPercent = PaywallPriceFormatter.discountPercentFor(
          anchorPkg,
          pkg,
        );
        final anchorPriceString = discountPercent != null && anchorPkg != null
            ? PaywallPriceFormatter.normalizeDisplayPrice(
                anchorPkg.storeProduct.priceString,
              )
            : null;
        final perDayString = PaywallPriceFormatter.formatCurrency(
          pkg.storeProduct.price / 7,
          samplePriceString: priceString,
          currencyCode: pkg.storeProduct.currencyCode,
        );

        final caption = isWeekly
            ? (PaywallPriceFormatter.isPrepaid(pkg)
                  ? l10n.paywallWeeklyCaptionPrepaid
                  : l10n.paywallWeeklyCaptionAutoRenew)
            : l10n.paywall24hCaption;

        final ctaLabel = isWeekly
            ? l10n.paywallCtaWeekly(priceString)
            : l10n.paywallCta24h(priceString);

        String? crossHint;
        if (hasBoth) {
          final otherPkg = isWeekly ? catalog.dayPass! : catalog.weekly!;
          final otherAnchor = isWeekly
              ? catalog.anchorDayPass
              : catalog.anchorWeekly;
          final otherDiscount = PaywallPriceFormatter.discountPercentFor(
            otherAnchor,
            otherPkg,
          );
          final otherPrice = PaywallPriceFormatter.normalizeDisplayPrice(
            otherPkg.storeProduct.priceString,
          );
          final baseHint = isWeekly
              ? l10n.paywallHintTry24h(otherPrice)
              : l10n.paywallHintTryWeekly(otherPrice);
          crossHint = otherDiscount != null && otherAnchor != null
              ? '$baseHint (${l10n.paywallNormalPriceSuffix(PaywallPriceFormatter.normalizeDisplayPrice(otherAnchor.storeProduct.priceString))})'
              : baseHint;
        }

        return PopScope(
          canPop: !state.isBusy,
          child: ClipRRect(
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(CleverRadius.sheet),
          ),
          child: Container(
            width: double.infinity,
            color: CleverColors.bgCanvas,
            child: Stack(
              children: [
                const Positioned.fill(
                  child: PaywallSheetPrismaticBackdrop(),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    CleverSpacing.space24,
                    CleverSpacing.space16,
                    CleverSpacing.space24,
                    28 + bottomInset,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Padding(
                        padding: EdgeInsets.only(bottom: 2),
                        child: PaywallSheetHandle(),
                      ),
                      if (discountPercent == null) ...[
                        const SizedBox(height: CleverSpacing.space16),
                        PaywallContextPill(label: l10n.paywallDownsellPill),
                      ],
                      const SizedBox(height: CleverSpacing.space16),
                      Text(
                        l10n.paywallDownsellHeadline,
                        style: CleverTypography.h3.copyWith(
                          color: CleverColors.textPrimary,
                        ),
                      ),
                      if (hasBoth) ...[
                        const SizedBox(height: CleverSpacing.space16),
                        _SegmentedTierSwitch(
                          isWeeklySelected: isWeekly,
                          weeklyLabel: l10n.paywallTabWeekly,
                          dayPassLabel: l10n.paywallTab24h,
                          onSelectWeekly: () => controller.selectDownsellTier(
                            PaywallPlanTier.weekly,
                          ),
                          onSelectDayPass: () => controller.selectDownsellTier(
                            PaywallPlanTier.dayPass,
                          ),
                        ),
                      ],
                      const SizedBox(height: CleverSpacing.space16),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 18,
                        ),
                        decoration: BoxDecoration(
                          color: CleverColors.surfaceSelected,
                          borderRadius: BorderRadius.circular(CleverRadius.card),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (anchorPriceString != null) ...[
                              Text(
                                anchorPriceString,
                                style: GoogleFonts.inter(
                                  fontSize: 13,
                                  height: 16 / 13,
                                  fontWeight: FontWeight.w500,
                                  color: CleverColors.textSecondary,
                                  decoration: TextDecoration.lineThrough,
                                  decorationColor: CleverColors.textSecondary,
                                ),
                              ),
                              const SizedBox(height: 6),
                            ],
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Flexible(
                                  child: PaywallPriceText(
                                    priceString: priceString,
                                    majorSize: 28,
                                    minorSize: 18,
                                    lineHeight: 32,
                                    suffix: isWeekly
                                        ? l10n.paywallPerWeekShort
                                        : l10n.paywallPer24hShort,
                                  ),
                                ),
                                const SizedBox(width: CleverSpacing.space8),
                                PaywallMintPill(
                                  label: discountPercent != null
                                      ? l10n.paywallDiscountPill(discountPercent)
                                      : (isWeekly
                                            ? l10n.paywallPerDayPill(perDayString)
                                            : l10n.paywallOneTimePill),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              caption,
                              style: CleverTypography.caption.copyWith(
                                color: CleverColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (crossHint != null) ...[
                        const SizedBox(height: CleverSpacing.space16),
                        GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: state.isBusy
                              ? null
                              : () => controller.selectDownsellTier(
                                  isWeekly
                                      ? PaywallPlanTier.dayPass
                                      : PaywallPlanTier.weekly,
                                ),
                          child: Text(
                            crossHint,
                            style: CleverTypography.caption.copyWith(
                              color: CleverColors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: CleverSpacing.space16),
                      PaywallPrimaryCta(
                        label: ctaLabel,
                        isLoading: state.isBusy,
                        onTap: () async {
                          final outcome = await controller.purchase(
                            fromDownsell: true,
                          );
                          if (!context.mounted) return;
                          switch (outcome) {
                            case PurchaseSuccess():
                              Navigator.of(context).pop(DownsellAction.purchased);
                            case PurchasePendingPayment():
                              Navigator.of(
                                context,
                              ).pop(DownsellAction.pendingPayment);
                            case PurchaseFailure():
                              onError(l10n.paywallErrorGeneric);
                            case PurchaseCancelled():
                              break;
                          }
                        },
                      ),
                      const SizedBox(height: CleverSpacing.space16),
                      Center(
                        child: Wrap(
                          alignment: WrapAlignment.center,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            if (catalog.hasMainPlans) ...[
                              TapFeedback.scale(
                                child: GestureDetector(
                                  behavior: HitTestBehavior.opaque,
                                  onTap: state.isBusy
                                      ? null
                                      : () => Navigator.of(
                                          context,
                                        ).pop(DownsellAction.backToAnnual),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 4,
                                      horizontal: 4,
                                    ),
                                    child: Text(
                                      l10n.paywallBackToAnnual,
                                      style: CleverTypography.labelWeight(
                                        FontWeight.w600,
                                      ).copyWith(color: CleverColors.textLink),
                                    ),
                                  ),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                ),
                                child: Text(
                                  '·',
                                  style: CleverTypography.label.copyWith(
                                    color: CleverColors.textSecondary,
                                  ),
                                ),
                              ),
                            ],
                            TapFeedback.scale(
                              child: GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: state.isBusy
                                    ? null
                                    : () => Navigator.of(
                                        context,
                                      ).pop(DownsellAction.dismissAll),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 4,
                                    horizontal: 4,
                                  ),
                                  child: Text(
                                    l10n.paywallNoThanks,
                                    style: CleverTypography.label.copyWith(
                                      color: CleverColors.textSecondary,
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
              ],
            ),
          ),
          ),
        );
      },
    );
  }
}

class _SegmentedTierSwitch extends StatelessWidget {
  final bool isWeeklySelected;
  final String weeklyLabel;
  final String dayPassLabel;
  final VoidCallback onSelectWeekly;
  final VoidCallback onSelectDayPass;

  const _SegmentedTierSwitch({
    required this.isWeeklySelected,
    required this.weeklyLabel,
    required this.dayPassLabel,
    required this.onSelectWeekly,
    required this.onSelectDayPass,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: CleverColors.surfaceSelected,
        borderRadius: BorderRadius.circular(CleverRadius.chip),
      ),
      child: Row(
        children: [
          Expanded(
            child: _SegmentItem(
              label: weeklyLabel,
              selected: isWeeklySelected,
              onTap: onSelectWeekly,
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: _SegmentItem(
              label: dayPassLabel,
              selected: !isWeeklySelected,
              onTap: onSelectDayPass,
            ),
          ),
        ],
      ),
    );
  }
}

class _SegmentItem extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _SegmentItem({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: AnimatedContainer(
        duration: CleverMotion.transition,
        curve: CleverMotion.transitionCurve,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? PaywallPalette.ctaEspresso : Colors.transparent,
          borderRadius: BorderRadius.circular(CleverRadius.chip),
        ),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: CleverTypography.labelWeight(
            selected ? FontWeight.w600 : FontWeight.w500,
          ).copyWith(
            color: selected
                ? CleverColors.textOnDark
                : CleverColors.textSecondary,
          ),
        ),
      ),
    );
  }
}
