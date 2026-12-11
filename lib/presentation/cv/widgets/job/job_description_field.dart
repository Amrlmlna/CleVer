import 'package:flutter/material.dart';
import 'package:clever/l10n/generated/app_localizations.dart';
import '../../../../core/theme/clever/clever_colors.dart';
import '../../../../core/theme/clever/clever_typography.dart';
import '../../../common/widgets/clever/clever_text_field.dart';

/// The pasted job description — the raw material the tailoring reads.
class JobDescriptionField extends StatelessWidget {
  final TextEditingController controller;

  const JobDescriptionField({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.jobDetailLabel,
          style: CleverTypography.label.copyWith(
            color: CleverColors.textSecondary,
          ),
        ),
        const SizedBox(height: 8),
        CleverTextField(
          controller: controller,
          hintText: l10n.jobDetailHint,
          maxLines: 6,
          keyboardType: TextInputType.multiline,
        ),
      ],
    );
  }
}
