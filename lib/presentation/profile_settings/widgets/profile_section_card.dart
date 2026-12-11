import 'package:flutter/material.dart';
import 'package:flutter_micro_interactions/flutter_micro_interactions.dart';

import '../../../core/theme/clever/clever_colors.dart';
import '../../../core/theme/clever/clever_dimensions.dart';
import '../../../core/theme/clever/clever_typography.dart';
import '../../common/widgets/tinted_asset_icon.dart';

/// A ProfilePage group: heading + one rounded card of rows separated by
/// 10% dividers (Figma 720:1897). Rows give tap scale feedback; the card
/// staggers in like the onboarding list steps.
class ProfileSectionCard extends StatelessWidget {
  final String heading;
  final List<ProfileRow> rows;

  const ProfileSectionCard({
    super.key,
    required this.heading,
    required this.rows,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Opacity(
          opacity: 0.62,
          child: Text(
            heading,
            style: CleverTypography.label.copyWith(
              color: CleverColors.textPrimary,
            ),
          ),
        ),
        const SizedBox(height: CleverSpacing.space12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
          decoration: BoxDecoration(
            color: CleverColors.surfaceSelected,
            borderRadius: BorderRadius.circular(CleverRadius.card),
          ),
          child: Column(
            children: [
              for (var i = 0; i < rows.length; i++)
                StaggeredItem(
                  index: i,
                  child: rows[i],
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class ProfileRow extends StatelessWidget {
  final String? iconAsset;
  final IconData? icon;
  final String label;
  final VoidCallback? onTap;
  final Widget? trailing;

  /// Tint the icon with [iconColor] instead of the default midnight ink
  /// (used for the danger-red delete row).
  final Color? iconColor;
  final bool showDivider;

  const ProfileRow({
    super.key,
    this.iconAsset,
    this.icon,
    required this.label,
    this.onTap,
    this.trailing,
    this.iconColor,
    this.showDivider = true,
  }) : assert(iconAsset != null || icon != null);

  @override
  Widget build(BuildContext context) {
    final tint = iconColor ?? CleverColors.textPrimary;
    final row = Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          if (iconAsset != null)
            TintedAssetIcon(
              asset: iconAsset!,
              color: tint,
            )
          else
            Icon(icon, size: 22, color: tint),
          const SizedBox(width: CleverSpacing.space8),
          Expanded(
            child: Text(
              label,
              style: CleverTypography.h4Weight(FontWeight.w500).copyWith(
                fontSize: 18,
                height: 24 / 18,
                color: iconColor ?? CleverColors.textPrimary,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (trailing != null) ...[
            const SizedBox(width: CleverSpacing.space8),
            trailing!,
          ] else ...[
            const SizedBox(width: CleverSpacing.space8),
            const TintedAssetIcon(
              asset: 'assets/images/home/ic_arrow_down_right.png',
              color: CleverColors.textPrimary,
            ),
          ],
        ],
      ),
    );

    return Column(
      children: [
        if (onTap != null)
          TapFeedback.scale(child: GestureDetector(onTap: onTap, child: row))
        else
          row,
        if (showDivider)
          Container(
            height: 1,
            color: CleverColors.textPrimary.withValues(alpha: 0.1),
          ),
      ],
    );
  }
}
