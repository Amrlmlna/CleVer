import 'package:clever/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';

import '../../../common/widgets/clever/clever_text_field.dart';

class SummarySection extends StatelessWidget {
  final TextEditingController controller;

  const SummarySection({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CleverTextField(
          controller: controller,
          hintText: l10n.summaryHint,
          surface: CleverFieldSurface.outline,
          maxLines: 5,
        ),
      ],
    );
  }
}
