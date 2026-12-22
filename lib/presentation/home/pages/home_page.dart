import 'package:clever/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/services/analytics_service.dart';
import '../../../core/services/review_service.dart';
import '../../../core/services/tutorial_service.dart';
import '../../../core/theme/clever/clever_colors.dart';
import '../../../core/theme/clever/clever_dimensions.dart';
import '../../../core/theme/clever/clever_typography.dart';
import '../../../domain/entities/job_application.dart';
import '../../auth/providers/auth_state_provider.dart';
import '../../common/widgets/notification_bell_button.dart';
import '../../common/widgets/profile_avatar.dart';
import '../../dashboard/providers/dashboard_tutorial_provider.dart';
import '../../drafts/providers/workspace_provider.dart';
import '../../onboarding/providers/onboarding_auth_capture_provider.dart';
import '../../paywall/widgets/export_pro_prompt_dialog.dart';
import '../../paywall/widgets/paywall_visuals.dart';
import '../providers/paywall_provider.dart';
import '../providers/review_check_provider.dart';
import '../widgets/first_pdf_feedback_card.dart';
import '../widgets/home_pulse_card.dart';
import '../widgets/home_studio_cards.dart';
import '../widgets/recent_pdfs_section.dart';

/// Home Screen v3: open luminous Vanilla canvas with subtle Paywall prismatic
/// sky+gold glow, 4th-wall-breaking Studio Cards ("buat cv" + "surat lamaran"),
/// adaptive Job-Hunt Pulse / Import strip, and mixed CV + Cover Letter carousel.
class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final isNewUserFlow = ref.read(onboardingAuthCaptureProvider);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      AnalyticsService().trackHomepageViewed(isNewUserFlow: isNewUserFlow);
      _checkAndShowSequentialPrompts();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _checkAndShowSequentialPrompts();
    }
  }

  bool _isCheckingPrompts = false;
  bool _showFirstPdfFeedback = false;

  bool _canShowPromptsOnHome() {
    if (!mounted) return false;
    if (!(ModalRoute.of(context)?.isCurrent ?? false)) return false;
    final rootNav = Navigator.maybeOf(context, rootNavigator: true);
    if (rootNav != null && rootNav.canPop()) return false;
    final lifecycle = WidgetsBinding.instance.lifecycleState;
    if (lifecycle != null && lifecycle != AppLifecycleState.resumed) {
      return false;
    }
    return true;
  }

  Future<void> _checkAndShowSequentialPrompts() async {
    if (_isCheckingPrompts || !_canShowPromptsOnHome()) return;
    _isCheckingPrompts = true;

    try {
      await consumePendingExportPrompt(
        context,
        ref,
        surface: 'home',
        presentPaywall: ref.read(paywallPresenterProvider),
      );
      if (!mounted) return;

      final reviewSignal = ref.read(reviewCheckProvider);
      if (reviewSignal > 0) {
        ref.read(reviewCheckProvider.notifier).state = 0;
        await _triggerReviewAndTutorials();
        return;
      }
    } finally {
      _isCheckingPrompts = false;
    }
  }

  Future<void> _triggerReviewAndTutorials() async {
    if (!mounted) return;

    await ReviewService().maybeRequestReview();

    if (!mounted) return;
    if (!_showFirstPdfFeedback) {
      setState(() => _showFirstPdfFeedback = true);
    }
    final hasGenerated = await ReviewService().hasGeneratedAtLeastOneCv();
    final hasShown = await TutorialService().hasShownNavTutorial();
    if (hasGenerated && !hasShown && mounted) {
      AnalyticsService().trackTutorialViewed('draft_master');
      await TutorialService().markNavTutorialAsShown();
      ref.read(navigationTutorialPendingProvider.notifier).state = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final displayName = ref.watch(userDisplayNameProvider);
    final workspace = ref.watch(workspaceProvider);
    final pendingCount = workspace.folders.fold<int>(
      0,
      (sum, f) =>
          sum +
          f.applications
              .where((a) => a.status == JobApplicationStatus.pending)
              .length,
    );

    final feedback = ref.watch(firstPdfFeedbackProvider);
    final showFeedback =
        _showFirstPdfFeedback &&
        feedback != null &&
        feedback.accountId == ref.watch(authStateProvider).value?.uid;

    final canShowPrompts = _canShowPromptsOnHome();
    if (canShowPrompts &&
        ref.read(pendingExportPromptProvider) != null &&
        !_isCheckingPrompts) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _checkAndShowSequentialPrompts();
      });
    }
    ref.listen(pendingExportPromptProvider, (previous, next) {
      if (next != null && _canShowPromptsOnHome()) {
        _checkAndShowSequentialPrompts();
      }
    });
    ref.listen(reviewCheckProvider, (previous, next) {
      if (next > 0 && _canShowPromptsOnHome()) {
        _checkAndShowSequentialPrompts();
      }
    });

    final statusSubtitle = workspace.folders.isEmpty
        ? l10n.homeStatusReady
        : l10n.homeStatusActive(pendingCount, workspace.folders.length);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: Scaffold(
        backgroundColor: CleverColors.bgCanvas,
        body: Stack(
        fit: StackFit.expand,
        children: [
          // Reused luminous top sky-dome atmosphere (intensity 0 hides bottom paywall wings)
          const PaywallPrismaticBackdrop(intensity: 0),
          SafeArea(
            bottom: false,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 12),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                displayName == null || displayName.isEmpty
                                    ? l10n.homeGreetingFallback
                                    : l10n.homeGreeting(displayName),
                                style: CleverTypography.h2.copyWith(
                                  color: CleverColors.textPrimary,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                statusSubtitle,
                                style: CleverTypography.label.copyWith(
                                  color: CleverColors.textSecondary,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        const NotificationBellButton(
                          color: CleverColors.textPrimary,
                        ),
                        const SizedBox(width: 6),
                        const ProfileAvatar(),
                      ],
                    ),
                  ),
                  const SizedBox(height: 26),
                  const HomeStudioCardsRow(),
                  const SizedBox(height: 16),
                  const HomePulseOrImportCard(),
                  if (showFeedback) ...[
                    const SizedBox(height: 16),
                    FirstPdfFeedbackCard(
                      key: ValueKey(feedback.attemptId),
                      attemptId: feedback.attemptId,
                      onResolved: () {
                        ref.read(firstPdfFeedbackProvider.notifier).state =
                            null;
                      },
                    ),
                  ],
                  const SizedBox(height: 24),
                  const RecentPdfsSection(),
                  // MainWrapperPage's Scaffold(extendBody: true) already puts
                  // the floating navbar + system inset in padding.bottom.
                  SizedBox(
                    height:
                        MediaQuery.paddingOf(context).bottom +
                        CleverSpacing.space16,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    ),
    );
  }
}
