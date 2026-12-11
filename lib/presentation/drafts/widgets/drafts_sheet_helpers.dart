import 'package:flutter/material.dart';

import '../../../core/theme/clever/clever_colors.dart';
import '../../../core/theme/clever/clever_dimensions.dart';

/// Dimmed spinner overlay rendered on completed-CV cards while downloading.
class CompletedCvDownloadOverlay extends StatelessWidget {
  const CompletedCvDownloadOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(CleverRadius.card),
        child: Container(
          color: CleverColors.textPrimary.withValues(alpha: 0.4),
          child: const Center(
            child: SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation(CleverColors.textOnDark),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
