import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lottie/lottie.dart';

import '../../../../core/theme/clever/clever_colors.dart';
import '../../../../core/theme/clever/clever_dimensions.dart';
import '../../../../core/theme/clever/clever_motion.dart';
import '../../../../core/theme/clever/clever_typography.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../common/widgets/clever/clever_button.dart';
import '../../providers/onboarding_provider.dart';

class CleverCompleteStep extends ConsumerWidget {
  const CleverCompleteStep({super.key, required this.onFinish});

  final VoidCallback onFinish;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final formData = ref.watch(
      onboardingFormProvider.select((s) => s.formData),
    );
    final isSaving = ref.watch(
      onboardingFormProvider.select((s) => s.isSaving),
    );

    final rows = [
      (
        icon: Icons.person_outline_rounded,
        label: l10n.personalInfo,
        value: formData.fullName,
        filled: formData.fullName.trim().isNotEmpty,
      ),
      (
        icon: Icons.work_outline_rounded,
        label: l10n.experience,
        value: l10n.cleverCompleteCount(formData.experience.length),
        filled: formData.experience.isNotEmpty,
      ),
      (
        icon: Icons.school_outlined,
        label: l10n.education,
        value: l10n.cleverCompleteCount(formData.education.length),
        filled: formData.education.isNotEmpty,
      ),
      (
        icon: Icons.workspace_premium_outlined,
        label: l10n.certifications,
        value: l10n.cleverCompleteCount(formData.certifications.length),
        filled: formData.certifications.isNotEmpty,
      ),
      (
        icon: Icons.bolt_outlined,
        label: l10n.skills,
        value: l10n.cleverCompleteCount(formData.skills.length),
        filled: formData.skills.isNotEmpty,
      ),
    ];
    final completed = rows.where((row) => row.filled).length;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            CleverSpacing.space24,
            0,
            CleverSpacing.space24,
            CleverSpacing.space24,
          ),
          child: Column(
            children: [
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) => SingleChildScrollView(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _CompletionHero(l10n: l10n),
                          const SizedBox(height: CleverSpacing.space16),
                          DecoratedBox(
                            decoration: BoxDecoration(
                              color: CleverColors.bgCanvas,
                              borderRadius: BorderRadius.circular(
                                CleverRadius.card,
                              ),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(
                                CleverSpacing.space16,
                                CleverSpacing.space16,
                                CleverSpacing.space16,
                                CleverSpacing.space8,
                              ),
                              child: Column(
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        flex: 2,
                                        child: Semantics(
                                          header: true,
                                          child: Text(
                                            l10n.cleverCompleteSummary,
                                            style: CleverTypography.bodyStrong
                                                .copyWith(
                                                  color:
                                                      CleverColors.textPrimary,
                                                ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(
                                        width: CleverSpacing.space8,
                                      ),
                                      Expanded(
                                        child: Text(
                                          l10n.cleverCompleteProgress(
                                            completed,
                                          ),
                                          textAlign: TextAlign.end,
                                          style: CleverTypography.label
                                              .copyWith(
                                                color:
                                                    CleverColors.textSecondary,
                                              ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: CleverSpacing.space12),
                                  for (final row in rows) ...[
                                    const Divider(
                                      height: CleverStrokes.hairline,
                                      thickness: CleverStrokes.hairline,
                                      color: CleverColors.borderSubtle,
                                    ),
                                    _SummaryRow(
                                      icon: row.icon,
                                      label: row.label,
                                      value: row.value,
                                      filled: row.filled,
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: CleverSpacing.space12),
                          Text(
                            l10n.cleverCompleteFootnote,
                            textAlign: TextAlign.center,
                            style: CleverTypography.caption.copyWith(
                              color: CleverColors.textOnInverse.withValues(
                                alpha: 0.76,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: CleverSpacing.space16),
              Row(
                children: [
                  SizedBox.square(
                    dimension: CleverSizes.actionBar,
                    child: IconButton.outlined(
                      tooltip: l10n.back,
                      onPressed: isSaving
                          ? null
                          : () => ref
                                .read(onboardingFormProvider.notifier)
                                .prevPage(),
                      style: IconButton.styleFrom(
                        foregroundColor: CleverColors.textOnInverse,
                        disabledForegroundColor: CleverColors.textOnInverse
                            .withValues(alpha: 0.38),
                        side: BorderSide(
                          color: CleverColors.textOnInverse.withValues(
                            alpha: 0.25,
                          ),
                        ),
                      ),
                      icon: const Icon(Icons.arrow_back),
                    ),
                  ),
                  const SizedBox(width: CleverSpacing.space12),
                  Expanded(
                    child: CleverButton(
                      label: l10n.startNow,
                      style: CleverButtonStyle.canvas,
                      busy: isSaving,
                      onTap: onFinish,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CompletionHero extends StatelessWidget {
  const _CompletionHero({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          flex: 3,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: CleverSpacing.space8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    l10n.cleverCompleteTitle,
                    style: CleverTypography.h1.copyWith(
                      color: CleverColors.textOnInverse,
                    ),
                  ),
                ),
                const SizedBox(height: CleverSpacing.space8),
                Text(
                  l10n.cleverCompleteSubtitle,
                  style: CleverTypography.bodySm.copyWith(
                    color: CleverColors.textOnInverse.withValues(alpha: 0.82),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: CleverSpacing.space8),
        Flexible(
          flex: 2,
          child: ExcludeSemantics(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  radius: 0.50,
                  colors: [
                    CleverColors.bgOnboarding.withValues(alpha: 0.82),
                    CleverColors.bgOnboarding.withValues(alpha: 0),
                  ],
                ),
              ),
              child: RepaintBoundary(
                child: Lottie.asset(
                  'assets/Lottie/ThumbsUpBirdie.json',
                  width: 132,
                  height: 132,
                  animate: !CleverMotion.reduceMotion(context),
                  filterQuality: FilterQuality.medium,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.filled,
  });

  final IconData icon;
  final String label;
  final String value;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: CleverSpacing.space8),
      child: Row(
        children: [
          Container(
            width: CleverSpacing.space32,
            height: CleverSpacing.space32,
            decoration: BoxDecoration(
              color: filled
                  ? CleverColors.surfaceField
                  : CleverColors.surfaceSelected,
              borderRadius: BorderRadius.circular(CleverRadius.icon),
            ),
            child: Icon(
              icon,
              size: 18,
              color: filled
                  ? CleverColors.textAccent
                  : CleverColors.textSecondary,
            ),
          ),
          const SizedBox(width: CleverSpacing.space8),
          Expanded(
            flex: 3,
            child: Text(
              label,
              maxLines: MediaQuery.textScalerOf(context).scale(14) > 14
                  ? null
                  : 1,
              overflow: TextOverflow.ellipsis,
              style: CleverTypography.labelWeight(
                FontWeight.w600,
              ).copyWith(color: CleverColors.textPrimary),
            ),
          ),
          const SizedBox(width: CleverSpacing.space8),
          Expanded(
            flex: 2,
            child: Text(
              value.isEmpty ? '—' : value,
              textAlign: TextAlign.end,
              style: CleverTypography.label.copyWith(
                color: CleverColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
