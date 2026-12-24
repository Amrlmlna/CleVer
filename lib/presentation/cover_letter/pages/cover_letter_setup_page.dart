import 'dart:async';

import 'package:clever/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_micro_interactions/flutter_micro_interactions.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:uuid/uuid.dart';

import '../../../core/providers/locale_provider.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/services/analytics_service.dart';
import '../../../core/services/feedback_service.dart';
import '../../../core/theme/clever/clever_colors.dart';
import '../../../core/theme/clever/clever_motion.dart';
import '../../../core/theme/clever/clever_typography.dart';
import '../../../core/utils/custom_snackbar.dart';
import '../../../data/datasources/remote_cv_datasource.dart';
import '../../../domain/entities/cover_letter.dart';
import '../../../domain/entities/user_profile.dart';
import '../../common/widgets/clever/clever_atmospheric_card.dart';
import '../../common/widgets/clever/clever_button.dart';
import '../../common/widgets/clever/clever_loading_screen.dart';
import '../../common/widgets/clever/clever_text_field.dart';
import '../../common/widgets/clever_page_scaffold.dart';
import '../../drafts/providers/workspace_provider.dart';
import '../../drafts/widgets/workspace_pdf_row.dart';
import '../../profile/providers/profile_provider.dart';
import '../providers/cover_letter_provider.dart';
import '../widgets/cover_letter_folder_picker_sheet.dart';

class CoverLetterSetupArgs {
  const CoverLetterSetupArgs({this.folderKey});
  final String? folderKey;
}

class CoverLetterSetupPage extends ConsumerStatefulWidget {
  const CoverLetterSetupPage({super.key, this.args});

  final CoverLetterSetupArgs? args;

  @override
  ConsumerState<CoverLetterSetupPage> createState() =>
      _CoverLetterSetupPageState();
}

class _CoverLetterSetupPageState extends ConsumerState<CoverLetterSetupPage> {
  final _jobTitleController = TextEditingController();
  final _companyController = TextEditingController();
  final _recipientController = TextEditingController();
  final _noteController = TextEditingController();

  String? _selectedFolderKey;
  String? _sourceDraftId;
  String? _tailoredCvSummary;
  String _templateId = 'ats';
  CoverLetterTone _tone = CoverLetterTone.professional;
  CoverLetterLength _length = CoverLetterLength.standard;
  late String _letterLocale;
  bool _isGenerating = false;

  @override
  void initState() {
    super.initState();
    _letterLocale = ref.read(localeNotifierProvider).languageCode == 'en'
        ? 'en'
        : 'id';
    final initialKey = widget.args?.folderKey;
    if (initialKey != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final folder = ref
            .read(workspaceProvider)
            .folders
            .where((f) => f.key == initialKey)
            .firstOrNull;
        if (folder != null) {
          _applyFolder(folder);
        }
      });
    }
  }

  @override
  void dispose() {
    _jobTitleController.dispose();
    _companyController.dispose();
    _recipientController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _applyFolder(WorkspaceFolder? folder) {
    setState(() {
      if (folder == null) {
        _selectedFolderKey = null;
        _sourceDraftId = null;
        _tailoredCvSummary = null;
        _templateId = 'ats';
        return;
      }
      _selectedFolderKey = folder.key;
      final latestDraft = folder.drafts.firstOrNull;
      _sourceDraftId = latestDraft?.id;
      _tailoredCvSummary = latestDraft?.summary;
      _templateId =
          folder.pdfs.firstOrNull?.templateId ?? latestDraft?.styleId ?? 'ats';
      _jobTitleController.text = folder.title;
      _companyController.text = folder.company ?? '';
    });
  }

  String _stageText(String stage, AppLocalizations l10n) => switch (stage) {
    'analyzing_role' => l10n.coverLetterStageAnalyzing,
    'matching_highlights' => l10n.coverLetterStageMatching,
    'drafting_opening' => l10n.coverLetterStageOpening,
    'writing_body' => l10n.coverLetterStageBody,
    'polishing_tone' => l10n.coverLetterStagePolishing,
    _ => l10n.coverLetterStageWritingFallback(l10n),
  };

  Future<void> _generate() async {
    final l10n = AppLocalizations.of(context)!;
    final jobTitle = _jobTitleController.text.trim();
    if (jobTitle.isEmpty) {
      CustomSnackBar.showError(context, l10n.coverLetterJobTitleHint);
      return;
    }
    if (_isGenerating) return;

    setState(() => _isGenerating = true);
    final stageNotifier = ValueNotifier<String>(l10n.coverLetterStageAnalyzing);
    final navigator = Navigator.of(context, rootNavigator: true);
    var loadingOpen = true;
    var cancelled = false;

    void closeLoadingIfOpen() {
      if (loadingOpen) {
        loadingOpen = false;
        if (navigator.canPop()) navigator.pop();
      }
    }

    unawaited(
      navigator
          .push<void>(
            MaterialPageRoute(
              fullscreenDialog: true,
              builder: (_) => CleverLoadingScreen(
                liveMessage: stageNotifier,
                messages: [
                  l10n.coverLetterStageAnalyzing,
                  l10n.coverLetterStageMatching,
                  l10n.coverLetterStageOpening,
                  l10n.coverLetterStageBody,
                  l10n.coverLetterStagePolishing,
                ],
                showBatal: true,
              ),
            ),
          )
          .whenComplete(() {
            if (loadingOpen) {
              loadingOpen = false;
              cancelled = true;
            }
          }),
    );

    try {
      final profile =
          ref.read(masterProfileProvider) ??
          const UserProfile(fullName: '', email: '');
      final company = _companyController.text.trim();
      final recipient = _recipientController.text.trim();
      final note = _noteController.text.trim();

      final folder = _selectedFolderKey == null
          ? null
          : ref
                .read(workspaceProvider)
                .folders
                .where((f) => f.key == _selectedFolderKey)
                .firstOrNull;
      final jobDescription = folder?.drafts.firstOrNull?.jobDescription;

      final response = await ref
          .read(remoteCoverLetterDataSourceProvider)
          .generateCoverLetter(
            masterProfileJson: profile.toJson(),
            jobInputJson: {
              'jobTitle': jobTitle,
              if (company.isNotEmpty) 'company': company,
              if (jobDescription != null && jobDescription.isNotEmpty)
                'jobDescription': jobDescription,
            },
            recipientName: recipient.isNotEmpty ? recipient : null,
            tone: _tone,
            length: _length,
            locale: _letterLocale,
            userNote: note.isNotEmpty ? note : null,
            tailoredCvSummary: _tailoredCvSummary,
            sourceDraftId: _sourceDraftId,
            onStage: (stage) {
              if (mounted && !cancelled) {
                stageNotifier.value = _stageText(stage, l10n);
              }
            },
          );

      if (cancelled) return;

      final now = DateTime.now();
      final letter = CoverLetter(
        id: const Uuid().v4(),
        sourceDraftId: _sourceDraftId,
        jobTitle: jobTitle,
        company: company.isNotEmpty ? company : null,
        recipientName: recipient.isNotEmpty ? recipient : null,
        tone: _tone,
        length: _length,
        locale: _letterLocale,
        templateId: _templateId,
        subject: (response['subject'] ?? '').toString(),
        salutation: (response['salutation'] ?? '').toString(),
        opening: (response['opening'] ?? '').toString(),
        bodyParagraphs: (response['bodyParagraphs'] as List? ?? const [])
            .map((e) => e.toString())
            .where((e) => e.trim().isNotEmpty)
            .toList(),
        closing: (response['closing'] ?? '').toString(),
        signOff: (response['signOff'] ?? '').toString(),
        highlightsUsed: (response['highlightsUsed'] as List? ?? const [])
            .map((e) => e.toString())
            .toList(),
        createdAt: now,
        updatedAt: now,
      );

      await ref.read(coverLettersProvider.notifier).save(letter);
      unawaited(
        AnalyticsService().trackEvent(
          'cover_letter_generated',
          properties: {
            'tone': _tone.apiValue,
            'length': _length.apiValue,
            'locale': _letterLocale,
            'linked_folder': _sourceDraftId != null,
          },
        ),
      );

      if (cancelled) return;
      closeLoadingIfOpen();
      if (!mounted) return;
      context.pushReplacement(AppRoutes.coverLetterEditor, extra: letter);
    } on ApiException catch (e) {
      if (cancelled) return;
      closeLoadingIfOpen();
      if (mounted) {
        CustomSnackBar.showError(context, e.errorMessage);
      }
    } catch (_) {
      if (cancelled) return;
      closeLoadingIfOpen();
      if (mounted) {
        CustomSnackBar.showError(context, l10n.errorGeneric);
      }
    } finally {
      stageNotifier.dispose();
      if (mounted) setState(() => _isGenerating = false);
    }
  }

  Future<void> _openFolderPicker(List<WorkspaceFolder> folders) async {
    final result = await showCoverLetterFolderPickerSheet(
      context,
      folders: folders,
      selectedFolderKey: _selectedFolderKey,
    );
    if (!mounted || result == null) return;
    _applyFolder(result.isManual ? null : result.folder);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final folders = ref.watch(workspaceProvider).folders;
    final selectedFolder = _selectedFolderKey == null
        ? null
        : folders.where((f) => f.key == _selectedFolderKey).firstOrNull;

    return CleverPageScaffold(
      title: l10n.coverLetterTitle,
      showBack: true,
      scrollable: true,
      bottomBar: CleverButton(
        label: l10n.coverLetterGenerateCta,
        busy: _isGenerating,
        onTap: _generate,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.coverLetterSourceLabel,
            style: GoogleFonts.inter(
              fontSize: 13,
              height: 18 / 13,
              fontWeight: FontWeight.w500,
              color: CleverColors.textSecondary,
            ),
          ),
          const SizedBox(height: 6),
          if (selectedFolder != null) ...[
            TapFeedback.scale(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => _openFolderPicker(folders),
                child: CleverAtmosphericCard(
                  borderRadius: 20,
                  skyOpacity: 0.30,
                  goldOpacity: 0.36,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  child: Row(
                    children: [
                      _MiniDocPreview(folder: selectedFolder),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              selectedFolder.title.isEmpty
                                  ? l10n.untitled
                                  : selectedFolder.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.inter(
                                fontSize: 15,
                                height: 20 / 15,
                                fontWeight: FontWeight.w600,
                                color: CleverColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              [
                                if (selectedFolder.company?.trim().isNotEmpty ==
                                    true)
                                  selectedFolder.company!.trim(),
                                '${selectedFolder.pdfs.length} PDF',
                              ].join(' · '),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.inter(
                                fontSize: 12,
                                height: 16 / 12,
                                fontWeight: FontWeight.w400,
                                color: CleverColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Icon(
                        Icons.chevron_right_rounded,
                        size: 20,
                        color: CleverColors.textSecondary,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              l10n.coverLetterSourceHelper,
              style: GoogleFonts.inter(
                fontSize: 12,
                height: 16 / 12,
                fontWeight: FontWeight.w400,
                color: CleverColors.textSecondary,
              ),
            ),
          ] else if (folders.isNotEmpty)
            TapFeedback.scale(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => _openFolderPicker(folders),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  decoration: BoxDecoration(
                    color: CleverColors.surfaceSelected,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.folder_outlined,
                        size: 22,
                        color: CleverColors.textPrimary,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.coverLetterPickFolderAction,
                              style: GoogleFonts.inter(
                                fontSize: 14,
                                height: 20 / 14,
                                fontWeight: FontWeight.w600,
                                color: CleverColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              l10n.coverLetterPickFolderActionSub,
                              style: GoogleFonts.inter(
                                fontSize: 12,
                                height: 16 / 12,
                                fontWeight: FontWeight.w400,
                                color: CleverColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Icon(
                        Icons.chevron_right_rounded,
                        size: 20,
                        color: CleverColors.textSecondary,
                      ),
                    ],
                  ),
                ),
              ),
            )
          else
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: CleverColors.surfaceSelected,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                l10n.coverLetterNoFolders,
                style: CleverTypography.caption.copyWith(
                  color: CleverColors.textSecondary,
                ),
              ),
            ),
          const SizedBox(height: 18),
          Text(l10n.coverLetterJobTitleLabel, style: CleverTypography.label),
          const SizedBox(height: 6),
          CleverTextField(
            controller: _jobTitleController,
            hintText: l10n.coverLetterJobTitleHint,
            surface: CleverFieldSurface.raised,
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: 14),
          Text(l10n.coverLetterCompanyLabel, style: CleverTypography.label),
          const SizedBox(height: 6),
          CleverTextField(
            controller: _companyController,
            hintText: l10n.coverLetterCompanyHint,
            surface: CleverFieldSurface.raised,
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: 14),
          Text(l10n.coverLetterRecipientLabel, style: CleverTypography.label),
          const SizedBox(height: 6),
          CleverTextField(
            controller: _recipientController,
            hintText: l10n.coverLetterRecipientHint,
            surface: CleverFieldSurface.raised,
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: 18),
          Text(l10n.coverLetterToneLabel, style: CleverTypography.label),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _ToneChip(
                label: l10n.coverLetterToneProfessional,
                selected: _tone == CoverLetterTone.professional,
                onTap: () =>
                    setState(() => _tone = CoverLetterTone.professional),
              ),
              _ToneChip(
                label: l10n.coverLetterToneConfident,
                selected: _tone == CoverLetterTone.confident,
                onTap: () => setState(() => _tone = CoverLetterTone.confident),
              ),
              _ToneChip(
                label: l10n.coverLetterToneWarm,
                selected: _tone == CoverLetterTone.warm,
                onTap: () => setState(() => _tone = CoverLetterTone.warm),
              ),
              _ToneChip(
                label: l10n.coverLetterToneConcise,
                selected: _tone == CoverLetterTone.concise,
                onTap: () => setState(() => _tone = CoverLetterTone.concise),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Wrap(
            spacing: 20,
            runSpacing: 14,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.start,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    l10n.coverLetterLengthLabel,
                    style: CleverTypography.label,
                  ),
                  const SizedBox(height: 8),
                  _SegmentedTrack<CoverLetterLength>(
                    value: _length,
                    items: [
                      (CoverLetterLength.short, l10n.coverLetterLengthShort),
                      (
                        CoverLetterLength.standard,
                        l10n.coverLetterLengthStandard,
                      ),
                    ],
                    onChanged: (val) => setState(() => _length = val),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    l10n.coverLetterLanguageLabel,
                    style: CleverTypography.label,
                  ),
                  const SizedBox(height: 8),
                  _SegmentedTrack<String>(
                    value: _letterLocale,
                    items: const [('id', 'ID'), ('en', 'EN')],
                    horizontalPadding: 16,
                    onChanged: (val) => setState(() => _letterLocale = val),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 18),
          Text(l10n.coverLetterNoteLabel, style: CleverTypography.label),
          const SizedBox(height: 6),
          CleverTextField(
            controller: _noteController,
            hintText: l10n.coverLetterNoteHint,
            surface: CleverFieldSurface.raised,
            maxLines: 3,
          ),
        ],
      ),
    );
  }
}

extension on AppLocalizations {
  String coverLetterStageWritingFallback(AppLocalizations l10n) =>
      l10n.coverLetterStageBody;
}

class _MiniDocPreview extends StatelessWidget {
  const _MiniDocPreview({required this.folder});

  final WorkspaceFolder folder;

  @override
  Widget build(BuildContext context) {
    final latestPdf = folder.pdfs.firstOrNull;
    final hasThumb = latestPdf?.thumbnailPath?.isNotEmpty == true;
    return Container(
      width: 34,
      height: 48,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(4),
        boxShadow: [
          BoxShadow(
            color: CleverColors.surfaceInverse.withValues(alpha: 0.12),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: hasThumb
          ? WorkspacePdfThumbnail(pdf: latestPdf!)
          : Padding(
              padding: const EdgeInsets.all(6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final w in [18.0, 22.0, 16.0, 20.0, 14.0])
                    Container(
                      width: w,
                      height: 2,
                      margin: const EdgeInsets.only(bottom: 3.5),
                      decoration: BoxDecoration(
                        color: CleverColors.borderSubtle,
                        borderRadius: BorderRadius.circular(1),
                      ),
                    ),
                ],
              ),
            ),
    );
  }
}

class _ToneChip extends StatelessWidget {
  const _ToneChip({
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
        child: AnimatedContainer(
          duration: CleverMotion.fast,
          curve: CleverMotion.easeOut,
          height: 36,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: selected
                ? CleverColors.surfaceInverse
                : CleverColors.surfaceSelected,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.inter(
                  fontSize: 13,
                  height: 18 / 13,
                  fontWeight: selected ? FontWeight.w500 : FontWeight.w400,
                  color: selected
                      ? CleverColors.textOnInverse
                      : CleverColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SegmentedTrack<T> extends StatelessWidget {
  const _SegmentedTrack({
    required this.value,
    required this.items,
    required this.onChanged,
    this.horizontalPadding = 14,
  });

  final T value;
  final List<(T, String)> items;
  final ValueChanged<T> onChanged;
  final double horizontalPadding;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: CleverColors.surfaceSelected,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final (itemValue, label) in items)
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {
                if (itemValue == value) return;
                CleverFeedback.selection();
                onChanged(itemValue);
              },
              child: AnimatedContainer(
                duration: CleverMotion.fast,
                curve: CleverMotion.easeOut,
                height: 32,
                padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: itemValue == value
                      ? CleverColors.surfaceInverse
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  label,
                  maxLines: 1,
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    height: 18 / 13,
                    fontWeight: itemValue == value
                        ? FontWeight.w600
                        : FontWeight.w500,
                    color: itemValue == value
                        ? CleverColors.textOnInverse
                        : CleverColors.textSecondary,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
