import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../common/widgets/clever/clever_button.dart';
import '../../common/widgets/clever/clever_mascot.dart';
import '../../common/widgets/clever/clever_nav_action_bar.dart';
import '../../common/widgets/clever/clever_option_tile.dart';
import '../../common/widgets/clever/clever_progress_bar.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/services/analytics_service.dart';
import '../../../core/theme/clever/clever_colors.dart';
import '../../../core/theme/clever/clever_dimensions.dart';
import '../../../core/theme/clever/clever_motion.dart';
import '../../../core/theme/clever/clever_typography.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../legal/data/clever_legal_doc.dart';
import '../providers/clever_welcome_provider.dart';
import '../widgets/clever_welcome/clever_application_slider.dart';
import '../widgets/clever_welcome/clever_budget_picker.dart';

const _budgetLabels = ['Rp0 - 20.000', 'Rp30.000', 'Rp50.000', 'Rp100.000+'];

class CleverWelcomeQuestionnairePage extends ConsumerStatefulWidget {
  const CleverWelcomeQuestionnairePage({super.key, this.onCompleted});

  final VoidCallback? onCompleted;

  @override
  ConsumerState<CleverWelcomeQuestionnairePage> createState() =>
      _CleverWelcomeQuestionnairePageState();
}

class _CleverWelcomeQuestionnairePageState
    extends ConsumerState<CleverWelcomeQuestionnairePage> {
  final _seenSteps = <CleverWelcomeStep>{};
  bool _completed = false;

  void _recordStep(CleverWelcomeStep step) {
    if (!_seenSteps.add(step)) return;
    AnalyticsService().trackGrowth('welcome_step_viewed', {'step': step.name});
  }

  void _complete({required bool skipped}) {
    if (_completed) return;
    _completed = true;
    final source = ref.read(cleverWelcomeProvider).discoverySource;
    AnalyticsService().trackGrowth('discovery_resolved', {
      'outcome': skipped ? 'skipped' : 'answered',
      if (!skipped && source != null) 'discovery_source': source.name,
    });
    AnalyticsService().trackGrowth('welcome_completed');
    widget.onCompleted?.call();
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _recordStep(ref.read(cleverWelcomeProvider).currentStep);
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(cleverWelcomeProvider);
    final notifier = ref.read(cleverWelcomeProvider.notifier);
    final l10n = AppLocalizations.of(context)!;

    ref.listen(
      cleverWelcomeProvider.select((state) => state.currentStep),
      (_, step) => _recordStep(step),
    );

    return PopScope(
      canPop: state.step == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && state.step > 0) {
          notifier.back();
        }
      },
      child: Scaffold(
        backgroundColor: CleverColors.bgCanvas,
        body: SafeArea(
          child: Stack(
            children: [
              const Positioned.fill(child: _GlowBlobs()),
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 32),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 21),
                    child: CleverProgressBar(
                      index: state.step + 1,
                      total: CleverWelcomeState.stepCount + 1,
                    ),
                  ),
                  Expanded(
                    child: AnimatedSwitcher(
                      duration: CleverMotion.transition,
                      switchInCurve: CleverMotion.transitionCurve,
                      child: _StepBody(
                        key: ValueKey(state.step),
                        step: state.step,
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: _BottomNav(
                      state: state,
                      notifier: notifier,
                      onCompleted: _complete,
                      l10n: l10n,
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Soft radial glows present on every staging welcome frame: top-right and
/// bottom-left, 334×336, royal-blue fading into the canvas.
class _GlowBlobs extends StatelessWidget {
  const _GlowBlobs();

  @override
  Widget build(BuildContext context) {
    final blob = BoxDecoration(
      gradient: RadialGradient(
        colors: [
          CleverColors.bgOnboarding.withValues(alpha: 0.4),
          CleverColors.bgCanvas.withValues(alpha: 0.27),
        ],
      ),
    );

    return IgnorePointer(
      child: Stack(
        children: [
          Positioned(
            top: -70,
            right: -70,
            child: Container(width: 334, height: 336, decoration: blob),
          ),
          Positioned(
            bottom: -70,
            left: -70,
            child: Container(width: 334, height: 336, decoration: blob),
          ),
        ],
      ),
    );
  }
}

class _StepBody extends ConsumerWidget {
  const _StepBody({super.key, required this.step});

  final int step;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(cleverWelcomeProvider);
    final notifier = ref.read(cleverWelcomeProvider.notifier);
    final l10n = AppLocalizations.of(context)!;

    return switch (step) {
      0 => _QuestionStep(
        title: l10n.cleverWelcomePersonaTitle,
        isHero: true,
        child: Column(
          children: [
            _option(
              l10n.cleverPersonaStudent,
              state.persona == CleverPersona.student,
              () => notifier.selectPersona(CleverPersona.student),
            ),
            _option(
              l10n.cleverPersonaJobSeeker,
              state.persona == CleverPersona.jobSeeker,
              () => notifier.selectPersona(CleverPersona.jobSeeker),
            ),
            _option(
              l10n.cleverPersonaCareerSwitcher,
              state.persona == CleverPersona.careerSwitcher,
              () => notifier.selectPersona(CleverPersona.careerSwitcher),
            ),
          ],
        ),
      ),
      1 => _QuestionStep(
        title: l10n.cleverWelcomeBudgetTitle,
        child: CleverBudgetPicker(
          values: _budgetLabels,
          selectedIndex: CleverBudget.values.indexOf(
            state.budget ?? CleverBudget.under20k,
          ),
          onSelected: (i) => notifier.selectBudget(CleverBudget.values[i]),
        ),
      ),
      2 => _QuestionStep(
        title: l10n.cleverWelcomeSingleCvTitle,
        child: Column(
          children: [
            _option(
              l10n.cleverYes,
              state.hasSingleCv == true,
              () => notifier.selectSingleCv(true),
              icon: Icons.thumb_up_outlined,
            ),
            _option(
              l10n.cleverNo,
              state.hasSingleCv == false,
              () => notifier.selectSingleCv(false),
              icon: Icons.thumb_down_outlined,
            ),
          ],
        ),
      ),
      3 => _QuestionStep(
        title: l10n.cleverWelcomeAppsTitle,
        child: CleverApplicationSlider(
          value: state.applicationsPerDay,
          min: 10,
          max: 100,
          onChanged: notifier.setApplicationsPerDay,
        ),
      ),
      4 => _QuestionStep(
        title: l10n.cleverWelcomeReasonTitle,
        child: Column(
          children: [
            for (final reason in CleverReason.values)
              _option(
                _reasonLabel(l10n, reason),
                state.reasons.contains(reason),
                () => notifier.toggleReason(reason),
              ),
          ],
        ),
      ),
      5 => _SocialProofStep(headline: l10n.cleverWelcomeSocialProofTitle),
      6 => _ConsentStep(state: state, notifier: notifier),
      _ => _DiscoveryStep(state: state, notifier: notifier),
    };
  }

  String _reasonLabel(AppLocalizations l10n, CleverReason reason) =>
      switch (reason) {
        CleverReason.companyResearch => l10n.cleverReasonCompanyResearch,
        CleverReason.repromptAi => l10n.cleverReasonRepromptAi,
        CleverReason.manualTemplate => l10n.cleverReasonManualTemplate,
        CleverReason.repeatedForms => l10n.cleverReasonRepeatedForms,
      };

  Widget _option(
    String label,
    bool selected,
    VoidCallback onTap, {
    IconData? icon,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: CleverOptionTile(
        label: label,
        selected: selected,
        trailingIcon: icon,
        onTap: onTap,
      ),
    );
  }
}

class _DiscoveryStep extends StatelessWidget {
  const _DiscoveryStep({required this.state, required this.notifier});

  final CleverWelcomeState state;
  final CleverWelcomeNotifier notifier;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(32, 30, 32, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.cleverDiscoveryTitle,
            style: CleverTypography.h2.copyWith(
              color: CleverColors.textPrimary,
            ),
          ),
          const SizedBox(height: 22),
          for (final source in CleverDiscoverySource.values)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: CleverOptionTile(
                compact: true,
                label: switch (source) {
                  CleverDiscoverySource.tiktok => 'TikTok',
                  CleverDiscoverySource.instagram => 'Instagram',
                  CleverDiscoverySource.youtube => 'YouTube',
                  CleverDiscoverySource.linkedin => 'LinkedIn',
                  CleverDiscoverySource.googleSearch =>
                    l10n.cleverDiscoveryGoogle,
                  CleverDiscoverySource.appStore => l10n.cleverDiscoveryStore,
                  CleverDiscoverySource.wordOfMouth =>
                    l10n.cleverDiscoveryFriend,
                  CleverDiscoverySource.other => l10n.other,
                },
                selected: state.discoverySource == source,
                trailingIcon: state.discoverySource == source
                    ? Icons.check_circle_rounded
                    : Icons.radio_button_unchecked_rounded,
                onTap: () => notifier.selectDiscoverySource(source),
              ),
            ),
        ],
      ),
    );
  }
}

class _QuestionStep extends StatelessWidget {
  const _QuestionStep({
    required this.title,
    required this.child,
    this.isHero = false,
  });

  final String title;
  final Widget child;
  final bool isHero;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: isHero ? 72 : 104),
            Text(
              title,
              style: isHero
                  ? CleverTypography.h1.copyWith(
                      color: CleverColors.textPrimary,
                    )
                  : CleverTypography.h4.copyWith(
                      color: CleverColors.textPrimary,
                    ),
            ),
            const Spacer(flex: 2),
            child,
            const Spacer(flex: 3),
          ],
        ),
      ),
    );
  }
}

class _SocialProofStep extends StatelessWidget {
  const _SocialProofStep({required this.headline});

  final String headline;

  @override
  Widget build(BuildContext context) {
    final marker = '100';
    final markerIndex = headline.indexOf(marker);
    final baseStyle = CleverTypography.h1.copyWith(
      color: CleverColors.textPrimary,
    );

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 26),
        child: markerIndex < 0
            ? Text(headline, style: baseStyle, textAlign: TextAlign.center)
            : Text.rich(
                TextSpan(
                  text: headline.substring(0, markerIndex),
                  children: [
                    TextSpan(
                      text: marker,
                      style: CleverTypography.h1.copyWith(
                        color: CleverColors.textAccent,
                      ),
                    ),
                    TextSpan(
                      text: headline.substring(markerIndex + marker.length),
                    ),
                  ],
                  style: baseStyle,
                ),
                textAlign: TextAlign.center,
              ),
      ),
    );
  }
}

class _ConsentStep extends StatelessWidget {
  const _ConsentStep({required this.state, required this.notifier});

  final CleverWelcomeState state;
  final CleverWelcomeNotifier notifier;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 36),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 40),
          child: Text(
            l10n.cleverWelcomeThanksTitle,
            textAlign: TextAlign.center,
            style: CleverTypography.h1.copyWith(
              color: CleverColors.textPrimary,
            ),
          ),
        ),
        const SizedBox(height: 24),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 40),
          child: Text(
            l10n.cleverWelcomePrivacyNote,
            textAlign: TextAlign.center,
            style: CleverTypography.bodyStrong.copyWith(
              color: CleverColors.textPrimary,
            ),
          ),
        ),
        const SizedBox(height: 24),
        // The mascot fills everything below the text, so the scallops can
        // never collide with the copy at any font scale.
        Expanded(
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              const Positioned(
                left: -67,
                top: 0,
                child: CleverMascot(variant: CleverMascotVariant.welcomeStep7),
              ),
              Positioned(
                left: 16,
                right: 16,
                bottom: 20,
                child: _ConsentRow(
                  checked: state.consented,
                  onChanged: notifier.setConsented,
                  doc: CleverLegalDoc.privacy,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Single centered consent line on the dark mascot with an inline hyperlink
/// for the full legal document; all foreground colors on-dark.
class _ConsentRow extends StatefulWidget {
  const _ConsentRow({
    required this.checked,
    required this.onChanged,
    required this.doc,
  });

  final bool checked;
  final ValueChanged<bool> onChanged;
  final CleverLegalDoc doc;

  @override
  State<_ConsentRow> createState() => _ConsentRowState();
}

class _ConsentRowState extends State<_ConsentRow> {
  late final TapGestureRecognizer _toggleRecognizer;
  late final TapGestureRecognizer _linkRecognizer;

  @override
  void initState() {
    super.initState();
    _toggleRecognizer = TapGestureRecognizer()
      ..onTap = () => widget.onChanged(!widget.checked);
    _linkRecognizer = TapGestureRecognizer()
      ..onTap = () => context.push(AppRoutes.onboardingLegal, extra: widget.doc);
  }

  @override
  void dispose() {
    _toggleRecognizer.dispose();
    _linkRecognizer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Center(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(
            width: 24,
            height: 24,
            child: Checkbox(
              value: widget.checked,
              onChanged: (value) => widget.onChanged(value ?? false),
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              visualDensity: VisualDensity.compact,
              activeColor: CleverColors.bgAction,
              checkColor: CleverColors.textOnDark,
              side: const BorderSide(
                color: CleverColors.textOnDark,
                width: 1.5,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(6),
              ),
            ),
          ),
          const SizedBox(width: CleverSpacing.space8),
          Flexible(
            child: Text.rich(
              TextSpan(
                style: CleverTypography.caption.copyWith(
                  color: CleverColors.textOnDark,
                ),
                children: [
                  TextSpan(
                    text: l10n.cleverConsentPrefix,
                    recognizer: _toggleRecognizer,
                  ),
                  TextSpan(
                    text: l10n.cleverConsentLink,
                    recognizer: _linkRecognizer,
                    style: CleverTypography.labelWeight(FontWeight.w600)
                        .copyWith(
                          fontSize: 12,
                          height: 16 / 12,
                          color: CleverColors.textOnDark,
                          decoration: TextDecoration.underline,
                          decorationColor: CleverColors.textOnDark,
                          decorationThickness: 1.5,
                        ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BottomNav extends StatelessWidget {
  const _BottomNav({
    required this.state,
    required this.notifier,
    required this.onCompleted,
    required this.l10n,
  });

  final CleverWelcomeState state;
  final CleverWelcomeNotifier notifier;
  final void Function({required bool skipped}) onCompleted;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final enabled = state.canContinue;

    if (state.step == 0) {
      return CleverButton(
        label: l10n.next,
        onTap: enabled ? notifier.next : null,
      );
    }

    final isFinalStep = state.step == CleverWelcomeState.stepCount - 1;
    return CleverNavActionBar(
      backLabel: l10n.back,
      nextLabel: isFinalStep ? l10n.next : null,
      secondaryAction: isFinalStep
          ? TextButton(
              onPressed: enabled ? () => onCompleted(skipped: true) : null,
              child: Text(
                l10n.cleverSkip,
                style: CleverTypography.bodyStrong.copyWith(
                  color: CleverColors.textPrimary,
                ),
              ),
            )
          : null,
      tone: state.currentStep == CleverWelcomeStep.agreement
          ? CleverNavTone.cream
          : CleverNavTone.midnight,
      onBack: notifier.back,
      onNext: !enabled || (isFinalStep && state.discoverySource == null)
          ? null
          : isFinalStep
          ? () => onCompleted(skipped: false)
          : notifier.next,
    );
  }
}
