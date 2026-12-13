import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/custom_snackbar.dart';
import '../../../../core/utils/format_utils.dart';
import '../../../../domain/entities/education.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../common/widgets/clever/clever_entry_list.dart';
import '../../../profile/widgets/education_bottom_sheet.dart';
import '../../providers/onboarding_provider.dart';
import 'clever_list_step_widgets.dart';

/// Panel page 3 — education. Same list/dynamic-label pattern as experience.
class CleverEducationStep extends ConsumerWidget {
  const CleverEducationStep({super.key, required this.onNext});

  final VoidCallback onNext;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final education = ref.watch(
      onboardingFormProvider.select((s) => s.formData.education),
    );

    return CleverPanelListStep(
      title: l10n.educationTitle,
      subtitle: l10n.cleverEducationSubtitle,
      isEmpty: education.isEmpty,
      emptyPrompt: l10n.cleverEmptyEducationPrompt,
      onAdd: () => _addEducation(context, education, ref),
      onNext: onNext,
      child: CleverPanelEntryList(
        itemCount: education.length,
        rowBuilder: (index) {
          final edu = education[index];
          final period = FormatUtils.formatEntryPeriod(
            edu.startDate,
            edu.endDate,
            presentLabel: l10n.present,
          );
          return CleverEntryRow(
            title: edu.schoolName,
            subtitle: period.isEmpty
                ? edu.degree
                : '${edu.degree} · $period',
            onTap: () => _editEducation(context, ref, education, index, edu),
            onLongPress: () => _deleteEducation(
              context,
              ref,
              education,
              index,
              edu.schoolName,
            ),
          );
        },
      ),
    );
  }

  Future<void> _addEducation(
    BuildContext context,
    List<Education> education,
    WidgetRef ref,
  ) => _editEducation(context, ref, education, null, null);

  Future<void> _editEducation(
    BuildContext context,
    WidgetRef ref,
    List<Education> education,
    int? index,
    Education? existing,
  ) async {
    final result = await EducationBottomSheet.show(context, existing: existing);
    if (result == null || !context.mounted) return;

    final notifier = ref.read(onboardingFormProvider.notifier);
    final updated = [...education];

    if (index == null) {
      // Legacy parity: warn instead of adding an identical entry.
      final isDuplicate = updated.any(
        (edu) =>
            edu.schoolName.toLowerCase() == result.schoolName.toLowerCase() &&
            edu.degree.toLowerCase() == result.degree.toLowerCase() &&
            edu.startDate == result.startDate,
      );
      if (isDuplicate) {
        CustomSnackBar.showWarning(
          context,
          AppLocalizations.of(context)!.cvDataExists,
        );
        return;
      }
      updated.add(result);
    } else {
      updated[index] = result;
    }
    notifier.updateEducation(updated);
  }

  Future<void> _deleteEducation(
    BuildContext context,
    WidgetRef ref,
    List<Education> education,
    int index,
    String title,
  ) async {
    final confirmed = await confirmPanelItemDelete(
      context,
      title: AppLocalizations.of(context)!.cleverDeleteEducationTitle,
      message: title,
    );
    if (!confirmed) return;

    final updated = [...education]..removeAt(index);
    ref.read(onboardingFormProvider.notifier).updateEducation(updated);
  }
}
