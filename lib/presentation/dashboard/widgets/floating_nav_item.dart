import 'package:flutter/material.dart';
import 'package:flutter_micro_interactions/flutter_micro_interactions.dart';

import '../../../core/theme/clever/clever_colors.dart';
import '../../../core/theme/clever/clever_dimensions.dart';
import '../../../core/theme/clever/clever_typography.dart';
import '../../common/widgets/tinted_asset_icon.dart';

/// One bottom-nav item: the active tab renders as a midnight pill with icon
/// + label (h4), inactive tabs as bare midnight icons. The single exported
/// glyph per tab is tinted per state.
///
/// When [expandsWhenActive] is set (the last item), the active pill stretches
/// to fill the capsule's trailing space — otherwise a dead cream gap would
/// sit between the pill and the FAB.
class FloatingNavItem extends StatelessWidget {
  final int index;
  final String iconAsset;
  final String label;
  final int currentIndex;
  final VoidCallback onTap;
  final Key? itemKey;
  final bool expandsWhenActive;

  const FloatingNavItem({
    super.key,
    required this.index,
    required this.iconAsset,
    required this.label,
    required this.currentIndex,
    required this.onTap,
    this.itemKey,
    this.expandsWhenActive = false,
  });

  @override
  Widget build(BuildContext context) {
    final isSelected = currentIndex == index;
    if (!isSelected) {
      return SizedBox(
        width: 44,
        height: 44,
        child: Center(
          child: TintedAssetIcon(
            asset: iconAsset,
            color: CleverColors.textPrimary,
          ),
        ),
      );
    }

    final pill = Container(
      height: 58,
      padding: EdgeInsets.only(
        left: 19,
        right: expandsWhenActive ? 12 : 18,
        top: 18,
        bottom: 16,
      ),
      decoration: BoxDecoration(
        color: CleverColors.surfaceInverse,
        borderRadius: BorderRadius.circular(CleverRadius.button),
      ),
      child: Row(
        mainAxisAlignment: expandsWhenActive
            ? MainAxisAlignment.center
            : MainAxisAlignment.start,
        children: [
          TintedAssetIcon(
            asset: iconAsset,
            color: CleverColors.textOnInverse,
          ),
          const SizedBox(width: 11),
          Flexible(
            child: Text(
              label,
              style: CleverTypography.h4.copyWith(
                color: CleverColors.textOnInverse,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );

    // Compact pills hug; the expanding pill absorbs the trailing space.
    // Flexible keeps either within the row so long labels can never
    // overflow the bar.
    return TapFeedback.scale(
      child: GestureDetector(
        key: itemKey,
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: expandsWhenActive ? Expanded(child: pill) : Flexible(child: pill),
      ),
    );
  }
}
