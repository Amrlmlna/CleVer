import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:clever/l10n/generated/app_localizations.dart';
import '../../../../core/theme/clever/clever_colors.dart';
import '../../../../core/theme/clever/clever_dimensions.dart';
import '../../../../core/theme/clever/clever_typography.dart';

class LockedOverlay extends StatelessWidget {
  final bool isPremium;

  const LockedOverlay({super.key, required this.isPremium});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
        child: Container(
          color: CleverColors.scrim.withValues(alpha: 0.3),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: CleverColors.surfaceInverse.withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: CleverColors.textOnDark.withValues(alpha: 0.2),
                      width: 1.5,
                    ),
                  ),
                  child: const Icon(
                    Icons.lock_rounded,
                    color: CleverColors.textOnDark,
                    size: 28,
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: CleverColors.bgCanvas,
                    borderRadius: BorderRadius.circular(CleverRadius.chip),
                  ),
                  child: Text(
                    isPremium ? l10n.premium : l10n.locked,
                    style: CleverTypography.microWeight(
                      FontWeight.w600,
                    ).copyWith(color: CleverColors.textPrimary),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.jobHunterPass,
                  style: CleverTypography.caption.copyWith(
                    color: CleverColors.textOnDark.withValues(alpha: 0.9),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
