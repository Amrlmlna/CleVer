import 'package:flutter/material.dart';

import '../../../../core/theme/clever/clever_colors.dart';
import '../../../../core/theme/clever/clever_dimensions.dart';
import '../../../../core/theme/clever/clever_typography.dart';

/// Staging pill: surfaceSelected, r20, midnight micro label, thin midnight
/// stroke ✕ (not a filled cancel circle).
class CleverSkillChip extends StatelessWidget {
  const CleverSkillChip({super.key, required this.label, this.onRemove});

  final String label;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.only(left: 10, right: 7, top: 7, bottom: 7),
      decoration: BoxDecoration(
        color: CleverColors.surfaceSelected,
        borderRadius: BorderRadius.circular(CleverRadius.field),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: CleverTypography.micro.copyWith(
              color: CleverColors.textPrimary,
            ),
          ),
          if (onRemove != null) ...[
            const SizedBox(width: 6),
            GestureDetector(
              onTap: onRemove,
              child: const Icon(
                Icons.close,
                size: 13,
                color: CleverColors.textPrimary,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
