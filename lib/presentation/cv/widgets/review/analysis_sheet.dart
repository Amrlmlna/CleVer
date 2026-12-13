import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_micro_interactions/flutter_micro_interactions.dart';

import '../../../../core/theme/clever/clever_colors.dart';
import '../../../../core/theme/clever/clever_dimensions.dart';
import '../../../../core/theme/clever/clever_typography.dart';
import '../../../../domain/entities/tailor_analysis.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../core/services/analytics_service.dart';
import '../../../common/widgets/clever/clever_button.dart';
import '../../../common/widgets/clever/clever_sheet.dart';

/// The "analisis ai" bottom sheet (staging 778:1016 result / 783:2226
/// loading). One sheet with two states: a staged loading body (spinner,
/// skeletons, "lewati analisis") that morphs into the results after a
/// minimum display time — the analysis itself already arrives inside the
/// tailor response, so the staged wait is theater per the approved
/// decision — and the results body (score sentence, naturalResponse,
/// requirement checks, "mengerti").
///
/// Dismissal is buttons-only (no drag, no scrim tap); system back acts as
/// an implicit skip. Reopening from the AnalisisAiCard goes straight to
/// the results.
class AnalysisSheet extends StatefulWidget {
  const AnalysisSheet({
    super.key,
    required this.analysis,
    this.stagedLoading = false,
  });

  final TailorAnalysis analysis;
  final bool stagedLoading;

  static const _stagedLoadingDuration = Duration(milliseconds: 2000);

  static Future<void> show(
    BuildContext context, {
    required TailorAnalysis analysis,
    bool stagedLoading = false,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      isDismissible: false,
      enableDrag: false,
      backgroundColor: CleverColors.bgCanvas,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(CleverRadius.sheet),
        ),
      ),
      builder: (_) =>
          AnalysisSheet(analysis: analysis, stagedLoading: stagedLoading),
    );
  }

  @override
  State<AnalysisSheet> createState() => _AnalysisSheetState();
}

class _AnalysisSheetState extends State<AnalysisSheet> {
  late bool _loading = widget.stagedLoading;
  Timer? _morphTimer;

  @override
  void initState() {
    super.initState();
    if (_loading) {
      _morphTimer = Timer(AnalysisSheet._stagedLoadingDuration, () {
        if (mounted) setState(() => _loading = false);
      });
    }
  }

  @override
  void dispose() {
    _morphTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final analysis = widget.analysis;

    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.88,
      ),
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          child: _loading
              ? _LoadingBody(
                  key: const ValueKey('loading'),
                  onSkip: () {
                    AnalyticsService().trackAnalysisSkipped();
                    Navigator.of(context).pop();
                  },
                )
              : _ResultBody(
                  key: const ValueKey('result'),
                  analysis: analysis,
                  onAcknowledge: () {
                    AnalyticsService().trackAnalysisAcknowledged();
                    Navigator.of(context).pop();
                  },
                ),
        ),
      ),
    );
  }
}

class _LoadingBody extends StatelessWidget {
  const _LoadingBody({super.key, required this.onSkip});

  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Padding(
      padding: const EdgeInsets.fromLTRB(32, 16, 32, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CleverSheetHeader(onClose: onSkip),
          const SizedBox(height: 16),
          Flexible(
            child: FadingScrollArea(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(
                    width: 60,
                    height: 60,
                    child: CircularProgressIndicator(
                      strokeWidth: 5,
                      color: CleverColors.bgAi,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    l10n.analysisSheetLoadingTitle,
                    style: CleverTypography.h3.copyWith(
                      color: CleverColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.analysisSheetLoadingSubtitle,
                    style: CleverTypography.bodySm.copyWith(
                      color: CleverColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 20),
                  // Decorative placeholders — keep them out of the reading order.
                  ExcludeSemantics(
                    child: SkeletonScope(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          for (final width in const [220.0, 280.0, 170.0])
                            Padding(
                              padding: const EdgeInsets.only(bottom: 18),
                              child: LoadingSkeleton(
                                width: width,
                                height: 14,
                                borderRadius: BorderRadius.circular(7),
                                baseColor: CleverColors.surfaceSelected,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    l10n.analysisSheetLoadingHint,
                    style: CleverTypography.caption.copyWith(
                      color: CleverColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: OutlinedButton(
              onPressed: onSkip,
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: CleverColors.surfaceSelected),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(26),
                ),
                foregroundColor: CleverColors.textPrimary,
                textStyle: CleverTypography.bodyStrong,
              ),
              child: Text(l10n.analysisSkip),
            ),
          ),
        ],
      ),
    );
  }
}

class _ResultBody extends StatelessWidget {
  const _ResultBody({
    super.key,
    required this.analysis,
    required this.onAcknowledge,
  });

  final TailorAnalysis analysis;
  final VoidCallback onAcknowledge;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final unassessed = analysis.unassessedRequirements ?? const [];

    return Padding(
      padding: const EdgeInsets.fromLTRB(32, 16, 32, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const CleverSheetHeader(),
          const SizedBox(height: 18),
          Flexible(
            child: FadingScrollArea(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    analysisScoreLabel(l10n, analysis),
                    style: CleverTypography.h2.copyWith(
                      color: CleverColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    analysis.naturalResponse,
                    style: CleverTypography.body.copyWith(
                      color: CleverColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 20),
                  for (final check in analysis.requirementChecks) ...[
                    _CheckRow(check: check),
                    if (check != analysis.requirementChecks.last)
                      const SizedBox(height: 16),
                  ],
                  if (unassessed.isNotEmpty) ...[
                    const SizedBox(height: 20),
                    Text(
                      l10n.analysisUnassessedRequirements,
                      style: CleverTypography.bodyStrong,
                    ),
                    for (final item in unassessed)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          item.message,
                          style: CleverTypography.bodySm,
                        ),
                      ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          CleverButton(label: l10n.analysisAcknowledge, onTap: onAcknowledge),
        ],
      ),
    );
  }
}

String analysisScoreLabel(AppLocalizations l10n, TailorAnalysis analysis) {
  if (analysis.assessedCount == 0) return l10n.analysisNoAssessedRequirements;
  if (analysis.hasAssessmentScope) {
    return l10n.aiAnalysisAssessedScore(
      analysis.metCount,
      analysis.assessedCount,
    );
  }
  return l10n.aiAnalysisScoreSentence(
    analysis.metCount,
    analysis.assessedCount,
  );
}

class _CheckRow extends StatelessWidget {
  const _CheckRow({required this.check});

  final RequirementCheck check;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final met = check.isMet;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Icon(
            met ? Icons.check_circle : Icons.do_not_disturb_on,
            size: 16,
            color: met ? CleverColors.textSuccess : CleverColors.bgAction,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _fieldLabel(l10n, check.field),
                style: CleverTypography.bodyStrong.copyWith(
                  color: CleverColors.textPrimary,
                ),
              ),
              Text(
                check.message,
                style: CleverTypography.bodySm.copyWith(
                  color: CleverColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  String _fieldLabel(AppLocalizations l10n, String field) {
    return switch (field) {
      'YOE' => l10n.analysisCheckYoe,
      'Skills' => l10n.analysisCheckSkills,
      'Location' => l10n.analysisCheckLocation,
      'Relevance' => l10n.analysisCheckRelevance,
      'Level' => l10n.analysisCheckLevel,
      'Education' => l10n.analysisCheckEducation,
      _ => field.toLowerCase(),
    };
  }
}
