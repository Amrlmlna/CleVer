import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/custom_snackbar.dart';
import '../../../../core/utils/format_utils.dart';
import '../../../../domain/entities/user_profile.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../common/widgets/clever/clever_entry_list.dart';
import '../../../profile/widgets/experience_bottom_sheet.dart';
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

    return CleverPanelListStep(
      title: l10n.experienceTitle,
      subtitle: l10n.cleverExperienceSubtitle,
      isEmpty: experiences.isEmpty,
      emptyPrompt: l10n.cleverEmptyExperiencePrompt,
      onAdd: () => _addExperience(
        context,
        experiences,
        (value) => ref
            .read(onboardingFormProvider.notifier)
            .updateExperience(value),
      ),
      onNext: onNext,
      child: CleverPanelEntryList(
        itemCount: experiences.length,
        rowBuilder: (index) {
          final exp = experiences[index];
          final period = FormatUtils.formatEntryPeriod(
            exp.startDate,
            exp.endDate,
            presentLabel: l10n.present,
          );
          return CleverEntryRow(
            title: exp.jobTitle,
            subtitle: period.isEmpty
                ? exp.companyName
                : '${exp.companyName} · $period',
            onTap: () =>
                _editExperience(context, ref, experiences, index, exp),
            onLongPress: () =>
                _deleteExperience(context, ref, experiences, index),
          );
        },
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
    final confirmed = await confirmPanelItemDelete(
      context,
      title: AppLocalizations.of(context)!.cleverDeleteExperienceTitle,
      message: experiences[index].jobTitle,
    );
    if (!confirmed) return;

    final updated = [...experiences]..removeAt(index);
    ref.read(onboardingFormProvider.notifier).updateExperience(updated);
  }
}
