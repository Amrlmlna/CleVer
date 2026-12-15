import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/utils/custom_snackbar.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../providers/onboarding_provider.dart';
import '../providers/onboarding_auth_capture_provider.dart';
import '../../../core/services/analytics_service.dart';

import '../widgets/clever_panel/clever_certification_step.dart';
import '../widgets/clever_panel/clever_education_step.dart';
import '../widgets/clever_panel/clever_skills_step.dart';
import '../widgets/clever_panel/clever_experience_step.dart';
import '../widgets/clever_panel/clever_method_choice_step.dart';
import '../widgets/clever_panel/clever_complete_step.dart';

/// Host for panel pages 1–6, embedded in the intro page's bottom sheet.
/// Page 0 (header) renders outside this widget — the intro swaps it in —
/// so the PageView keeps a placeholder at index 0 to stay aligned with
/// [onboardingFormProvider]'s currentPage indices.
class OnboardingPage extends ConsumerStatefulWidget {
  final int initialPage;

  const OnboardingPage({super.key, this.initialPage = 0});

  @override
  ConsumerState<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends ConsumerState<OnboardingPage> {
  bool _saving = false;
  String _entryMethod = 'unknown';
  late final PageController _pageController = PageController(
    initialPage: widget.initialPage,
  );

  @override
  void initState() {
    super.initState();
    if (widget.initialPage > 0) {
      _recordPanelStep(widget.initialPage);
    }
  }

  void _recordPanelStep(int page) {
    AnalyticsService().trackGrowth('onboarding_panel_step_viewed', {
      'step': switch (page) {
        0 => 'contact',
        1 => 'entry_method',
        2 => 'experience',
        3 => 'education',
        4 => 'certifications',
        5 => 'skills',
        _ => 'final_review',
      },
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _handleImportSuccess(profile) {
    final notifier = ref.read(onboardingFormProvider.notifier);

    notifier.populateFromImport(profile);
    _entryMethod = 'import';
    AnalyticsService().trackGrowth('onboarding_method_used', {
      'method': 'import',
    });
    notifier.skipToFinal();

    if (mounted) {
      CustomSnackBar.showSuccess(
        context,
        AppLocalizations.of(context)!.cvImportedSuccess,
      );
    }
  }

  void _handleManualEntry() {
    _entryMethod = 'manual';
    AnalyticsService().trackGrowth('onboarding_method_selected', {
      'method': 'manual',
    });
    AnalyticsService().trackGrowth('onboarding_method_used', {
      'method': 'manual',
    });
    ref.read(onboardingFormProvider.notifier).nextPage();
  }

  Future<void> _finishOnboarding() async {
    if (_saving) return;
    _saving = true;
    final fields = <String, Object>{
      'save_attempt_id': const Uuid().v4(),
      'method': _entryMethod,
    };
    AnalyticsService().trackGrowth('onboarding_save_started', fields);
    final authCaptureNotifier = ref.read(
      onboardingAuthCaptureProvider.notifier,
    );
    try {
      await ref
          .read(onboardingFormProvider.notifier)
          .submit(
            beforeComplete: () {
              authCaptureNotifier.state = true;
            },
          );
      AnalyticsService().trackGrowth('onboarding_completed', fields);

      if (mounted) {
        context.go(AppRoutes.home);
      }
    } catch (e) {
      _saving = false;
      AnalyticsService().trackGrowth('onboarding_save_failed', fields);
      authCaptureNotifier.state = false;
      if (mounted) {
        CustomSnackBar.showError(context, e.toString());
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentPage = ref.watch(
      onboardingFormProvider.select((s) => s.currentPage),
    );

    void nextPage() {
      ref.read(onboardingFormProvider.notifier).nextPage();
    }

    ref.listen(onboardingFormProvider, (prev, next) {
      if (prev?.currentPage != next.currentPage) {
        _pageController.animateToPage(
          next.currentPage,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
        );
        _recordPanelStep(next.currentPage);
      }
    });

    // Embedded in the Clever panel sheet: the sheet provides the chrome
    // (drag handle, midnight container), so no legacy shell here.
    return PageView(
      controller: _pageController,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        // Index 0: the header step renders OUTSIDE this PageView (intro
        // page swaps it in) — placeholder keeps indices aligned.
        const SizedBox.shrink(),
        CleverMethodChoiceStep(
          onManualEntry: _handleManualEntry,
          onImportSuccess: _handleImportSuccess,
          onBack: () => ref.read(onboardingFormProvider.notifier).prevPage(),
        ),
        CleverExperienceStep(
          onNext: currentPage < 6 ? nextPage : _finishOnboarding,
        ),
        CleverEducationStep(
          onNext: currentPage < 6 ? nextPage : _finishOnboarding,
        ),
        CleverCertificationStep(
          onNext: currentPage < 6 ? nextPage : _finishOnboarding,
        ),
        CleverSkillsStep(
          onNext: currentPage < 6 ? nextPage : _finishOnboarding,
        ),
        CleverCompleteStep(onFinish: _finishOnboarding),
      ],
    );
  }
}
