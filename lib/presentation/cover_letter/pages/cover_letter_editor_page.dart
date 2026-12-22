import 'package:clever/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/services/analytics_service.dart';
import '../../../core/theme/clever/clever_colors.dart';
import '../../../core/theme/clever/clever_typography.dart';
import '../../../core/utils/custom_snackbar.dart';
import '../../../domain/entities/cover_letter.dart';
import '../../common/widgets/clever/clever_button.dart';
import '../../common/widgets/clever/clever_confirm_sheet.dart';
import '../../common/widgets/clever/clever_rewrite_trigger.dart';
import '../../common/widgets/clever/clever_text_field.dart';
import '../../common/widgets/clever_page_scaffold.dart';
import '../../profile/providers/profile_provider.dart';
import '../providers/cover_letter_provider.dart';
import '../widgets/cover_letter_rewrite_sheet.dart';

class CoverLetterEditorPage extends ConsumerStatefulWidget {
  const CoverLetterEditorPage({super.key, required this.letter});

  final CoverLetter letter;

  @override
  ConsumerState<CoverLetterEditorPage> createState() =>
      _CoverLetterEditorPageState();
}

class _CoverLetterEditorPageState extends ConsumerState<CoverLetterEditorPage> {
  late CoverLetter _letter;
  late final TextEditingController _subjectController;
  late final TextEditingController _salutationController;
  late final TextEditingController _openingController;
  late final TextEditingController _bodyController;
  late final TextEditingController _closingController;
  late final TextEditingController _signOffController;

  @override
  void initState() {
    super.initState();
    _letter = widget.letter;
    _subjectController = TextEditingController(text: _letter.subject);
    _salutationController = TextEditingController(text: _letter.salutation);
    _openingController = TextEditingController(text: _letter.opening);
    _bodyController = TextEditingController(
      text: _letter.bodyParagraphs.join('\n\n'),
    );
    _closingController = TextEditingController(text: _letter.closing);
    _signOffController = TextEditingController(text: _letter.signOff);
  }

  @override
  void dispose() {
    _subjectController.dispose();
    _salutationController.dispose();
    _openingController.dispose();
    _bodyController.dispose();
    _closingController.dispose();
    _signOffController.dispose();
    super.dispose();
  }

  CoverLetter _collectCurrentLetter() {
    final latest = ref
        .read(coverLettersProvider)
        .valueOrNull
        ?.where((e) => e.id == _letter.id)
        .firstOrNull;
    final base = latest ?? _letter;
    final paragraphs = _bodyController.text
        .split(RegExp(r'\n\s*\n'))
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
    return base.copyWith(
      subject: _subjectController.text.trim(),
      salutation: _salutationController.text.trim(),
      opening: _openingController.text.trim(),
      bodyParagraphs: paragraphs.isEmpty
          ? [_bodyController.text.trim()]
          : paragraphs,
      closing: _closingController.text.trim(),
      signOff: _signOffController.text.trim(),
      updatedAt: DateTime.now(),
    );
  }

  Future<CoverLetter> _persist() async {
    final next = _collectCurrentLetter();
    _letter = next;
    await ref.read(coverLettersProvider.notifier).save(next);
    return next;
  }

  Future<void> _rewriteSection(
    CoverLetterRewriteSection section,
    TextEditingController? controller,
  ) async {
    final current = _collectCurrentLetter();
    final result = await CoverLetterRewriteSheet.show(
      context,
      section: section,
      locale: current.locale,
      currentText: controller?.text.trim(),
      currentLetter: section == CoverLetterRewriteSection.full ? current : null,
      jobTitle: current.jobTitle,
      company: current.company,
    );
    if (result == null || !mounted) return;

    if (section == CoverLetterRewriteSection.full &&
        result.rewrittenLetter != null) {
      final m = result.rewrittenLetter!;
      setState(() {
        _subjectController.text = (m['subject'] ?? _subjectController.text)
            .toString();
        _salutationController.text =
            (m['salutation'] ?? _salutationController.text).toString();
        _openingController.text = (m['opening'] ?? _openingController.text)
            .toString();
        final bodyList = (m['bodyParagraphs'] as List? ?? const [])
            .map((e) => e.toString())
            .where((e) => e.trim().isNotEmpty)
            .toList();
        if (bodyList.isNotEmpty) {
          _bodyController.text = bodyList.join('\n\n');
        }
        _closingController.text = (m['closing'] ?? _closingController.text)
            .toString();
        _signOffController.text = (m['signOff'] ?? _signOffController.text)
            .toString();
      });
    } else if (controller != null &&
        result.rewrittenText != null &&
        result.rewrittenText!.trim().isNotEmpty) {
      setState(() => controller.text = result.rewrittenText!.trim());
    }
    await _persist();
  }

  Future<void> _copyText() async {
    final l10n = AppLocalizations.of(context)!;
    final current = await _persist();
    final senderName = ref.read(masterProfileProvider)?.fullName;
    await Clipboard.setData(
      ClipboardData(text: current.toPlainText(senderName: senderName)),
    );
    AnalyticsService().trackEvent(
      'cover_letter_copied',
      properties: {'surface': 'editor'},
    );
    if (mounted) {
      CustomSnackBar.showSuccess(context, l10n.coverLetterCopied);
    }
  }

  Future<void> _deleteLetter() async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await CleverConfirmSheet.show(
      context,
      title: l10n.coverLetterDeleteConfirmTitle,
      message: l10n.coverLetterDeleteConfirmMessage,
      confirmLabel: l10n.delete,
    );
    if (confirmed != true || !mounted) return;
    await ref.read(coverLettersProvider.notifier).delete(_letter.id);
    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final words = _collectCurrentLetter().wordCount;

    return CleverPageScaffold(
      title: l10n.coverLetterEditorTitle,
      showBack: true,
      scrollable: true,
      headerTrailing: IconButton(
        onPressed: _deleteLetter,
        icon: const Icon(
          Icons.delete_outline_rounded,
          color: CleverColors.textOnDark,
        ),
      ),
      bottomBar: Row(
        children: [
          Expanded(
            child: CleverButton(
              label: l10n.coverLetterCopyText,
              style: CleverButtonStyle.canvas,
              onTap: _copyText,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            flex: 2,
            child: CleverButton(
              label: l10n.coverLetterPreviewCta,
              onTap: () async {
                final saved = await _persist();
                if (!context.mounted) return;
                context.push(AppRoutes.coverLetterPreview, extra: saved);
              },
            ),
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Top context & full-letter rewrite strip
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: CleverColors.surfaceRaised,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: CleverColors.borderSubtle),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _letter.jobTitle,
                        style: CleverTypography.bodyStrong,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        [
                          if (_letter.company?.isNotEmpty == true)
                            _letter.company!,
                          l10n.coverLetterWordsCount(words),
                        ].join(' · '),
                        style: CleverTypography.caption.copyWith(
                          color: CleverColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                CleverRewriteTrigger(
                  label: l10n.coverLetterRewrite,
                  onTap: () =>
                      _rewriteSection(CoverLetterRewriteSection.full, null),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text(l10n.coverLetterSubjectLabel, style: CleverTypography.label),
          const SizedBox(height: 8),
          CleverTextField(
            controller: _subjectController,
            hintText: l10n.coverLetterSubjectLabel,
            surface: CleverFieldSurface.raised,
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 16),
          Text(l10n.coverLetterSalutationLabel, style: CleverTypography.label),
          const SizedBox(height: 8),
          CleverTextField(
            controller: _salutationController,
            hintText: l10n.coverLetterSalutationLabel,
            surface: CleverFieldSurface.raised,
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 16),
          _SectionLabelRow(
            label: l10n.coverLetterOpeningLabel,
            rewriteLabel: l10n.coverLetterRewrite,
            onRewrite: () => _rewriteSection(
              CoverLetterRewriteSection.opening,
              _openingController,
            ),
          ),
          const SizedBox(height: 8),
          CleverTextField(
            controller: _openingController,
            hintText: l10n.coverLetterOpeningLabel,
            surface: CleverFieldSurface.raised,
            maxLines: 4,
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 16),
          _SectionLabelRow(
            label: l10n.coverLetterBodyLabel,
            rewriteLabel: l10n.coverLetterRewrite,
            onRewrite: () => _rewriteSection(
              CoverLetterRewriteSection.body,
              _bodyController,
            ),
          ),
          const SizedBox(height: 8),
          CleverTextField(
            controller: _bodyController,
            hintText: l10n.coverLetterBodyLabel,
            surface: CleverFieldSurface.raised,
            maxLines: 8,
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 16),
          _SectionLabelRow(
            label: l10n.coverLetterClosingLabel,
            rewriteLabel: l10n.coverLetterRewrite,
            onRewrite: () => _rewriteSection(
              CoverLetterRewriteSection.closing,
              _closingController,
            ),
          ),
          const SizedBox(height: 8),
          CleverTextField(
            controller: _closingController,
            hintText: l10n.coverLetterClosingLabel,
            surface: CleverFieldSurface.raised,
            maxLines: 3,
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 16),
          Text(l10n.coverLetterSignOffLabel, style: CleverTypography.label),
          const SizedBox(height: 8),
          CleverTextField(
            controller: _signOffController,
            hintText: l10n.coverLetterSignOffLabel,
            surface: CleverFieldSurface.raised,
            onChanged: (_) => setState(() {}),
          ),
        ],
      ),
    );
  }
}

class _SectionLabelRow extends StatelessWidget {
  const _SectionLabelRow({
    required this.label,
    required this.rewriteLabel,
    required this.onRewrite,
  });

  final String label;
  final String rewriteLabel;
  final VoidCallback onRewrite;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Text(label, style: CleverTypography.label)),
        CleverRewriteTrigger(label: rewriteLabel, onTap: onRewrite),
      ],
    );
  }
}
