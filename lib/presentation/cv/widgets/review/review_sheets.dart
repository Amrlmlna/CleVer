import 'package:flutter/material.dart';

import '../../../../core/theme/clever/clever_colors.dart';
import '../../../../core/theme/clever/clever_dimensions.dart';
import '../../../../core/theme/clever/clever_typography.dart';
import '../../../../core/utils/custom_snackbar.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../common/widgets/clever/clever_button.dart';
import '../../../common/widgets/clever/clever_sheet.dart';
import '../../../profile/widgets/personal_info_form.dart';
import '../form/summary_section.dart';

/// Section detail sheets for the redesigned review screen (staging
/// 782:1500 pattern): handle, h2 title + close, per-section hint, the
/// existing profile editor in the shared Clever entry language (tap
/// edits, long-press removes via the confirm sheet), and a "simpan"
/// action bar. Editing is live — the editor callbacks mutate the CV
/// draft immediately — so "simpan" additionally fires [onSave] (the
/// Career Bank write-back), while the ✕ / back path leaves the edits
/// CV-draft-only.
///
/// [contentBuilder] (not a fixed child) re-executes whenever [refresh]
/// notifies, so a sheet stays in sync with page state while open — e.g.
/// entries added through the tambah flow or the bank picker.
class ReviewSheets {
  static Future<void> show(
    BuildContext context, {
    required String title,
    String? hint,
    required Widget Function() contentBuilder,
    Listenable? refresh,
    Future<void> Function()? onSave,
  }) {
    var saving = false;
    return showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: CleverColors.bgCanvas,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(CleverRadius.sheet),
        ),
      ),
      builder: (sheetContext) {
        return Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(sheetContext).height * 0.88,
          ),
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(sheetContext).viewInsets.bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(32, 16, 20, 0),
                child: CleverSheetHeader(
                  handleColor: CleverColors.surfaceInverse,
                  onClose: () => Navigator.of(sheetContext).pop(),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(32, 12, 32, 0),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    title,
                    style: CleverTypography.h2.copyWith(
                      color: CleverColors.textPrimary,
                    ),
                  ),
                ),
              ),
              if (hint != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(32, 8, 32, 0),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      hint,
                      style: CleverTypography.micro.copyWith(
                        color: CleverColors.textSecondary,
                      ),
                    ),
                  ),
                ),
              const SizedBox(height: 16),
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(32, 0, 32, 16),
                  child: refresh == null
                      ? contentBuilder()
                      : AnimatedBuilder(
                          animation: refresh,
                          builder: (_, __) => contentBuilder(),
                        ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(32, 8, 32, 24),
                child: SizedBox(
                  width: double.infinity,
                  child: StatefulBuilder(
                    builder: (buttonContext, setButtonState) => CleverButton(
                      label: AppLocalizations.of(sheetContext)!.save,
                      busy: saving,
                      onTap: () async {
                        if (saving) return;
                        if (onSave != null) {
                          setButtonState(() => saving = true);
                          try {
                            await onSave();
                          } catch (_) {
                            if (buttonContext.mounted) {
                              setButtonState(() => saving = false);
                              CustomSnackBar.showError(
                                sheetContext,
                                AppLocalizations.of(
                                  sheetContext,
                                )!.careerBankSaveFailed,
                              );
                            }
                            return;
                          }
                        }
                        if (sheetContext.mounted)
                          Navigator.of(sheetContext).pop();
                      },
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  static Future<void> personalInfo(
    BuildContext context, {
    required TextEditingController name,
    required TextEditingController email,
    required TextEditingController phone,
    required TextEditingController location,
    required TextEditingController birthDate,
    required TextEditingController gender,
    Future<void> Function()? onSave,
  }) {
    return show(
      context,
      title: AppLocalizations.of(context)!.personalInfo,
      hint: AppLocalizations.of(context)!.contactSheetBankNote,
      contentBuilder: () => PersonalInfoForm(
        nameController: name,
        emailController: email,
        phoneController: phone,
        locationController: location,
        birthDateController: birthDate,
        genderController: gender,
        showPhotoField: false,
      ),
      onSave: onSave,
    );
  }

  static Future<void> summary(
    BuildContext context, {
    required TextEditingController controller,
    Future<void> Function()? onSave,
  }) {
    return show(
      context,
      title: AppLocalizations.of(context)!.professionalSummary,
      contentBuilder: () => SummarySection(controller: controller),
      onSave: onSave,
    );
  }

  static Future<void> experience(
    BuildContext context, {
    required Widget Function() contentBuilder,
    Listenable? refresh,
    Future<void> Function()? onSave,
  }) {
    return show(
      context,
      title: AppLocalizations.of(context)!.workExperience,
      hint: AppLocalizations.of(context)!.sectionSheetHintList,
      contentBuilder: contentBuilder,
      refresh: refresh,
      onSave: onSave,
    );
  }

  static Future<void> education(
    BuildContext context, {
    required Widget Function() contentBuilder,
    Listenable? refresh,
    Future<void> Function()? onSave,
  }) {
    return show(
      context,
      title: AppLocalizations.of(context)!.educationHistory,
      hint: AppLocalizations.of(context)!.sectionSheetHintList,
      contentBuilder: contentBuilder,
      refresh: refresh,
      onSave: onSave,
    );
  }

  static Future<void> certifications(
    BuildContext context, {
    required Widget Function() contentBuilder,
    Listenable? refresh,
    Future<void> Function()? onSave,
  }) {
    return show(
      context,
      title: AppLocalizations.of(context)!.certificationsLicenses,
      hint: AppLocalizations.of(context)!.sectionSheetHintList,
      contentBuilder: contentBuilder,
      refresh: refresh,
      onSave: onSave,
    );
  }

  static Future<void> skills(
    BuildContext context, {
    required Widget Function() contentBuilder,
    Listenable? refresh,
    Future<void> Function()? onSave,
  }) {
    return show(
      context,
      title: AppLocalizations.of(context)!.skills,
      contentBuilder: contentBuilder,
      refresh: refresh,
      onSave: onSave,
    );
  }
}
