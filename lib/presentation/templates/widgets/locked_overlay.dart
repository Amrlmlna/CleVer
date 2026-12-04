import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/clever/clever_colors.dart';
import '../../../../core/theme/clever/clever_dimensions.dart';
import '../../paywall/widgets/paywall_visuals.dart';

/// Matte paper veil + minimalist `Pro` pill for gated templates.
/// Keeps the CV preview crisp and readable with zero frosted blur or padlocks.
class LockedOverlay extends StatelessWidget {
  final bool isPremium;

  const LockedOverlay({super.key, this.isPremium = false});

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
                CleverColors.bgCanvas.withValues(alpha: 0.12),
                CleverColors.bgCanvas.withValues(alpha: 0.06),
                CleverColors.bgCanvas.withValues(alpha: 0.78),
              ],
              stops: const [0.0, 0.58, 1.0],
            ),
          ),
        ),
        Positioned(
          top: 10,
          left: 10,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: PaywallPalette.ctaEspresso,
              borderRadius: BorderRadius.circular(CleverRadius.chip),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 5,
                  height: 5,
                  decoration: const BoxDecoration(
                    color: PaywallPalette.mintAccent,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 5),
                Text(
                  'Pro',
                  style: GoogleFonts.inter(
                    fontSize: 10.5,
                    height: 12 / 10.5,
                    fontWeight: FontWeight.w600,
                    color: CleverColors.textOnDark,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
