import 'package:flutter/material.dart';
import '../../../../domain/entities/user_profile.dart';
import 'experience_bottom_sheet.dart';
import 'package:clever/l10n/generated/app_localizations.dart';
import '../../../../core/utils/custom_snackbar.dart';
import '../../../../core/utils/format_utils.dart';
import '../../../../core/theme/clever/clever_colors.dart';
import '../../../../core/theme/clever/clever_dimensions.dart';
import '../../../../core/theme/clever/clever_typography.dart';
import '../../common/widgets/clever/clever_confirm_sheet.dart';
import '../../common/widgets/clever/clever_entry_list.dart';

/// Career bank → experience. Same list language as the onboarding panel:
/// title over a muted meta line, hairline rules between the entries and a
/// circled "+" to add. Tap edits, long-press deletes.
class ExperienceListForm extends StatelessWidget {
  final List<Experience> experiences;
  final ValueChanged<List<Experience>> onChanged;

  /// Replaces the header "+" flow (e.g. the review flow's tambah action
  /// sheet). Null keeps the default add-sheet behavior.
  final VoidCallback? onAddOverride;

  /// Optional copy overrides for the long-press confirm — the review flow
  /// rewords removal as "keluarkan dari daftar cv" (CV-only), while career
  /// bank keeps the delete wording.
  final String? removeConfirmTitle;
  final String? removeConfirmAction;

  /// Fired after a removal is actually applied (review flow analytics;
  /// career bank callers stay silent by passing null).
  final VoidCallback? onRemoveConfirmed;

  const ExperienceListForm({
    super.key,
    required this.experiences,
    required this.onChanged,
    this.onAddOverride,
    this.removeConfirmTitle,
    this.removeConfirmAction,
    this.onRemoveConfirmed,
  });

  void _editExperience(
    BuildContext context, {
    Experience? existing,
    int? index,
  }) async {
    final result = await ExperienceBottomSheet.show(
      context,
      existing: existing,
    );

    if (result != null) {
      final newList = List<Experience>.from(experiences);

      if (index != null) {
        newList[index] = result;
      } else {
        final isDuplicate = newList.any(
          (exp) =>
              exp.jobTitle.toLowerCase() == result.jobTitle.toLowerCase() &&
              exp.companyName.toLowerCase() ==
                  result.companyName.toLowerCase() &&
              exp.startDate == result.startDate,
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

  Future<void> _removeExperience(BuildContext context, int index) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await CleverConfirmSheet.show(
      context,
      title: removeConfirmTitle ?? l10n.cleverDeleteExperienceTitle,
      message: experiences[index].jobTitle,
      confirmLabel: removeConfirmAction ?? l10n.cleverConfirmDelete,
    );
    if (confirmed != true || !context.mounted) return;

    final newList = List<Experience>.from(experiences);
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
          onAdd: onAddOverride ?? () => _editExperience(context),
        ),
        const SizedBox(height: CleverSpacing.space16),
        if (experiences.isEmpty)
          Text(
            l10n.noExperience,
            style: CleverTypography.bodySm.copyWith(
              color: CleverColors.textSecondary,
            ),
          )
        else
          CleverEntryColumn(
            itemCount: experiences.length,
            surface: CleverEntrySurface.canvas,
            rowBuilder: (index) {
              final exp = experiences[index];
              final period = FormatUtils.formatEntryPeriod(
                exp.startDate,
                exp.endDate,
                presentLabel: l10n.present,
              );
              return CleverEntryRow(
                surface: CleverEntrySurface.canvas,
                title: exp.jobTitle,
                subtitle: period.isEmpty
                    ? exp.companyName
                    : '${exp.companyName} · $period',
                onTap: () =>
                    _editExperience(context, existing: exp, index: index),
                onLongPress: () => _removeExperience(context, index),
              );
            },
          ),
      ],
    );
  }
}
