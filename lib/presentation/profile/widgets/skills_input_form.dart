import 'package:flutter/material.dart';
import 'package:clever/l10n/generated/app_localizations.dart';
import '../../../domain/entities/skill.dart';
import 'skills_bottom_sheet.dart';
import '../../../../core/theme/clever/clever_colors.dart';
import '../../../../core/theme/clever/clever_dimensions.dart';
import '../../../../core/theme/clever/clever_typography.dart';
import '../../common/widgets/clever/clever_entry_list.dart';
import '../../common/widgets/clever/clever_skill_chip.dart';

/// Career bank → skills. The same chip as the onboarding panel (surface
/// pill, micro label, thin ✕) grouped by category.
class SkillsInputForm extends StatelessWidget {
  final List<Skill> skills;
  final ValueChanged<List<Skill>> onChanged;

  /// Replaces the header "+" flow (e.g. the review flow's tambah action
  /// sheet). Null keeps the default add-sheet behavior.
  final VoidCallback? onAddOverride;

  /// Fired after a chip ✕ removal is applied (see ExperienceListForm).
  final VoidCallback? onRemoveConfirmed;

  const SkillsInputForm({
    super.key,
    required this.skills,
    required this.onChanged,
    this.onAddOverride,
    this.onRemoveConfirmed,
  });

  void _showAddSkill(BuildContext context) async {
    final result = await SkillsBottomSheet.show(context, skills);
    if (result != null) {
      final newList = List<Skill>.from(skills)..add(result);
      onChanged(newList);
    }
  }

  void _removeSkill(Skill skill) {
    final newList = List<Skill>.from(skills)..remove(skill);
    onChanged(newList);
    onRemoveConfirmed?.call();
  }

  Map<SkillCategory, List<Skill>> _getGroupedSkills(List<Skill> skills) {
    final grouped = <SkillCategory, List<Skill>>{};
    for (final skill in skills) {
      grouped.putIfAbsent(skill.category, () => []).add(skill);
    }
    return grouped;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isId = Localizations.localeOf(context).languageCode == 'id';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CleverListHeader(
          surface: CleverEntrySurface.canvas,
          onAdd: onAddOverride ?? () => _showAddSkill(context),
        ),
        const SizedBox(height: CleverSpacing.space16),
        if (skills.isEmpty)
          Text(
            l10n.noSkills,
            style: CleverTypography.bodySm.copyWith(
              color: CleverColors.textSecondary,
            ),
          )
        else
          ..._getGroupedSkills(skills).entries.map((entry) {
            final category = entry.key;
            final skillsList = entry.value;
            return Padding(
              padding: const EdgeInsets.only(bottom: CleverSpacing.space12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isId ? category.displayNameId : category.displayName,
                    style: CleverTypography.micro.copyWith(
                      color: CleverColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: CleverSpacing.space8),
                  Wrap(
                    spacing: CleverSpacing.space8,
                    runSpacing: CleverSpacing.space8,
                    children: skillsList
                        .map(
                          (skill) => CleverSkillChip(
                            label: skill.name,
                            onRemove: () => _removeSkill(skill),
                          ),
                        )
                        .toList(),
                  ),
                ],
              ),
            );
          }),
      ],
    );
  }
}
