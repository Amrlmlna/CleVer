import 'package:flutter/material.dart';

import '../../../../core/theme/clever/clever_colors.dart';
import '../../../../core/theme/clever/clever_dimensions.dart';
import '../../../../core/theme/clever/clever_typography.dart';

class CleverProgressBar extends StatelessWidget {
  const CleverProgressBar({
    super.key,
    required this.index,
    required this.total,
    this.progress,
    this.height = 4,
    this.trackColor = CleverColors.surfaceSelected,
    this.fillColor = CleverColors.surfaceInverse,
    this.labelText,
    this.labelStyle,
  });

  final int index;
  final int total;
  final double? progress;
  final double height;
  final Color trackColor;
  final Color fillColor;
  final String? labelText;
  final TextStyle? labelStyle;

  @override
  Widget build(BuildContext context) {
    final fraction = (progress ?? (total <= 0 ? 0.0 : index / total)).clamp(
      0.0,
      1.0,
    );

    return Row(
      children: [
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(height / 2),
            child: Container(
              height: height,
              color: trackColor,
              alignment: Alignment.centerLeft,
              child: FractionallySizedBox(
                widthFactor: fraction,
                child: Container(height: double.infinity, color: fillColor),
              ),
            ),
          ),
        ),
        const SizedBox(width: CleverSpacing.space8),
        Text(
          labelText ?? '$index/$total',
          style: (labelStyle ?? CleverTypography.label).copyWith(
            color: CleverColors.textPrimary,
          ),
        ),
      ],
    );
  }
}
