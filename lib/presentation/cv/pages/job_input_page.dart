import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tutorial_coach_mark/tutorial_coach_mark.dart';
import '../../../core/services/tutorial_service.dart';

import '../../../core/utils/custom_snackbar.dart';
import '../../../core/theme/clever/clever_colors.dart';
import '../../../core/theme/clever/clever_dimensions.dart';
import '../../../core/theme/clever/clever_typography.dart';
import '../../auth/utils/auth_guard.dart';
import '../../dashboard/widgets/dashboard_tutorial_factory.dart';
import '../providers/job_input_controller.dart';
import '../widgets/job/job_input_content.dart';
import '../../common/widgets/clever/clever_media_sheet.dart';
import 'package:clever/l10n/generated/app_localizations.dart';
import '../../../core/services/analytics_service.dart';
import '../../common/widgets/clever/clever_button.dart';
import '../../common/widgets/clever_page_scaffold.dart';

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

  TutorialCoachMark? _tutorialCoachMark;
  Timer? _debounceTimer;
  Animation<double>? _routeAnimation;
  AnimationStatusListener? _routeAnimationListener;
  Completer<bool>? _routeTransitionCompleter;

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

  Future<bool> _waitForRouteTransition() async {
    final route = ModalRoute.of(context);
    final animation = route?.animation;
    if (animation == null || animation.status == AnimationStatus.completed) {
      return mounted && (route?.isCurrent ?? true);
    }
    if (animation.status == AnimationStatus.dismissed ||
        animation.status == AnimationStatus.reverse) {
      return false;
    }

    final completer = Completer<bool>();
    void onStatus(AnimationStatus status) {
      if (status == AnimationStatus.completed) {
        animation.removeStatusListener(onStatus);
        _routeAnimation = null;
        _routeAnimationListener = null;
        _routeTransitionCompleter = null;
        if (!completer.isCompleted) completer.complete(true);
      } else if (status == AnimationStatus.dismissed ||
          status == AnimationStatus.reverse) {
        animation.removeStatusListener(onStatus);
        _routeAnimation = null;
        _routeAnimationListener = null;
        _routeTransitionCompleter = null;
        if (!completer.isCompleted) completer.complete(false);
      }
    }

    _routeAnimation = animation;
    _routeAnimationListener = onStatus;
    _routeTransitionCompleter = completer;
    animation.addStatusListener(onStatus);

    final completed = await completer.future;
    if (!completed || !mounted) return false;
    await WidgetsBinding.instance.endOfFrame;
    return mounted && (ModalRoute.of(context)?.isCurrent ?? true);
  }

  Future<void> _checkTutorial() async {
    AnalyticsService().trackGrowth('cv_started');
    final hasShown = await TutorialService().hasShownJobOcr();

    if (hasShown || !mounted) return;
    final settled = await _waitForRouteTransition();
    if (!settled || !mounted) return;

    _initTutorial();
    _tutorialCoachMark?.show(context: context);
  }

  void _initTutorial() {
    final l10n = AppLocalizations.of(context)!;
    _tutorialCoachMark = TutorialCoachMark(
      targets: [
        cleverCoachMarkTarget(
          identify: 'scan_button',
          keyTarget: _scanButtonKey,
          contents: [
            TargetContent(
              align: ContentAlign.bottom,
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              builder: (contentContext, controller) => AnchoredCoachMarkBubble(
                targetKey: _scanButtonKey,
                caretDirection: CoachMarkCaretDirection.up,
                title: l10n.tutorialJobOcrTitle,
                description: l10n.tutorialJobOcrDesc,
                stepIndex: 0,
                totalSteps: 1,
                nextLabel: l10n.tutorialFinish,
                onClose: controller.skip,
                onNext: controller.next,
              ),
            ),
          ],
        ),
      ],
      onClickTarget: (target) {
        if (target.identify == 'scan_button') _showScanDialog();
      },
      colorShadow: CleverColors.surfaceInverse,
      opacityShadow: 0.64,
      pulseEnable: false,
      hideSkip: true,
      onFinish: () => TutorialService().markJobOcrAsShown(),
      onSkip: () {
        TutorialService().markJobOcrAsShown();
        return true;
      },
    );
  }

  void _showScanDialog() {
    if (!AuthGuard.check(context)) return;
    final l10n = AppLocalizations.of(context)!;

    showCleverMediaSheet(
      context,
      title: l10n.scanJobPosting,
      subtitle: l10n.jobListScannerHint,
      cameraHint: l10n.jobScanCameraHint,
      galleryHint: l10n.jobScanGalleryHint,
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
    if (_routeAnimation != null && _routeAnimationListener != null) {
      _routeAnimation!.removeStatusListener(_routeAnimationListener!);
    }
    _routeAnimation = null;
    _routeAnimationListener = null;
    if (_routeTransitionCompleter != null &&
        !_routeTransitionCompleter!.isCompleted) {
      _routeTransitionCompleter!.complete(false);
    }
    _routeTransitionCompleter = null;
    if (_tutorialCoachMark?.isShowing ?? false) {
      _tutorialCoachMark!.removeOverlayEntry();
    }
    _titleController.dispose();
    _companyController.dispose();
    _descController.dispose();
    _debounceTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return CleverPageScaffold(
      title: l10n.createCV,
      showBack: true,
      headerTrailing: IconButton(
        key: _scanButtonKey,
        onPressed: _showScanDialog,
        style: IconButton.styleFrom(
          foregroundColor: CleverColors.textOnInverse,
        ),
        icon: const Icon(Icons.document_scanner_rounded, size: 24),
      ),
      scrollable: true,
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      contentPadding: const EdgeInsets.fromLTRB(
        CleverSpacing.space24,
        CleverSpacing.space24,
        CleverSpacing.space24,
        CleverSpacing.space16,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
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
          JobInputContent(
            formKey: _formKey,
            titleController: _titleController,
            companyController: _companyController,
            descController: _descController,
          ),
        ],
      ),
      bottomBarPadding: const EdgeInsets.all(CleverSpacing.space24),
      bottomBar: CleverButton(
        label: l10n.continueToReview,
        busy: ref.watch(jobInputControllerProvider).isLoading,
        onTap: _handleSubmit,
      ),
    );
  }
}
