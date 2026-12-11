import 'package:flutter/material.dart';

import '../../../../core/theme/clever/clever_colors.dart';
import '../../../../core/theme/clever/clever_dimensions.dart';
import '../../../../core/theme/clever/clever_typography.dart';

/// One option row on a Clever sheet: icon, label and a forward arrow on a
/// `surfaceSelected` card. Shared by the scan, job-scan and import-CV sheets.
class CleverSourceRow extends StatelessWidget {
  const CleverSourceRow({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(CleverRadius.card),
        child: Container(
          padding: const EdgeInsets.all(CleverSpacing.space16),
          decoration: BoxDecoration(
            color: CleverColors.surfaceSelected,
            borderRadius: BorderRadius.circular(CleverRadius.card),
          ),
          child: Row(
            children: [
              Icon(icon, size: 24, color: CleverColors.surfaceInverse),
              const SizedBox(width: CleverSpacing.space16),
              Expanded(
                child: Text(
                  label,
                  style: CleverTypography.bodyStrong.copyWith(
                    color: CleverColors.textPrimary,
                  ),
                ),
              ),
              const Icon(
                Icons.arrow_forward,
                size: 18,
                color: CleverColors.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
