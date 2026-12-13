import 'package:flutter/material.dart';
import 'education_bottom_sheet.dart';
import '../../../../domain/entities/user_profile.dart';
import '../../../../core/utils/custom_snackbar.dart';
import '../../../../core/utils/format_utils.dart';
import 'package:clever/l10n/generated/app_localizations.dart';
import '../../../../core/theme/clever/clever_colors.dart';
import '../../../../core/theme/clever/clever_dimensions.dart';
import '../../../../core/theme/clever/clever_typography.dart';
import '../../common/widgets/clever/clever_confirm_sheet.dart';
import '../../common/widgets/clever/clever_entry_list.dart';

/// Career bank → education. Same list language as the onboarding panel:
/// title over a muted meta line, hairline rules between the entries and a
/// circled "+" to add. Tap edits, long-press deletes.
class EducationListForm extends StatelessWidget {
  final List<Education> education;
  final ValueChanged<List<Education>> onChanged;

  /// Replaces the header "+" flow (e.g. the review flow's tambah action
  /// sheet). Null keeps the default add-sheet behavior.
  final VoidCallback? onAddOverride;

  /// Optional copy overrides for the long-press confirm — see
  /// ExperienceListForm.
  final String? removeConfirmTitle;
  final String? removeConfirmAction;

  /// Fired after a removal is actually applied (see ExperienceListForm).
  final VoidCallback? onRemoveConfirmed;

  const EducationListForm({
    super.key,
    required this.education,
    required this.onChanged,
    this.onAddOverride,
    this.removeConfirmTitle,
    this.removeConfirmAction,
    this.onRemoveConfirmed,
  });

  void _editEducation(
    BuildContext context, {
    Education? existing,
    int? index,
  }) async {
    final result = await EducationBottomSheet.show(context, existing: existing);

    if (result != null) {
      final newList = List<Education>.from(education);

      if (index != null) {
        newList[index] = result;
      } else {
        final isDuplicate = newList.any(
          (edu) =>
              edu.schoolName.toLowerCase() == result.schoolName.toLowerCase() &&
              edu.degree.toLowerCase() == result.degree.toLowerCase(),
        );

        if (isDuplicate) {
          if (context.mounted) {
            CustomSnackBar.showWarning(
              context,
              AppLocalizations.of(context)!.cvDataExists,
            );
            return;
          }
        } else {
          newList.add(result);
        }
      }

      onChanged(newList);
    }
  }

  Future<void> _removeEducation(BuildContext context, int index) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await CleverConfirmSheet.show(
      context,
      title: removeConfirmTitle ?? l10n.cleverDeleteEducationTitle,
      message: education[index].schoolName,
      confirmLabel: removeConfirmAction ?? l10n.cleverConfirmDelete,
    );
    if (confirmed != true || !context.mounted) return;

    final newList = List<Education>.from(education);
    newList.removeAt(index);
    onChanged(newList);
    onRemoveConfirmed?.call();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CleverListHeader(
          surface: CleverEntrySurface.canvas,
          onAdd: onAddOverride ?? () => _editEducation(context),
        ),
        const SizedBox(height: CleverSpacing.space16),
        if (education.isEmpty)
          Text(
            l10n.noEducation,
            style: CleverTypography.bodySm.copyWith(
              color: CleverColors.textSecondary,
            ),
          )
        else
          CleverEntryColumn(
            itemCount: education.length,
            surface: CleverEntrySurface.canvas,
            rowBuilder: (index) {
              final edu = education[index];
              final period = FormatUtils.formatEntryPeriod(
                edu.startDate,
                edu.endDate,
                presentLabel: l10n.present,
              );
              return CleverEntryRow(
                surface: CleverEntrySurface.canvas,
                title: edu.schoolName,
                subtitle: period.isEmpty
                    ? edu.degree
                    : '${edu.degree} · $period',
                details: _buildDetails(edu, l10n),
                onTap: () =>
                    _editEducation(context, existing: edu, index: index),
                onLongPress: () => _removeEducation(context, index),
              );
            },
          ),
      ],
    );
  }

  /// GPA, description and subjects sit under the meta line — the row keeps
  /// the same title/meta/rule rhythm, the extra detail just hangs below it.
  Widget? _buildDetails(Education edu, AppLocalizations l10n) {
    final hasGpa = edu.gpa != null && edu.gpa!.trim().isNotEmpty;
    final hasDescription = edu.description.isNotEmpty;
    final hasSubjects = edu.subjects.isNotEmpty;
    if (!hasGpa && !hasDescription && !hasSubjects) return null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (hasGpa) ...[
          Text(
            'GPA ${edu.gpa}',
            style: CleverTypography.micro.copyWith(
              color: CleverColors.textSecondary,
            ),
          ),
          const SizedBox(height: CleverSpacing.space4),
        ],
        if (hasDescription) ...[
          Text(
            edu.description,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: CleverTypography.micro.copyWith(
              color: CleverColors.textSecondary,
            ),
          ),
          const SizedBox(height: CleverSpacing.space4),
        ],
        if (hasSubjects)
          Wrap(
            spacing: CleverSpacing.space4,
            runSpacing: CleverSpacing.space4,
            children: edu.subjects.take(5).map((subject) {
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: CleverColors.surfaceSelected,
                  borderRadius: BorderRadius.circular(CleverRadius.icon),
                ),
                child: Text(
                  subject.name,
                  style: CleverTypography.micro.copyWith(
                    color: CleverColors.textPrimary,
                  ),
                ),
              );
            }).toList(),
          ),
        if (edu.subjects.length > 5)
          Padding(
            padding: const EdgeInsets.only(top: CleverSpacing.space4),
            child: Text(
              '+${edu.subjects.length - 5}',
              style: CleverTypography.micro.copyWith(
                color: CleverColors.textSecondary,
              ),
            ),
          ),
      ],
    );
  }
}
