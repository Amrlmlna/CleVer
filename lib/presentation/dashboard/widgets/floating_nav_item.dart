import 'package:flutter/material.dart';
import 'package:flutter_micro_interactions/flutter_micro_interactions.dart';

import '../../../core/theme/clever/clever_colors.dart';
import '../../../core/theme/clever/clever_dimensions.dart';
import '../../../core/theme/clever/clever_typography.dart';
import '../../common/widgets/tinted_asset_icon.dart';

/// One bottom-nav item: the active tab renders as a midnight pill with icon
/// + label (h4), inactive tabs as bare midnight icons. The single exported
/// glyph per tab is tinted per state.
class FloatingNavItem extends StatelessWidget {
  final int index;
  final String iconAsset;
  final String label;
  final int currentIndex;
  final VoidCallback onTap;
  final Key? itemKey;

  /// Right padding of the ACTIVE pill. The capsule adds its own trailing
  /// padding after the last item — without a tighter value here the two
  /// stack into a wide cream tail after the label.
  final double activePaddingRight;

  const FloatingNavItem({
    super.key,
    required this.index,
    required this.iconAsset,
    required this.label,
    required this.currentIndex,
    required this.onTap,
    this.itemKey,
    this.activePaddingRight = 18,
  });

  @override
  Widget build(BuildContext context) {
    final isSelected = currentIndex == index;

    return TapFeedback.scale(
      child: GestureDetector(
        key: itemKey,
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: isSelected
            ? Container(
                height: 58,
                padding: EdgeInsets.only(
                  left: 19,
                  right: activePaddingRight,
                  top: 18,
                  bottom: 16,
                ),
                decoration: BoxDecoration(
                  color: CleverColors.surfaceInverse,
                  borderRadius: BorderRadius.circular(CleverRadius.button),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TintedAssetIcon(
                      asset: iconAsset,
                      color: CleverColors.textOnInverse,
                    ),
                    const SizedBox(width: 11),
                    Text(
                      label,
                      style: CleverTypography.h4.copyWith(
                        color: CleverColors.textOnInverse,
                      ),
                    ),
                  ],
                ),
              )
            : SizedBox(
                width: 44,
                height: 44,
                child: Center(
                  child: TintedAssetIcon(
                    asset: iconAsset,
                    color: CleverColors.textPrimary,
                  ),
                ),
              ),
      ),
    );
  }
}
