import 'package:clever/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_micro_interactions/flutter_micro_interactions.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/services/analytics_service.dart';
import '../../../core/services/feedback_service.dart';
import '../../../core/theme/clever/clever_colors.dart';
import '../../../core/theme/clever/clever_dimensions.dart';
import '../../../core/theme/clever/clever_typography.dart';
import '../../../core/utils/custom_snackbar.dart';
import '../../../domain/entities/cover_letter.dart';
import '../../common/widgets/clever/clever_button.dart';
import '../../common/widgets/clever/clever_text_field.dart';
import '../providers/cover_letter_provider.dart';

class CoverLetterRewriteResult {
  const CoverLetterRewriteResult({this.rewrittenText, this.rewrittenLetter});
  final String? rewrittenText;
  final Map<String, dynamic>? rewrittenLetter;
}

class CoverLetterRewriteSheet extends ConsumerStatefulWidget {
  const CoverLetterRewriteSheet({
    super.key,
    required this.section,
    required this.locale,
    this.currentText,
    this.currentLetter,
    this.jobTitle,
    this.company,
  });

  final CoverLetterRewriteSection section;
  final String locale;
  final String? currentText;
  final CoverLetter? currentLetter;
  final String? jobTitle;
  final String? company;

  static Future<CoverLetterRewriteResult?> show(
    BuildContext context, {
    required CoverLetterRewriteSection section,
    required String locale,
    String? currentText,
    CoverLetter? currentLetter,
    String? jobTitle,
    String? company,
  }) {
    return showModalBottomSheet<CoverLetterRewriteResult>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: CleverColors.bgCanvas,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(CleverRadius.sheet),
        ),
      ),
      builder: (_) => CoverLetterRewriteSheet(
        section: section,
        locale: locale,
        currentText: currentText,
        currentLetter: currentLetter,
        jobTitle: jobTitle,
        company: company,
      ),
    );
  }

  @override
  ConsumerState<CoverLetterRewriteSheet> createState() =>
      _CoverLetterRewriteSheetState();
}

class _CoverLetterRewriteSheetState
    extends ConsumerState<CoverLetterRewriteSheet> {
  CoverLetterRewriteMode _mode = CoverLetterRewriteMode.moreConcise;
  final _customController = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _customController.dispose();
    super.dispose();
  }

  Future<void> _apply() async {
    if (_busy) return;
    final l10n = AppLocalizations.of(context)!;
    final customText = _customController.text.trim();
    final effectiveMode = customText.isNotEmpty
        ? CoverLetterRewriteMode.custom
        : _mode;

    setState(() => _busy = true);
    try {
      final remote = ref.read(remoteCoverLetterDataSourceProvider);
      final res = await remote.rewriteCoverLetter(
        section: widget.section,
        currentText: widget.currentText,
        currentLetterJson: widget.currentLetter == null
            ? null
            : {
                'subject': widget.currentLetter!.subject,
                'salutation': widget.currentLetter!.salutation,
                'opening': widget.currentLetter!.opening,
                'bodyParagraphs': widget.currentLetter!.bodyParagraphs,
                'closing': widget.currentLetter!.closing,
                'signOff': widget.currentLetter!.signOff,
                'highlightsUsed': widget.currentLetter!.highlightsUsed,
              },
        mode: effectiveMode,
        customInstruction: customText.isNotEmpty ? customText : null,
        locale: widget.locale,
        jobTitle: widget.jobTitle,
        company: widget.company,
      );

      AnalyticsService().trackEvent(
        'cover_letter_rewritten',
        properties: {
          'section': widget.section.apiValue,
          'mode': effectiveMode.apiValue,
        },
      );

      if (!mounted) return;
      Navigator.of(context).pop(
        CoverLetterRewriteResult(
          rewrittenText: res['rewrittenText'] as String?,
          rewrittenLetter: res['letter'] is Map<String, dynamic>
              ? res['letter'] as Map<String, dynamic>
              : null,
        ),
      );
    } catch (_) {
      if (mounted) {
        CustomSnackBar.showError(context, l10n.errorGeneric);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final viewInsets = MediaQuery.viewInsetsOf(context);

    return Padding(
      padding: EdgeInsets.fromLTRB(24, 14, 24, 24 + viewInsets.bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 44,
              height: 4,
              decoration: BoxDecoration(
                color: CleverColors.borderSubtle,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 18),
          Text(l10n.coverLetterRewriteTitle, style: CleverTypography.h4),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _PresetPill(
                label: l10n.coverLetterRewriteConcise,
                selected: _mode == CoverLetterRewriteMode.moreConcise,
                onTap: () =>
                    setState(() => _mode = CoverLetterRewriteMode.moreConcise),
              ),
              _PresetPill(
                label: l10n.coverLetterRewriteFormal,
                selected: _mode == CoverLetterRewriteMode.moreFormal,
                onTap: () =>
                    setState(() => _mode = CoverLetterRewriteMode.moreFormal),
              ),
              _PresetPill(
                label: l10n.coverLetterRewriteConfident,
                selected: _mode == CoverLetterRewriteMode.moreConfident,
                onTap: () => setState(
                  () => _mode = CoverLetterRewriteMode.moreConfident,
                ),
              ),
              _PresetPill(
                label: l10n.coverLetterRewriteWarm,
                selected: _mode == CoverLetterRewriteMode.warmer,
                onTap: () =>
                    setState(() => _mode = CoverLetterRewriteMode.warmer),
              ),
            ],
          ),
          const SizedBox(height: 16),
          CleverTextField(
            controller: _customController,
            hintText: l10n.coverLetterRewriteCustomHint,
            surface: CleverFieldSurface.raised,
            maxLines: 2,
          ),
          const SizedBox(height: 18),
          CleverButton(
            label: l10n.coverLetterRewriteApply,
            busy: _busy,
            onTap: _apply,
          ),
        ],
      ),
    );
  }
}

class _PresetPill extends StatelessWidget {
  const _PresetPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return TapFeedback.scale(
      child: GestureDetector(
        onTap: () {
          CleverFeedback.selection();
          onTap();
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: selected
                ? CleverColors.surfaceInverse
                : CleverColors.surfaceRaised,
            borderRadius: BorderRadius.circular(99),
            border: Border.all(
              color: selected
                  ? CleverColors.surfaceInverse
                  : CleverColors.borderSubtle,
            ),
          ),
          child: Text(
            label,
            style: CleverTypography.label.copyWith(
              color: selected
                  ? CleverColors.textOnDark
                  : CleverColors.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}
