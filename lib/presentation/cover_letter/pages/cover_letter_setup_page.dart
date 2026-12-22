import 'dart:async';

import 'package:clever/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_micro_interactions/flutter_micro_interactions.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';

import '../../../core/providers/locale_provider.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/services/analytics_service.dart';
import '../../../core/services/feedback_service.dart';
import '../../../core/theme/clever/clever_colors.dart';
import '../../../core/theme/clever/clever_typography.dart';
import '../../../core/utils/custom_snackbar.dart';
import '../../../data/datasources/remote_cv_datasource.dart';
import '../../../domain/entities/cover_letter.dart';
import '../../../domain/entities/user_profile.dart';
import '../../common/widgets/clever/clever_button.dart';
import '../../common/widgets/clever/clever_loading_screen.dart';
import '../../common/widgets/clever/clever_text_field.dart';
import '../../common/widgets/clever_page_scaffold.dart';
import '../../drafts/providers/workspace_provider.dart';
import '../../profile/providers/profile_provider.dart';
import '../providers/cover_letter_provider.dart';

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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final folders = ref.watch(workspaceProvider).folders;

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
            l10n.coverLetterSetupSubtitle,
            style: CleverTypography.bodySm.copyWith(
              color: CleverColors.textSecondary,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            l10n.coverLetterPickFolder,
            style: CleverTypography.label.copyWith(
              color: CleverColors.textPrimary,
            ),
          ),
          const SizedBox(height: 10),
          if (folders.isEmpty)
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: CleverColors.surfaceRaised,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: CleverColors.borderSubtle),
              ),
              child: Text(
                l10n.coverLetterNoFolders,
                style: CleverTypography.caption.copyWith(
                  color: CleverColors.textSecondary,
                ),
              ),
            )
          else
            SizedBox(
              height: 44,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: folders.length + 1,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  if (index == 0) {
                    return _SelectChip(
                      label: l10n.coverLetterManualOption,
                      selected: _selectedFolderKey == null,
                      onTap: () => _applyFolder(null),
                    );
                  }
                  final folder = folders[index - 1];
                  final label = [
                    folder.title.isEmpty ? l10n.untitled : folder.title,
                    if (folder.company?.trim().isNotEmpty == true)
                      folder.company!,
                  ].join(' · ');
                  return _SelectChip(
                    label: label,
                    selected: _selectedFolderKey == folder.key,
                    onTap: () => _applyFolder(folder),
                  );
                },
              ),
            ),
          const SizedBox(height: 20),
          Text(l10n.coverLetterJobTitleLabel, style: CleverTypography.label),
          const SizedBox(height: 8),
          CleverTextField(
            controller: _jobTitleController,
            hintText: l10n.coverLetterJobTitleHint,
            surface: CleverFieldSurface.raised,
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: 14),
          Text(l10n.coverLetterCompanyLabel, style: CleverTypography.label),
          const SizedBox(height: 8),
          CleverTextField(
            controller: _companyController,
            hintText: l10n.coverLetterCompanyHint,
            surface: CleverFieldSurface.raised,
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: 14),
          Text(l10n.coverLetterRecipientLabel, style: CleverTypography.label),
          const SizedBox(height: 8),
          CleverTextField(
            controller: _recipientController,
            hintText: l10n.coverLetterRecipientHint,
            surface: CleverFieldSurface.raised,
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: 20),
          Text(l10n.coverLetterToneLabel, style: CleverTypography.label),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _SelectChip(
                label: l10n.coverLetterToneProfessional,
                selected: _tone == CoverLetterTone.professional,
                onTap: () =>
                    setState(() => _tone = CoverLetterTone.professional),
              ),
              _SelectChip(
                label: l10n.coverLetterToneConfident,
                selected: _tone == CoverLetterTone.confident,
                onTap: () => setState(() => _tone = CoverLetterTone.confident),
              ),
              _SelectChip(
                label: l10n.coverLetterToneWarm,
                selected: _tone == CoverLetterTone.warm,
                onTap: () => setState(() => _tone = CoverLetterTone.warm),
              ),
              _SelectChip(
                label: l10n.coverLetterToneConcise,
                selected: _tone == CoverLetterTone.concise,
                onTap: () => setState(() => _tone = CoverLetterTone.concise),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.coverLetterLengthLabel,
                      style: CleverTypography.label,
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: [
                        _SelectChip(
                          label: l10n.coverLetterLengthShort,
                          selected: _length == CoverLetterLength.short,
                          onTap: () =>
                              setState(() => _length = CoverLetterLength.short),
                        ),
                        _SelectChip(
                          label: l10n.coverLetterLengthStandard,
                          selected: _length == CoverLetterLength.standard,
                          onTap: () => setState(
                            () => _length = CoverLetterLength.standard,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.coverLetterLanguageLabel,
                    style: CleverTypography.label,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      _SelectChip(
                        label: 'ID',
                        selected: _letterLocale == 'id',
                        onTap: () => setState(() => _letterLocale = 'id'),
                      ),
                      const SizedBox(width: 6),
                      _SelectChip(
                        label: 'EN',
                        selected: _letterLocale == 'en',
                        onTap: () => setState(() => _letterLocale = 'en'),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 18),
          Text(l10n.coverLetterNoteLabel, style: CleverTypography.label),
          const SizedBox(height: 8),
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

class _SelectChip extends StatelessWidget {
  const _SelectChip({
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
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ),
    );
  }
}
