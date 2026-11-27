import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tutorial_coach_mark/tutorial_coach_mark.dart';
import '../../../core/services/tutorial_service.dart';

import '../../../core/utils/custom_snackbar.dart';
import '../../../core/theme/clever/clever_colors.dart';
import '../../../core/theme/clever/clever_typography.dart';
import '../../auth/utils/auth_guard.dart';
import '../providers/job_input_controller.dart';
import '../widgets/job/job_input_content.dart';
import '../../common/widgets/clever/clever_media_sheet.dart';
import 'package:clever/l10n/generated/app_localizations.dart';
import '../../../core/services/analytics_service.dart';
import '../../common/widgets/clever/clever_button.dart';
import '../../common/widgets/clever_page_header.dart';

import '../../../domain/entities/job_input.dart';

/// "Buat CV" entry — the refaced job posting input. Same flow and state as
/// the legacy page (drafts, OCR scan tutorial, validation), in the Clever
/// language: header band with the scan action, fields on the canvas,
/// CleverButton submit.
class JobInputPage extends ConsumerStatefulWidget {
  final JobInput? initialJobInput;
  const JobInputPage({super.key, this.initialJobInput});

  @override
  ConsumerState<JobInputPage> createState() => _JobInputPageState();
}

class _JobInputPageState extends ConsumerState<JobInputPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _companyController = TextEditingController();
  final _descController = TextEditingController();
  final GlobalKey _scanButtonKey = GlobalKey();

  late TutorialCoachMark _tutorialCoachMark;
  Timer? _debounceTimer;

  @override
  void initState() {
    super.initState();
    if (widget.initialJobInput != null) {
      _titleController.text = widget.initialJobInput!.jobTitle;
      _companyController.text = widget.initialJobInput!.company ?? '';
      _descController.text = widget.initialJobInput!.jobDescription ?? '';
    } else {
      _initDrafts();
    }
    _titleController.addListener(_onTextChanged);
    _companyController.addListener(_onTextChanged);
    _descController.addListener(_onTextChanged);

    WidgetsBinding.instance.addPostFrameCallback((_) => _checkTutorial());
  }

  Future<void> _initDrafts() async {
    final drafts = await ref
        .read(jobInputControllerProvider.notifier)
        .loadDrafts();
    if (mounted) {
      if (_titleController.text.isEmpty)
        _titleController.text = drafts['title']!;
      if (_companyController.text.isEmpty)
        _companyController.text = drafts['company']!;
      if (_descController.text.isEmpty)
        _descController.text = drafts['description']!;
    }
  }

  void _onTextChanged() {
    if (_debounceTimer?.isActive ?? false) _debounceTimer!.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 1000), () {
      ref
          .read(jobInputControllerProvider.notifier)
          .saveDrafts(
            title: _titleController.text,
            company: _companyController.text,
            description: _descController.text,
          );
    });
  }

  void _checkTutorial() async {
    final hasShown = await TutorialService().hasShownJobOcr();
    AnalyticsService().trackMomentumStep(
      'job_input',
      properties: {'has_tutorial': !hasShown},
    );

    if (!hasShown && mounted) {
      _initTutorial();
      _tutorialCoachMark.show(context: context);
    }
  }

  void _initTutorial() {
    final l10n = AppLocalizations.of(context)!;
    _tutorialCoachMark = TutorialCoachMark(
      targets: [
        TargetFocus(
          identify: "scan_button",
          keyTarget: _scanButtonKey,
          alignSkip: Alignment.bottomCenter,
          contents: [
            TargetContent(
              align: ContentAlign.bottom,
              builder: (context, controller) => Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.tutorialJobOcrTitle,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      fontSize: 20.0,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    l10n.tutorialJobOcrDesc,
                    style: const TextStyle(color: Colors.white),
                  ),
                  const SizedBox(height: 20),
                  Align(
                    alignment: Alignment.centerRight,
                    child: ElevatedButton(
                      onPressed: () => controller.next(),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: Colors.black,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: Text(l10n.tutorialFinish),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
      onClickTarget: (target) {
        if (target.identify == "scan_button") _showScanDialog();
      },
      colorShadow: Colors.black,
      textSkip: l10n.skipIntro,
      paddingFocus: 10,
      opacityShadow: 0.8,
      onFinish: () => TutorialService().markJobOcrAsShown(),
      onSkip: () {
        TutorialService().markJobOcrAsShown();
        return true;
      },
    );
  }

  void _showScanDialog() {
    final l10n = AppLocalizations.of(context)!;

    showCleverMediaSheet(
      context,
      title: l10n.scanJobPosting,
      subtitle: l10n.jobListScannerHint,
      onPickImage: (source) => ref
          .read(jobInputControllerProvider.notifier)
          .scanJobPosting(
            context: context,
            source: source,
            onFound: (input) {
              _titleController.text = input.jobTitle;
              _companyController.text = input.company ?? '';
              _descController.text = input.jobDescription ?? '';
            },
          ),
      onPickFile: () => ref
          .read(jobInputControllerProvider.notifier)
          .scanJobPostingFromPDF(
            context: context,
            onFound: (input) {
              _titleController.text = input.jobTitle;
              _companyController.text = input.company ?? '';
              _descController.text = input.jobDescription ?? '';
            },
          ),
    );
  }

  Future<void> _handleSubmit() async {
    if (_formKey.currentState!.validate()) {
      if (!AuthGuard.check(context)) return;
      await ref
          .read(jobInputControllerProvider.notifier)
          .submit(
            context: context,
            title: _titleController.text,
            company: _companyController.text,
            description: _descController.text,
          );
    } else {
      CustomSnackBar.showError(
        context,
        AppLocalizations.of(context)!.fillJobTitle,
      );
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _companyController.dispose();
    _descController.dispose();
    _debounceTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: CleverColors.bgCanvas,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CleverPageHeader(
            title: l10n.createCV,
            showBack: true,
            trailing: IconButton(
              key: _scanButtonKey,
              onPressed: _showScanDialog,
              style: IconButton.styleFrom(
                foregroundColor: CleverColors.textOnInverse,
              ),
              icon: const Icon(Icons.document_scanner_rounded, size: 24),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(32, 24, 32, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.whatJobApply,
                          style: CleverTypography.h3.copyWith(
                            color: CleverColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          l10n.aiHelpCreateCV,
                          style: CleverTypography.bodySm.copyWith(
                            color: CleverColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  JobInputContent(
                    formKey: _formKey,
                    titleController: _titleController,
                    companyController: _companyController,
                    descController: _descController,
                  ),
                ],
              ),
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: CleverButton(
                label: l10n.continueToReview,
                busy: ref.watch(jobInputControllerProvider).isLoading,
                onTap: _handleSubmit,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
