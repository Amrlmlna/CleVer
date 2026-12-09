import 'package:flutter/material.dart';

import '../../../../core/services/feedback_service.dart';
import '../../../../core/theme/clever/clever_colors.dart';
import '../../../../core/theme/clever/clever_dimensions.dart';
import '../../../../core/theme/clever/clever_motion.dart';
import '../../../../core/theme/clever/clever_typography.dart';

class CleverOptionTile extends StatelessWidget {
  const CleverOptionTile({
    super.key,
    required this.label,
    required this.onTap,
    this.selected = false,
    this.trailingIcon,
    this.compact = false,
  });

  final String label;
  final VoidCallback onTap;
  final bool selected;
  final IconData? trailingIcon;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final (fill, foreground, iconColor) = selected
        ? (
            CleverColors.surfaceInverse,
            CleverColors.textOnDark,
            CleverColors.bgCanvas,
          )
        : (
            CleverColors.surfaceSelected,
            CleverColors.textPrimary,
            CleverColors.surfaceInverse,
          );

    return Semantics(
      button: true,
      selected: selected,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(CleverRadius.button),
        child: AnimatedContainer(
          duration: CleverMotion.micro,
          curve: CleverMotion.easeOut,
          color: fill,
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () {
                CleverFeedback.selection();
                onTap();
              },
              child: Padding(
                padding: compact
                    ? const EdgeInsets.symmetric(horizontal: 18, vertical: 12)
                    : const EdgeInsets.only(
                        left: 34,
                        top: 17,
                        bottom: 17,
                        right: 24,
                      ),
                child: Row(
                  children: [
                    Flexible(
                      fit: compact ? FlexFit.tight : FlexFit.loose,
                      child: Text(
                        label,
                        style:
                            (compact
                                    ? CleverTypography.bodyStrong
                                    : CleverTypography.h4)
                                .copyWith(color: foreground),
                      ),
                    ),
                    if (trailingIcon != null) ...[
                      const SizedBox(width: CleverSpacing.space12),
                      Icon(
                        trailingIcon,
                        size: compact ? 20 : 24,
                        color: iconColor,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
