import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/services/review_service.dart';
import '../../../core/services/tutorial_service.dart';
import '../../../core/theme/clever/clever_colors.dart';
import '../../../core/theme/clever/clever_dimensions.dart';
import '../providers/paywall_provider.dart';
import '../providers/review_check_provider.dart';
import '../../paywall/widgets/export_pro_prompt_dialog.dart';
import '../../dashboard/providers/dashboard_tutorial_provider.dart';
import '../../../core/services/analytics_service.dart';
import '../../onboarding/providers/onboarding_auth_capture_provider.dart';

import '../widgets/home_hero.dart';
import '../widgets/first_pdf_feedback_card.dart';
import '../widgets/quick_action_pills.dart';
import '../widgets/recent_pdfs_section.dart';
import '../../auth/providers/auth_state_provider.dart';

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
    // HomePage lives inside a StatefulShellBranch whose ModalRoute stays
    // current even when full-screen routes are pushed onto _rootNavigatorKey.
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
      debugPrint('[HomePage] Triggering NavTutorial for the FIRST TIME');
      AnalyticsService().trackTutorialViewed('draft_master');
      await TutorialService().markNavTutorialAsShown();
      ref.read(navigationTutorialPendingProvider.notifier).state = true;
    }
  }

  @override
  Widget build(BuildContext context) {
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

    // Vertical composition, fixed-fraction anchoring: the navy hero ends
    // where the cream sheet begins; the quick-action pills straddle the
    // boundary (27 px of a 53 px pill sits in the hero), per the Figma frame
    // (hero 380 of 874 ≈ 0.435).
    return LayoutBuilder(
      builder: (context, constraints) {
        final heroHeight = math.max(340.0, constraints.maxHeight * 0.435);

        return Scaffold(
          backgroundColor: CleverColors.surfaceInverse,
          body: SingleChildScrollView(
            child: Stack(
              children: [
                HomeHero(height: heroHeight, bottomBleed: CleverRadius.card),
                Padding(
                  padding: EdgeInsets.only(top: heroHeight),
                  child: Container(
                    width: double.infinity,
                    decoration: const BoxDecoration(
                      color: CleverColors.textOnInverse,
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(CleverRadius.card),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // 26 px clears the lower half of the straddling pills
                        // (53 - 27) plus 13 px gap before RecentPdfsSection.
                        const SizedBox(height: 39),
                        if (showFeedback)
                          FirstPdfFeedbackCard(
                            key: ValueKey(feedback.attemptId),
                            attemptId: feedback.attemptId,
                            onResolved: () {
                              ref
                                      .read(firstPdfFeedbackProvider.notifier)
                                      .state =
                                  null;
                            },
                          ),
                        const RecentPdfsSection(),
                        // Floating nav + FAB clearance.
                        const SizedBox(height: 120 + CleverSpacing.space24),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  top: heroHeight - 27,
                  left: 0,
                  right: 0,
                  child: const QuickActionPills(),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
