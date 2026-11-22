import 'package:flutter/material.dart';
import 'package:clever/l10n/generated/app_localizations.dart';
import '../../../../core/theme/clever/clever_colors.dart';
import '../../../../core/theme/clever/clever_typography.dart';
import '../../../common/widgets/clever/clever_text_field.dart';

/// Position + company fields. The position field carries the typewriter
/// hint; the company is optional (only the position validates).
class JobInputHeroCard extends StatelessWidget {
  final TextEditingController controller;
  final TextEditingController companyController;
  final String hintText;

  const JobInputHeroCard({
    super.key,
    required this.controller,
    required this.companyController,
    required this.hintText,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.targetPosition,
          style: CleverTypography.label.copyWith(
            color: CleverColors.textSecondary,
          ),
        ),
        const SizedBox(height: 8),
        CleverTextField(
          controller: controller,
          hintText: hintText.isEmpty && controller.text.isEmpty
              ? l10n.positionHint
              : hintText,
          autofocus: true,
          textInputAction: TextInputAction.next,
          validator: (value) =>
              value == null || value.isEmpty ? l10n.requiredFieldFriendly : null,
        ),
        const SizedBox(height: 16),
        Text(
          l10n.companyHint,
          style: CleverTypography.label.copyWith(
            color: CleverColors.textSecondary,
          ),
        ),
        const SizedBox(height: 8),
        CleverTextField(
          controller: companyController,
          hintText: l10n.companyHint,
          textInputAction: TextInputAction.done,
        ),
      ],
    );
  }
}
