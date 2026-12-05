import 'package:clever/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/clever/clever_colors.dart';
import '../../../../core/theme/clever/clever_dimensions.dart';
import '../../../../core/theme/clever/clever_typography.dart';

class SummarySection extends StatelessWidget {
  final TextEditingController controller;

  const SummarySection({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextFormField(
          controller: controller,
          maxLines: 5,
          style: CleverTypography.body.copyWith(color: CleverColors.textPrimary),
          decoration: InputDecoration(
            hintText: l10n.summaryHint,
            hintStyle: CleverTypography.body.copyWith(
              color: CleverColors.textSecondary.withValues(alpha: 0.55),
            ),
            filled: true,
            fillColor: CleverColors.bgCanvas,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 20,
              vertical: 16,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(CleverRadius.field),
              borderSide: const BorderSide(
                color: CleverColors.borderSubtle,
                width: CleverStrokes.hairline,
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(CleverRadius.field),
              borderSide: const BorderSide(
                color: CleverColors.borderSubtle,
                width: CleverStrokes.hairline,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(CleverRadius.field),
              borderSide: const BorderSide(
                color: CleverColors.textPrimary,
                width: CleverStrokes.focus,
              ),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(CleverRadius.field),
              borderSide: const BorderSide(
                color: CleverColors.bgDanger,
                width: CleverStrokes.hairline,
              ),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(CleverRadius.field),
              borderSide: const BorderSide(
                color: CleverColors.bgDanger,
                width: CleverStrokes.focus,
              ),
            ),
          ),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return l10n.summaryEmpty;
            }
            return null;
          },
        ),
      ],
    );
  }
}
