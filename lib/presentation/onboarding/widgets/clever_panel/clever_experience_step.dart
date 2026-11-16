import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/clever/clever_colors.dart';
import '../../../../core/theme/clever/clever_dimensions.dart';
import '../../../../core/theme/clever/clever_typography.dart';
import '../../../../core/utils/custom_snackbar.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../common/widgets/clever/clever_confirm_sheet.dart';
import '../../../common/widgets/clever/clever_nav_action_bar.dart';
import '../../../profile/widgets/experience_bottom_sheet.dart';
import '../../../../domain/entities/user_profile.dart';
import '../../providers/onboarding_provider.dart';
import 'clever_list_step_widgets.dart';

/// Panel page 2 — work experience. Empty state per staging (briefcase
/// illustration + "masih kosong nih"); entries added through the existing
/// ExperienceBottomSheet flow. The nav label is dynamic: "lewati" while the
/// list is empty, "lanjut" once there is data.
class CleverExperienceStep extends ConsumerWidget {
  const CleverExperienceStep({super.key, required this.onNext});

  final VoidCallback onNext;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final experiences = ref.watch(
      onboardingFormProvider.select((s) => s.formData.experience),
    );

    return Padding(
      padding: const EdgeInsets.fromLTRB(32, 8, 33, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.experienceTitle,
            style: CleverTypography.h1.copyWith(
              color: CleverColors.textOnInverse,
            ),
          ),
          const SizedBox(height: CleverSpacing.space8),
          Text(
            l10n.cleverExperienceSubtitle,
            style: CleverTypography.body.copyWith(
              color: CleverColors.textOnInverse,
            ),
          ),
          const SizedBox(height: CleverSpacing.space24),
          CleverListHeader(
            onAdd: () => _addExperience(
              context,
              experiences,
              (value) => ref
                  .read(onboardingFormProvider.notifier)
                  .updateExperience(value),
            ),
          ),
          const SizedBox(height: CleverSpacing.space32),
          Expanded(
            child: experiences.isEmpty
                ? CleverListEmptyState(
                    illustration: 'assets/images/EmptyStateImage.svg',
                    prompt: l10n.cleverEmptyExperiencePrompt,
                    onTap: () => _addExperience(
                      context,
                      experiences,
                      (value) => ref
                          .read(onboardingFormProvider.notifier)
                          .updateExperience(value),
                    ),
                  )
                : CleverEntryList(
                    itemCount: experiences.length,
                    rowBuilder: (index) {
                      final exp = experiences[index];
                      return CleverEntryRow(
                        title: exp.jobTitle,
                        subtitle:
                            '${exp.companyName} · ${exp.startDate} – ${exp.endDate ?? l10n.present}',
                        onTap: () => _editExperience(
                          context,
                          ref,
                          experiences,
                          index,
                          exp,
                        ),
                        onLongPress: () =>
                            _deleteExperience(context, ref, experiences, index),
                      );
                    },
                  ),
          ),
          const SizedBox(height: CleverSpacing.space16),
          CleverNavActionBar(
            tone: CleverNavTone.cream,
            onBack: () => ref.read(onboardingFormProvider.notifier).prevPage(),
            nextLabel: experiences.isEmpty ? l10n.cleverSkip : l10n.next,
            onNext: onNext,
          ),
        ],
      ),
    );
  }

  Future<void> _addExperience(
    BuildContext context,
    List<Experience> experiences,
    ValueChanged<List<Experience>> onExperienceChanged,
  ) async {
    final result = await ExperienceBottomSheet.show(context);
    if (result == null || !context.mounted) return;

    // Legacy parity: warn instead of adding an identical entry.
    final isDuplicate = experiences.any(
      (exp) =>
          exp.jobTitle.toLowerCase() == result.jobTitle.toLowerCase() &&
          exp.companyName.toLowerCase() == result.companyName.toLowerCase() &&
          exp.startDate == result.startDate,
    );
    if (isDuplicate) {
      CustomSnackBar.showWarning(
        context,
        AppLocalizations.of(context)!.cvDataExists,
      );
      return;
    }

    onExperienceChanged([...experiences, result]);
  }

  Future<void> _editExperience(
    BuildContext context,
    WidgetRef ref,
    List<Experience> experiences,
    int index,
    Experience existing,
  ) async {
    final result = await ExperienceBottomSheet.show(
      context,
      existing: existing,
    );
    if (result == null || !context.mounted) return;

    final updated = [...experiences];
    updated[index] = result;
    ref.read(onboardingFormProvider.notifier).updateExperience(updated);
  }

  Future<void> _deleteExperience(
    BuildContext context,
    WidgetRef ref,
    List<Experience> experiences,
    int index,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await CleverConfirmSheet.show(
      context,
      title: l10n.cleverDeleteExperienceTitle,
      message: experiences[index].jobTitle,
      confirmLabel: l10n.cleverConfirmDelete,
      discardLabel: l10n.cancel,
    );
    if (confirmed != true || !context.mounted) return;

    final updated = [...experiences]..removeAt(index);
    ref.read(onboardingFormProvider.notifier).updateExperience(updated);
  }
}
