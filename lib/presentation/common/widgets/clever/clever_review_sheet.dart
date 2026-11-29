import 'package:flutter/material.dart';

import '../../../../core/theme/clever/clever_colors.dart';
import '../../../../core/theme/clever/clever_dimensions.dart';
import '../../../../core/theme/clever/clever_typography.dart';
import '../../../../l10n/generated/app_localizations.dart';
import 'clever_button.dart';

/// The review prompt as a Clever sheet (replaces the liquid-glass
/// dialog): handle + ✕, star mark, prompt copy, then the two answers —
/// positive pops true (open the store review), negative pops false
/// (constructive path), ✕ / scrim pops null (dismissed).
class CleverReviewSheet extends StatelessWidget {
  const CleverReviewSheet({super.key});

  static Future<bool?> show(BuildContext context) {
    return showModalBottomSheet<bool>(
      context: context,
      backgroundColor: CleverColors.bgCanvas,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(CleverRadius.sheet),
        ),
      ),
      builder: (_) => const CleverReviewSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(40, 16, 40, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Stack(
              children: [
                Center(
                  child: Container(
                    width: 47,
                    height: 4,
                    margin: const EdgeInsets.only(top: 8),
                    decoration: BoxDecoration(
                      color: CleverColors.surfaceInverse.withValues(
                        alpha: 0.25,
                      ),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                Positioned(
                  top: 0,
                  right: 0,
                  child: Semantics(
                    button: true,
                    label: l10n.close,
                    child: GestureDetector(
                      onTap: () => Navigator.of(context).pop(),
                      child: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: CleverColors.surfaceSelected,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.close_rounded,
                          size: 18,
                          color: CleverColors.textPrimary,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: CleverSpacing.space24),
            Center(
              child: Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: CleverColors.surfaceSelected,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.star_rounded,
                  size: 36,
                  color: CleverColors.surfaceInverse,
                ),
              ),
            ),
            const SizedBox(height: CleverSpacing.space16),
            Text(
              l10n.reviewPromptTitle,
              textAlign: TextAlign.center,
              style: CleverTypography.h3.copyWith(
                color: CleverColors.textPrimary,
              ),
            ),
            const SizedBox(height: CleverSpacing.space8),
            Text(
              l10n.reviewPromptContent,
              textAlign: TextAlign.center,
              style: CleverTypography.bodySm.copyWith(
                color: CleverColors.textSecondary,
              ),
            ),
            const SizedBox(height: CleverSpacing.space24),
            CleverButton(
              label: l10n.reviewPromptPositive,
              onTap: () => Navigator.of(context).pop(true),
            ),
            const SizedBox(height: CleverSpacing.space12),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: OutlinedButton(
                onPressed: () => Navigator.of(context).pop(false),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: CleverColors.surfaceSelected),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(26),
                  ),
                  foregroundColor: CleverColors.textPrimary,
                  textStyle: CleverTypography.bodyStrong,
                ),
                child: Text(l10n.reviewPromptNegative),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
