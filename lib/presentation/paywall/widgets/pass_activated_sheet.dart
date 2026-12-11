import 'package:clever/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_micro_interactions/flutter_micro_interactions.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../../core/services/feedback_service.dart';
import '../../../core/theme/clever/clever_colors.dart';
import '../../../core/theme/clever/clever_dimensions.dart';
import '../../../core/theme/clever/clever_motion.dart';
import '../../../core/theme/clever/clever_typography.dart';
import '../models/paywall_models.dart';
import 'paywall_visuals.dart';

/// Screen 4 (`04 · Pass Activated (Success Sheet)`, Figma `819:1885`).
/// Minimalist `r44` Vanilla celebration bottom sheet with falling confetti
/// rendered above the dimmed backdrop.
class PassActivatedSheet extends StatelessWidget {
  final PaywallSuccessData data;
  final PaywallSource source;

  const PassActivatedSheet({
    super.key,
    required this.data,
    required this.source,
  });

  static Future<PaywallResultAction> show(
    BuildContext context, {
    required PaywallSuccessData data,
    required PaywallSource source,
  }) async {
    CleverFeedback.celebrate();
    final result = await showGeneralDialog<PaywallResultAction>(
      context: context,
      useRootNavigator: true,
      barrierDismissible: true,
      barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
      barrierColor: PaywallPalette.sheetScrim,
      transitionDuration: CleverMotion.sheet,
      pageBuilder: (dialogContext, animation, secondaryAnimation) {
        return PassActivatedSheet(data: data, source: source);
      },
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        final isReverse = animation.status == AnimationStatus.reverse;
        if (CleverMotion.reduceMotion(context)) {
          return FadeTransition(
            opacity: animation.drive(
              CurveTween(curve: isReverse ? Curves.easeIn : Curves.easeOut),
            ),
            child: child,
          );
        }
        final curve = isReverse ? CleverMotion.exitCurve : CleverMotion.drawer;
        return FadeTransition(
          opacity: animation.drive(CurveTween(curve: curve)),
          child: SlideTransition(
            position: animation.drive(
              Tween<Offset>(
                begin: const Offset(0, 0.08),
                end: Offset.zero,
              ).chain(CurveTween(curve: curve)),
            ),
            child: child,
          ),
        );
      },
    );
    return result ?? PaywallResultAction.purchasedDownload;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final localeTag = Localizations.localeOf(context).toLanguageTag();

    final planLabel = switch (data.tier) {
      PaywallPlanTier.annual => l10n.paywallPlanLabelAnnual,
      PaywallPlanTier.monthly => l10n.paywallPlanLabelMonthly,
      PaywallPlanTier.weekly => l10n.paywallPlanLabelWeekly,
      PaywallPlanTier.dayPass => l10n.paywallPlanLabel24h,
    };

    final priceString = PaywallPriceFormatter.normalizeDisplayPrice(
      data.package.storeProduct.priceString,
    );
    final expiry = data.expirationDate ?? DateTime.now().add(const Duration(days: 365));
    final formattedDate = DateFormat('d MMM y', localeTag)
        .format(expiry.toLocal())
        .toLowerCase();

    final primaryLabel = source == PaywallSource.wallet
        ? l10n.paywallSuccessCtaStart
        : l10n.paywallSuccessCtaDownload;

    return Material(
      type: MaterialType.transparency,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Align(
            alignment: Alignment.bottomCenter,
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
                          const SizedBox(height: CleverSpacing.space16),
                          PaywallMintPill(
                            label: l10n.paywallSuccessPill,
                            dense: true,
                          ),
                          const SizedBox(height: CleverSpacing.space16),
                          Text(
                            l10n.paywallSuccessHeadline,
                            style: CleverTypography.h3.copyWith(
                              color: CleverColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            l10n.paywallSuccessSubtitle,
                            style: CleverTypography.labelWeight(
                              FontWeight.w400,
                            ).copyWith(color: CleverColors.textSecondary),
                          ),
                          const SizedBox(height: CleverSpacing.space16),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 18,
                            ),
                            decoration: BoxDecoration(
                              color: CleverColors.surfaceSelected,
                              borderRadius: BorderRadius.circular(
                                CleverRadius.card,
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Flexible(
                                      child: Text(
                                        planLabel,
                                        style: GoogleFonts.inter(
                                          fontSize: 16,
                                          height: 22 / 16,
                                          fontWeight: FontWeight.w600,
                                          letterSpacing: -0.16,
                                          color: CleverColors.textPrimary,
                                        ),
                                      ),
                                    ),
                                    if (data.savingsCompactAmount != null) ...[
                                      const SizedBox(width: 8),
                                      PaywallMintPill(
                                        label: l10n.paywallSavingsChip(
                                          data.savingsCompactAmount!,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  l10n.paywallActiveUntil(
                                    formattedDate,
                                    priceString,
                                  ),
                                  style: CleverTypography.caption.copyWith(
                                    color: CleverColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: CleverSpacing.space16),
                          PaywallPrimaryCta(
                            label: primaryLabel,
                            onTap: () => Navigator.of(
                              context,
                            ).pop(PaywallResultAction.purchasedDownload),
                          ),
                          if (source != PaywallSource.wallet) ...[
                            const SizedBox(height: CleverSpacing.space16),
                            Center(
                              child: TapFeedback.scale(
                                child: GestureDetector(
                                  behavior: HitTestBehavior.opaque,
                                  onTap: () => Navigator.of(
                                    context,
                                  ).pop(PaywallResultAction.purchasedOpenWallet),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 2,
                                      horizontal: 8,
                                    ),
                                    child: Text(
                                      l10n.paywallSuccessViewWallet,
                                      style: CleverTypography.label.copyWith(
                                        color: CleverColors.textSecondary,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const Positioned.fill(
            child: PaywallConfettiOverlay(show: true),
          ),
        ],
      ),
    );
  }
}
