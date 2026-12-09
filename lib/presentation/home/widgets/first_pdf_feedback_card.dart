import 'package:flutter/material.dart';

import '../../../core/services/analytics_service.dart';
import '../../../core/theme/clever/clever_colors.dart';
import '../../../core/theme/clever/clever_dimensions.dart';
import '../../../core/theme/clever/clever_typography.dart';
import '../../../l10n/generated/app_localizations.dart';

class FirstPdfFeedbackCard extends StatefulWidget {
  const FirstPdfFeedbackCard({
    super.key,
    required this.attemptId,
    required this.onResolved,
  });

  final String attemptId;
  final VoidCallback onResolved;

  @override
  State<FirstPdfFeedbackCard> createState() => _FirstPdfFeedbackCardState();
}

class _FirstPdfFeedbackCardState extends State<FirstPdfFeedbackCard> {
  bool _resolved = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        AnalyticsService().trackGrowth('first_pdf_feedback_viewed', {
          'attempt_id': widget.attemptId,
        });
      }
    });
  }

  void _resolve(String response) {
    if (_resolved) return;
    _resolved = true;
    AnalyticsService().trackGrowth(
      response == 'skipped'
          ? 'first_pdf_feedback_dismissed'
          : 'first_pdf_feedback_responded',
      {'attempt_id': widget.attemptId, 'response': response},
    );
    widget.onResolved();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      margin: const EdgeInsets.fromLTRB(24, 4, 24, 18),
      padding: const EdgeInsets.fromLTRB(18, 16, 12, 8),
      decoration: BoxDecoration(
        color: CleverColors.surfaceSelected,
        borderRadius: BorderRadius.circular(CleverRadius.card),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.cleverFirstPdfFeedbackTitle,
            style: CleverTypography.h4.copyWith(
              color: CleverColors.textPrimary,
            ),
          ),
          Wrap(
            spacing: 2,
            children: [
              TextButton(
                onPressed: () => _resolve('helpful'),
                child: Text(l10n.cleverFirstPdfFeedbackYes),
              ),
              TextButton(
                onPressed: () => _resolve('not_yet'),
                child: Text(l10n.cleverFirstPdfFeedbackNo),
              ),
              TextButton(
                onPressed: () => _resolve('skipped'),
                child: Text(l10n.cleverSkip),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
