import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/clever/clever_dimensions.dart';
import '../../../../core/utils/custom_snackbar.dart';
import '../../../../domain/entities/skill.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../common/widgets/clever/clever_skill_chip.dart';
import '../../../profile/widgets/skills_bottom_sheet.dart';
import '../../providers/onboarding_provider.dart';
import 'clever_list_step_widgets.dart';

/// Panel page 5 — skills. Removable chips per staging; add via the search
/// sheet (hardskill/softskill toggle + duplicate check). No dictate: the
/// legacy skills flow has none.
class CleverSkillsStep extends ConsumerWidget {
  const CleverSkillsStep({super.key, required this.onNext});

  final VoidCallback onNext;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final skills = ref.watch(
      onboardingFormProvider.select((s) => s.formData.skills),
    );

    return CleverPanelListStep(
      title: l10n.skillsTitle,
      subtitle: l10n.skillsSubtitle,
      isEmpty: skills.isEmpty,
      emptyPrompt: l10n.cleverEmptySkillsPrompt,
      onAdd: () => _addSkill(context, skills, ref),
      onNext: onNext,
      child: SingleChildScrollView(
        child: Wrap(
          spacing: CleverSpacing.space8,
          runSpacing: CleverSpacing.space12,
          children: [
            for (final skill in skills)
              CleverSkillChip(
                label: skill.name,
                onRemove: () {
                  final updated = [...skills]..remove(skill);
                  ref
                      .read(onboardingFormProvider.notifier)
                      .updateSkills(updated);
                },
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _addSkill(
    BuildContext context,
    List<Skill> skills,
    WidgetRef ref,
  ) async {
    final result = await SkillsBottomSheet.show(context, skills);
    if (result == null || !context.mounted) return;

    // Legacy parity: SkillsBottomSheet validates duplicates already, but
    // guard again against case-only matches.
    final isDuplicate = skills.any(
      (s) => s.name.toLowerCase() == result.name.toLowerCase(),
    );
    if (isDuplicate) {
      CustomSnackBar.showWarning(
        context,
        AppLocalizations.of(context)!.cvDataExists,
      );
      return;
    }

    ref.read(onboardingFormProvider.notifier).updateSkills([...skills, result]);
  }
}
