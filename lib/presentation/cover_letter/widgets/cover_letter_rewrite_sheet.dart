import 'package:clever/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_micro_interactions/flutter_micro_interactions.dart';

import '../../../core/services/feedback_service.dart';
import '../../../core/theme/clever/clever_colors.dart';
import '../../../core/theme/clever/clever_dimensions.dart';
import '../../../core/theme/clever/clever_typography.dart';
import '../../../domain/entities/cover_letter.dart';
import '../../common/widgets/clever/clever_button.dart';
import '../../common/widgets/clever/clever_sheet.dart';
import '../../common/widgets/clever/clever_text_field.dart';

class CoverLetterRewriteRequest {
  const CoverLetterRewriteRequest({
    required this.mode,
    this.customInstruction,
  });

  final CoverLetterRewriteMode mode;
  final String? customInstruction;
}

class CoverLetterRewriteSheet extends StatefulWidget {
  const CoverLetterRewriteSheet({super.key});

  static Future<CoverLetterRewriteRequest?> show(BuildContext context) {
    return showModalBottomSheet<CoverLetterRewriteRequest>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: CleverColors.bgCanvas,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(CleverRadius.sheet),
        ),
      ),
      builder: (_) => const CoverLetterRewriteSheet(),
    );
  }

  @override
  State<CoverLetterRewriteSheet> createState() =>
      _CoverLetterRewriteSheetState();
}

class _CoverLetterRewriteSheetState extends State<CoverLetterRewriteSheet> {
  CoverLetterRewriteMode _mode = CoverLetterRewriteMode.moreConcise;
  final _customController = TextEditingController();

  @override
  void dispose() {
    _customController.dispose();
    super.dispose();
  }

  void _apply() {
    final customText = _customController.text.trim();
    final effectiveMode = customText.isNotEmpty
        ? CoverLetterRewriteMode.custom
        : _mode;
    Navigator.of(context).pop(
      CoverLetterRewriteRequest(
        mode: effectiveMode,
        customInstruction: customText.isNotEmpty ? customText : null,
      ),
    );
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
          CleverSheetHeader(
            handleColor: CleverColors.surfaceInverse,
            onClose: () => Navigator.of(context).pop(),
          ),
          const SizedBox(height: 12),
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
