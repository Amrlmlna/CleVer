import 'package:clever/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_micro_interactions/flutter_micro_interactions.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/services/analytics_service.dart';
import '../../../core/services/feedback_service.dart';
import '../../../core/theme/clever/clever_colors.dart';
import '../../../core/theme/clever/clever_dimensions.dart';
import '../../../core/theme/clever/clever_typography.dart';
import '../../../core/utils/custom_snackbar.dart';
import '../../../domain/entities/cover_letter.dart';
import '../../common/widgets/clever/clever_button.dart';
import '../../common/widgets/clever/clever_confirm_sheet.dart';
import '../../common/widgets/clever/clever_rewrite_trigger.dart';
import '../../common/widgets/clever/clever_text_field.dart';
import '../../common/widgets/clever_page_scaffold.dart';
import '../../profile/providers/profile_provider.dart';
import '../../profile/widgets/profile_entry_sheet.dart';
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
  CoverLetterRewriteSection? _rewritingSection;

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
    final request = await CoverLetterRewriteSheet.show(context);
    if (request == null || !mounted) return;

    final l10n = AppLocalizations.of(context)!;
    final current = _collectCurrentLetter();
    setState(() => _rewritingSection = section);
    try {
      final remote = ref.read(remoteCoverLetterDataSourceProvider);
      final res = await remote.rewriteCoverLetter(
        section: section,
        currentText: controller?.text.trim(),
        currentLetterJson: section == CoverLetterRewriteSection.full
            ? {
                'subject': current.subject,
                'salutation': current.salutation,
                'opening': current.opening,
                'bodyParagraphs': current.bodyParagraphs,
                'closing': current.closing,
                'signOff': current.signOff,
                'highlightsUsed': current.highlightsUsed,
              }
            : null,
        mode: request.mode,
        customInstruction: request.customInstruction,
        locale: current.locale,
        jobTitle: current.jobTitle,
        company: current.company,
      );

      AnalyticsService().trackEvent(
        'cover_letter_rewritten',
        properties: {
          'section': section.apiValue,
          'mode': request.mode.apiValue,
        },
      );

      if (!mounted) return;
      if (section == CoverLetterRewriteSection.full &&
          res['letter'] is Map<String, dynamic>) {
        final m = res['letter'] as Map<String, dynamic>;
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
          res['rewrittenText'] is String &&
          (res['rewrittenText'] as String).trim().isNotEmpty) {
        setState(
          () => controller.text = (res['rewrittenText'] as String).trim(),
        );
      }
      await _persist();
      CleverFeedback.success();
    } catch (_) {
      if (mounted) {
        CustomSnackBar.showError(context, l10n.errorGeneric);
      }
    } finally {
      if (mounted) setState(() => _rewritingSection = null);
    }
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
          Tooltip(
            message: l10n.coverLetterCopyText,
            child: TapFeedback.scale(
              child: GestureDetector(
                onTap: () {
                  CleverFeedback.tap();
                  _copyText();
                },
                child: Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: CleverColors.surfaceRaised,
                    borderRadius: BorderRadius.circular(CleverRadius.button),
                    border: Border.all(color: CleverColors.borderSubtle),
                  ),
                  child: const Icon(
                    Icons.copy_rounded,
                    size: 20,
                    color: CleverColors.textPrimary,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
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
                if (_rewritingSection == CoverLetterRewriteSection.full)
                  CleverRewriteLoading(
                    phrases: [l10n.improving, l10n.rephrasing, l10n.polishing],
                  )
                else
                  CleverRewriteTrigger(
                    label: l10n.rewriteAI,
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
            enabled: _rewritingSection != CoverLetterRewriteSection.full,
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 16),
          Text(l10n.coverLetterSalutationLabel, style: CleverTypography.label),
          const SizedBox(height: 8),
          CleverTextField(
            controller: _salutationController,
            hintText: l10n.coverLetterSalutationLabel,
            surface: CleverFieldSurface.raised,
            enabled: _rewritingSection != CoverLetterRewriteSection.full,
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 16),
          ProfileDescriptionHeader(
            label: l10n.coverLetterOpeningLabel,
            isRewriting: _rewritingSection == CoverLetterRewriteSection.opening,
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
            enabled:
                _rewritingSection != CoverLetterRewriteSection.opening &&
                _rewritingSection != CoverLetterRewriteSection.full,
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 16),
          ProfileDescriptionHeader(
            label: l10n.coverLetterBodyLabel,
            isRewriting: _rewritingSection == CoverLetterRewriteSection.body,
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
            enabled:
                _rewritingSection != CoverLetterRewriteSection.body &&
                _rewritingSection != CoverLetterRewriteSection.full,
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 16),
          ProfileDescriptionHeader(
            label: l10n.coverLetterClosingLabel,
            isRewriting: _rewritingSection == CoverLetterRewriteSection.closing,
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
            enabled:
                _rewritingSection != CoverLetterRewriteSection.closing &&
                _rewritingSection != CoverLetterRewriteSection.full,
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 16),
          Text(l10n.coverLetterSignOffLabel, style: CleverTypography.label),
          const SizedBox(height: 8),
          CleverTextField(
            controller: _signOffController,
            hintText: l10n.coverLetterSignOffLabel,
            surface: CleverFieldSurface.raised,
            enabled: _rewritingSection != CoverLetterRewriteSection.full,
            onChanged: (_) => setState(() {}),
          ),
        ],
      ),
    );
  }
}
