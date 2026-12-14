import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/services/analytics_service.dart';
import '../../../core/theme/clever/clever_colors.dart';
import '../../../core/theme/clever/clever_dimensions.dart';
import '../../../core/theme/clever/clever_motion.dart';
import '../../../core/theme/clever/clever_typography.dart';
import '../../../core/utils/custom_snackbar.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../common/widgets/clever/clever_button.dart';
import '../../common/widgets/clever/clever_confirm_sheet.dart';
import '../../common/widgets/clever/clever_progress_bar.dart';
import '../../common/widgets/clever/clever_sheet.dart';
import '../providers/onboarding_provider.dart';
import '../providers/clever_welcome_provider.dart';
import '../widgets/clever_panel/clever_header_step.dart';
import '../widgets/clever_panel/clever_ufo_illustration.dart';
import 'onboarding_page.dart';

/// The last welcome screen introduces Career Bank. "Mulai sekarang" slides
/// the input panel up as a bottom sheet over this page; the hero morphs
/// from its intro position to the centered top position.
class CleverCareerBankIntroPage extends ConsumerStatefulWidget {
  const CleverCareerBankIntroPage({super.key});

  @override
  ConsumerState<CleverCareerBankIntroPage> createState() =>
      _CleverCareerBankIntroPageState();
}

class _CleverCareerBankIntroPageState
    extends ConsumerState<CleverCareerBankIntroPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _sheet = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 800),
  );
  late final Animation<double> _sheetAnimation = CurvedAnimation(
    parent: _sheet,
    curve: Curves.fastOutSlowIn,
  );

  bool _sheetOpen = false;

  /// True once the user edits anything while the sheet is open. Prefilled
  /// and restored-draft data do not count — with the draft auto-persisting,
  /// only real edits are worth a confirmation.
  bool _touched = false;

  @override
  void initState() {
    super.initState();
    AnalyticsService().trackGrowth('career_bank_intro_viewed');
    _sheet.addStatusListener(_handleSheetStatus);
  }

  void _handleSheetStatus(AnimationStatus status) {
    final open = status != AnimationStatus.dismissed;
    if (open != _sheetOpen && mounted) {
      setState(() => _sheetOpen = open);
    }
  }

  @override
  void dispose() {
    _sheet.removeStatusListener(_handleSheetStatus);
    _sheet.dispose();
    super.dispose();
  }

  Future<void> _openSheet() async {
    AnalyticsService().trackGrowth('onboarding_panel_opened');
    if (ref.read(onboardingFormProvider).currentPage == 0) {
      AnalyticsService().trackGrowth('onboarding_panel_step_viewed', {
        'step': 'contact',
      });
    }
    setState(() => _touched = false);
    await _sheet.forward();
  }

  /// Close flow: clean exits reverse immediately; a panel the user actually
  /// edited this session asks via the confirmation sheet (save draft /
  /// discard).
  Future<void> _closeSheet() async {
    // Dismiss the keyboard first: the sheet positions against viewInsets, and
    // a closing sheet under an open keyboard would collapse to near-zero
    // height (RenderFlex overflow in the panel steps).
    FocusManager.instance.primaryFocus?.unfocus();
    final l10n = AppLocalizations.of(context)!;
    if (!_touched) {
      await _sheet.reverse();
      return;
    }

    final result = await CleverConfirmSheet.show(
      context,
      title: l10n.cleverConfirmTitle,
      message: l10n.cleverConfirmMessage,
      confirmLabel: l10n.cleverConfirmSave,
      discardLabel: l10n.cleverConfirmDiscard,
    );
    if (!mounted) return;

    if (result == null) return;
    if (result == false) {
      await ref.read(onboardingFormProvider.notifier).discardDraft();
    }
    setState(() => _touched = false);
    await _sheet.reverse();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final currentPage = ref.watch(
      onboardingFormProvider.select((s) => s.currentPage),
    );
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final screenH = MediaQuery.sizeOf(context).height;
    final sheetHeightFraction = currentPage == 6 ? 0.84 : 0.90;

    // Track real edits: only user-driven formData changes count as touching
    // the panel (async draft hydration does not).
    ref.listen<OnboardingState>(onboardingFormProvider, (prev, next) {
      if (prev != null &&
          prev.formData != next.formData &&
          !next.isDraftHydrated) {
        _touched = true;
      }
    });

    return PopScope(
      canPop: !_sheetOpen,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        if (ref.read(onboardingFormProvider).currentPage > 0) {
          ref.read(onboardingFormProvider.notifier).prevPage();
        } else {
          _closeSheet();
        }
      },
      child: Scaffold(
        backgroundColor: CleverColors.bgCanvas,
        resizeToAvoidBottomInset: false,
        body: SafeArea(
          child: Stack(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // The progress bar steps aside as the sheet opens, freeing
                  // the space the hero rises into.
                  AnimatedBuilder(
                    animation: _sheetAnimation,
                    builder: (context, child) {
                      final t = _sheetAnimation.value;
                      return SizedBox(
                        height: 24 + 20 * (1 - t),
                        child: Opacity(opacity: 1 - t, child: child),
                      );
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 21),
                      child: CleverProgressBar(
                        index: CleverWelcomeState.stepCount + 1,
                        total: CleverWelcomeState.stepCount + 1,
                        height: 5,
                        labelStyle: CleverTypography.bodySm,
                      ),
                    ),
                  ),
                  // Hero morphs: intro position (left) -> centered top, same
                  // timing as the sheet slide.
                  AnimatedBuilder(
                    animation: _sheetAnimation,
                    builder: (context, child) {
                      final t = _sheetAnimation.value;
                      return Padding(
                        padding: EdgeInsets.only(top: 20 * (1 - t)),
                        child: Align(
                          alignment: Alignment.lerp(
                            Alignment.topLeft,
                            Alignment.topCenter,
                            t,
                          )!,
                          child: child,
                        ),
                      );
                    },
                    child: const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 21),
                      child: _CareerBankHero(),
                    ),
                  ),
                  const SizedBox(height: CleverSpacing.space8),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 21),
                    child: Text(
                      l10n.cleverIntroTagline,
                      style: CleverTypography.bodyStrong.copyWith(
                        color: CleverColors.textPrimary,
                      ),
                    ),
                  ),
                  const Expanded(
                    child: Center(
                      child: FittedBox(
                        fit: BoxFit.contain,
                        child: SizedBox(
                          width: 402,
                          height: 419,
                          child: CleverUfoIllustration(),
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 40),
                    child: Text(
                      l10n.cleverIntroSupport,
                      textAlign: TextAlign.center,
                      style: CleverTypography.bodySm.copyWith(
                        color: CleverColors.textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(height: CleverSpacing.space24),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 21),
                    child: CleverButton(
                      label: l10n.cleverIntroCta,
                      style: CleverButtonStyle.inverse,
                      height: 58,
                      labelStyle: CleverTypography.h3.copyWith(
                        color: CleverColors.textOnDark,
                      ),
                      onTap: _openSheet,
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
              // The panel sheet. Not rendered while fully closed — a closed
              // sheet under an open keyboard would otherwise lay out as an
              // inverted (negative-height) box and paint a sliver of sheet.
              TweenAnimationBuilder<double>(
                tween: Tween<double>(end: sheetHeightFraction),
                duration: CleverMotion.reduceMotion(context)
                    ? Duration.zero
                    : CleverMotion.transition,
                curve: CleverMotion.easeInOut,
                builder: (context, heightFraction, child) => AnimatedBuilder(
                  animation: _sheetAnimation,
                  child: child,
                  builder: (context, child) {
                    final t = _sheetAnimation.value;
                    if (t == 0) return const SizedBox.shrink();
                    final openHeight = screenH * heightFraction * t;
                    // The keyboard inset can never exceed the sheet's own
                    // height: mid-close under an open keyboard it would invert
                    // the box.
                    final bottom = bottomInset > openHeight
                        ? openHeight
                        : bottomInset;
                    // Closing or dragging under an open keyboard squeezes the
                    // sheet below the panel steps' fixed content (title +
                    // subtitle + nav bar ≈ 222px) — lay it out instead of
                    // overflowing. The keyboard is dismissed on close/drag
                    // start, so this window is at most a frame in production.
                    if (t < 1 && openHeight - bottom < 240) {
                      return const SizedBox.shrink();
                    }
                    return Positioned(
                      left: 0,
                      right: 0,
                      top: screenH - openHeight,
                      bottom: bottom,
                      child: child!,
                    );
                  },
                ),
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onVerticalDragStart: (_) {
                    // Dragging the sheet means leaving the field: drop the
                    // keyboard so the inset cannot shrink the sheet mid-drag.
                    FocusManager.instance.primaryFocus?.unfocus();
                  },
                  onVerticalDragUpdate: (details) {
                    _sheet.value =
                        (_sheet.value -
                                details.primaryDelta! /
                                    (screenH * sheetHeightFraction))
                            .clamp(0.0, 1.0);
                  },
                  onVerticalDragEnd: (details) {
                    final closing =
                        (details.primaryVelocity ?? 0) > 500 ||
                        _sheet.value < 0.5;
                    if (closing) {
                      _closeSheet();
                    } else {
                      _sheet.forward();
                    }
                  },
                  child: Container(
                    decoration: const BoxDecoration(
                      color: CleverColors.surfaceInverse,
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(CleverRadius.sheet),
                      ),
                    ),
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (constraints.maxHeight > 64)
                              GestureDetector(
                                onTap: _closeSheet,
                                child: const Padding(
                                  padding: EdgeInsets.symmetric(vertical: 12),
                                  child: CleverSheetHandle(
                                    color: CleverColors.bgCanvas,
                                  ),
                                ),
                              ),
                            Expanded(
                              child: CleverToastInset(
                                bottomOffset: 92,
                                child: currentPage == 0
                                    ? CleverHeaderStep(
                                        onNext: () => ref
                                            .read(
                                              onboardingFormProvider.notifier,
                                            )
                                            .nextPage(),
                                      )
                                    : OnboardingPage(initialPage: currentPage),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CareerBankHero extends StatelessWidget {
  const _CareerBankHero();

  @override
  Widget build(BuildContext context) {
    return Text(
      'career bank ',
      style: CleverTypography.display.copyWith(color: CleverColors.textPrimary),
    );
  }
}
