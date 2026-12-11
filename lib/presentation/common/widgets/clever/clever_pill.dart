import 'package:flutter/material.dart';
import 'package:flutter_micro_interactions/flutter_micro_interactions.dart';

import '../../../../core/services/feedback_service.dart';
import '../../../../core/theme/clever/clever_colors.dart';
import '../../../../core/theme/clever/clever_dimensions.dart';
import '../../../../core/theme/clever/clever_motion.dart';
import '../../../../core/theme/clever/clever_typography.dart';

/// A fully rounded pill: midnight when selected, surfaceSelected when not.
/// Used for the notification filter chips, the drafts folder count badge
/// and the generated-PDF template filters.
///
/// [dense] is the smaller variant for horizontal filter rows — a tighter
/// padding and the label type instead of the h4.
class CleverPill extends StatelessWidget {
  const CleverPill({
    super.key,
    required this.label,
    required this.selected,
    this.onTap,
    this.dense = false,
    this.labelStyle,
    this.padding,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final bool dense;

  /// Overrides the label type (defaults to h4, or label when [dense]).
  final TextStyle? labelStyle;

  /// Overrides the pill padding.
  final EdgeInsets? padding;

  @override
  Widget build(BuildContext context) {
    final (defaultPadding, defaultStyle) = dense
        ? (
            const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
            CleverTypography.label,
          )
        : (
            const EdgeInsets.only(left: 23, right: 24, top: 9, bottom: 8),
            CleverTypography.h4,
          );

    final pill = AnimatedContainer(
      duration: CleverMotion.fast,
      curve: CleverMotion.easeOut,
      padding: padding ?? defaultPadding,
      decoration: BoxDecoration(
        color: selected
            ? CleverColors.surfaceInverse
            : CleverColors.surfaceSelected,
        borderRadius: BorderRadius.circular(CleverRadius.chip),
      ),
      child: Text(
        label,
        style: (labelStyle ?? defaultStyle).copyWith(
          color: selected
              ? CleverColors.textOnInverse
              : CleverColors.textPrimary,
        ),
      ),
    );

    if (onTap == null) return pill;

    return TapFeedback.scale(
      child: GestureDetector(
        onTap: () {
          CleverFeedback.selection();
          onTap!();
        },
        child: pill,
      ),
    );
  }
}
