import 'package:clever/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';

import '../../../core/theme/clever/clever_colors.dart';
import '../../../core/theme/clever/clever_dimensions.dart';
import '../../../core/theme/clever/clever_typography.dart';
import 'paywall_visuals.dart';

/// Minimalist `r44` Vanilla sheet for deferred Android billing (`paymentPendingError`),
/// such as cash payments at convenience stores or virtual accounts in Indonesia.
class PaywallPendingSheet extends StatelessWidget {
  const PaywallPendingSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      backgroundColor: Colors.transparent,
      barrierColor: PaywallPalette.sheetScrim,
      builder: (_) => const PaywallPendingSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(
        top: Radius.circular(CleverRadius.sheet),
      ),
      child: Container(
        width: double.infinity,
        color: CleverColors.bgCanvas,
        child: Stack(
          children: [
            const Positioned.fill(child: PaywallSheetPrismaticBackdrop()),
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
                  PaywallContextPill(label: l10n.paywallPendingPill),
                  const SizedBox(height: CleverSpacing.space16),
                  Text(
                    l10n.paywallPendingHeadline,
                    style: CleverTypography.h3.copyWith(
                      color: CleverColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    l10n.paywallPendingSubtitle,
                    style: CleverTypography.labelWeight(
                      FontWeight.w400,
                    ).copyWith(color: CleverColors.textSecondary),
                  ),
                  const SizedBox(height: CleverSpacing.space24),
                  PaywallPrimaryCta(
                    label: l10n.paywallPendingCta,
                    onTap: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
