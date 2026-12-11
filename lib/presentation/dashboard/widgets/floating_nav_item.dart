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

  /// Padding of the ACTIVE pill. The expanding (last-item) pill uses
  /// tighter horizontal padding so the label fits on narrow screens.
  final EdgeInsetsGeometry activePadding;

  const FloatingNavItem({
    super.key,
    required this.index,
    required this.iconAsset,
    required this.label,
    required this.currentIndex,
    required this.onTap,
    this.itemKey,
    this.activePadding = const EdgeInsets.only(
      left: 19,
      right: 18,
      top: 18,
      bottom: 16,
    ),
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
                padding: activePadding,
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
