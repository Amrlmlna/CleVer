import 'package:flutter/material.dart';

import '../../../../core/theme/clever/clever_colors.dart';

/// Matte paper veil with a quiet monochrome lock icon for gated templates.
/// Zero frosted blur and zero pill badges.
class LockedOverlay extends StatelessWidget {
  const LockedOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                CleverColors.bgCanvas.withValues(alpha: 0.20),
                CleverColors.bgCanvas.withValues(alpha: 0.14),
                CleverColors.bgCanvas.withValues(alpha: 0.72),
              ],
              stops: const [0.0, 0.56, 1.0],
            ),
          ),
        ),
        const Positioned(
          top: 10,
          right: 10,
          child: Icon(
            Icons.lock_outline_rounded,
            size: 16,
            color: CleverColors.textPrimary,
          ),
        ),
      ],
    );
  }
}
