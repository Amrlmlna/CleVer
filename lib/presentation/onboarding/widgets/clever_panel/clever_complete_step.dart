import 'package:flutter/material.dart';
import 'package:flutter_micro_interactions/flutter_micro_interactions.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/clever/clever_colors.dart';
import '../../../../core/theme/clever/clever_dimensions.dart';
import '../../../../core/theme/clever/clever_typography.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../common/widgets/clever/clever_nav_action_bar.dart';
import '../../providers/onboarding_provider.dart';

/// Panel page 6 — completion summary: layered Leaf/Forest check emblem,
/// "semua siap!", cohesive summary card with single-line section labels and
/// flush-right count/value pills, plus the exit nav.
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

    final filled = [
      formData.fullName.isNotEmpty,
      formData.experience.isNotEmpty,
      formData.education.isNotEmpty,
      formData.certifications.isNotEmpty,
      formData.skills.isNotEmpty,
    ];
    final completed = filled.where((f) => f).length;
    final allDone = completed == filled.length;

    final rows = [
      (
        label: l10n.personalInfo,
        detail: formData.fullName,
        done: filled[0],
      ),
      (
        label: l10n.experience,
        detail: l10n.cleverCompleteCount(formData.experience.length),
        done: filled[1],
      ),
      (
        label: l10n.education,
        detail: l10n.cleverCompleteCount(formData.education.length),
        done: filled[2],
      ),
      (
        label: l10n.certifications,
        detail: l10n.cleverCompleteCount(formData.certifications.length),
        done: filled[3],
      ),
      (
        label: l10n.skills,
        detail: l10n.cleverCompleteCount(formData.skills.length),
        done: filled[4],
      ),
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 6, 24, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Everything above the footnote + nav bar scrolls so compact viewports
          // never overflow.
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 16),
                  Center(
                    child: Container(
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: CleverColors.surfaceSuccess.withValues(
                          alpha: 0.14,
                        ),
                        border: Border.all(
                          color: CleverColors.surfaceSuccess.withValues(
                            alpha: 0.28,
                          ),
                          width: CleverStrokes.hairline,
                        ),
                      ),
                      child: Center(
                        child: Container(
                          width: 52,
                          height: 52,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: CleverColors.surfaceSuccess,
                          ),
                          child: AnimatedCheck(
                            size: 28,
                            color: CleverColors.textSuccess,
                            showCircle: false,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    l10n.cleverCompleteTitle,
                    textAlign: TextAlign.center,
                    style: CleverTypography.h2.copyWith(
                      color: CleverColors.textOnInverse,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    l10n.cleverCompleteSubtitle,
                    textAlign: TextAlign.center,
                    style: CleverTypography.bodySm.copyWith(
                      color: CleverColors.textOnInverse.withValues(alpha: 0.72),
                    ),
                  ),
                  const SizedBox(height: 22),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          l10n.cleverCompleteSummary,
                          style: GoogleFonts.inter(
                            fontSize: 15,
                            height: 20 / 15,
                            fontWeight: FontWeight.w600,
                            letterSpacing: -0.2,
                            color: CleverColors.textOnInverse,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: allDone
                              ? CleverColors.surfaceSuccess.withValues(
                                  alpha: 0.16,
                                )
                              : CleverColors.bgCanvas.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(CleverRadius.chip),
                          border: Border.all(
                            color: allDone
                                ? CleverColors.surfaceSuccess.withValues(
                                    alpha: 0.35,
                                  )
                                : CleverColors.bgCanvas.withValues(alpha: 0.2),
                            width: CleverStrokes.hairline,
                          ),
                        ),
                        child: Text(
                          l10n.cleverCompleteProgress(completed),
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            height: 16 / 12,
                            fontWeight: FontWeight.w600,
                            color: allDone
                                ? CleverColors.surfaceSuccess
                                : CleverColors.textOnInverse.withValues(
                                    alpha: 0.85,
                                  ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: CleverSpacing.space12),
                  Container(
                    clipBehavior: Clip.antiAlias,
                    decoration: BoxDecoration(
                      color: CleverColors.surfaceOnDark,
                      borderRadius: BorderRadius.circular(CleverRadius.card),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (var i = 0; i < rows.length; i++) ...[
                          StaggeredItem(
                            index: i,
                            child: _SummaryRow(
                              label: rows[i].label,
                              detail: rows[i].detail,
                              done: rows[i].done,
                            ),
                          ),
                          if (i < rows.length - 1)
                            Divider(
                              height: 1,
                              thickness: CleverStrokes.hairline,
                              indent: 52,
                              endIndent: 16,
                              color: CleverColors.borderSubtle.withValues(
                                alpha: 0.55,
                              ),
                            ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text(
              l10n.cleverCompleteFootnote,
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 12,
                height: 17 / 12,
                fontWeight: FontWeight.w400,
                color: CleverColors.textOnInverse.withValues(alpha: 0.62),
              ),
            ),
          ),
          const SizedBox(height: 14),
          CleverNavActionBar(
            tone: CleverNavTone.cream,
            onBack: isSaving
                ? null
                : () => ref.read(onboardingFormProvider.notifier).prevPage(),
            nextLabel: l10n.startNow,
            onNext: () {
              if (!isSaving) onFinish();
            },
          ),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.detail,
    required this.done,
  });

  final String label;
  final String detail;
  final bool done;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      child: Row(
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: done
                  ? CleverColors.surfaceSuccess
                  : CleverColors.surfaceSelected,
            ),
            child: Icon(
              done ? Icons.check_rounded : Icons.remove_rounded,
              size: 15,
              color: done ? CleverColors.textSuccess : CleverColors.textSecondary,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.inter(
                fontSize: 14,
                height: 18 / 14,
                fontWeight: FontWeight.w600,
                letterSpacing: -0.2,
                color: CleverColors.textPrimary,
              ),
            ),
          ),
          const SizedBox(width: 12),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 136),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: done
                    ? CleverColors.bgCanvas
                    : CleverColors.surfaceSelected.withValues(alpha: 0.7),
                borderRadius: BorderRadius.circular(CleverRadius.chip),
              ),
              child: Text(
                detail.isEmpty ? '-' : detail,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.right,
                style: GoogleFonts.inter(
                  fontSize: 12,
                  height: 15 / 12,
                  fontWeight: FontWeight.w500,
                  color: done
                      ? CleverColors.textPrimary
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
