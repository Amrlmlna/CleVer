import 'package:flutter/material.dart';

import '../../../../core/theme/clever/clever_colors.dart';
import '../../../../core/theme/clever/clever_dimensions.dart';
import '../../../../core/theme/clever/clever_typography.dart';
import '../../../../domain/entities/certification.dart';
import '../../../../domain/entities/education.dart';
import '../../../../domain/entities/experience.dart';
import '../../../../domain/entities/skill.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../common/widgets/clever/clever_button.dart';
import '../../../profile/widgets/certification_list_form.dart';
import '../../../profile/widgets/education_list_form.dart';
import '../../../profile/widgets/experience_list_form.dart';
import '../../../profile/widgets/personal_info_form.dart';
import '../../../profile/widgets/skills_input_form.dart';
import '../form/summary_section.dart';

/// Section detail sheets for the redesigned review screen (staging
/// 782:1500 pattern): handle, h2 title + close, per-section hint, the
/// existing profile editor in the shared Clever entry language (tap
/// edits, long-press removes via the confirm sheet), and a "simpan"
/// action bar. Editing is live — the editor callbacks mutate the CV
/// draft immediately — so "simpan" additionally fires [onSave] (the
/// Career Bank write-back), while the ✕ / back path leaves the edits
/// CV-draft-only.
class ReviewSheets {
  static Future<void> show(
    BuildContext context, {
    required String title,
    String? hint,
    required Widget child,
    VoidCallback? onSave,
  }) {
    return showModalBottomSheet<void>(
      context: context,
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
              const SizedBox(height: 16),
              Container(
                width: 47,
                height: 4,
                decoration: BoxDecoration(
                  color: CleverColors.surfaceInverse,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(32, 12, 20, 0),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: CleverTypography.h2.copyWith(
                          color: CleverColors.textPrimary,
                        ),
                      ),
                    ),
                    _CloseButton(onTap: () => Navigator.of(sheetContext).pop()),
                  ],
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
                  child: child,
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(32, 8, 32, 24),
                child: SizedBox(
                  width: double.infinity,
                  child: CleverButton(
                    label: AppLocalizations.of(sheetContext)!.save,
                    onTap: () {
                      onSave?.call();
                      Navigator.of(sheetContext).pop();
                    },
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
    VoidCallback? onSave,
  }) {
    return show(
      context,
      title: AppLocalizations.of(context)!.personalInfo,
      hint: AppLocalizations.of(context)!.contactSheetBankNote,
      child: PersonalInfoForm(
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
    VoidCallback? onSave,
  }) {
    return show(
      context,
      title: AppLocalizations.of(context)!.professionalSummary,
      child: SummarySection(controller: controller),
      onSave: onSave,
    );
  }

  static Future<void> experience(
    BuildContext context, {
    required List<Experience> experiences,
    required ValueChanged<List<Experience>> onChanged,
    VoidCallback? onSave,
  }) {
    return show(
      context,
      title: AppLocalizations.of(context)!.workExperience,
      hint: AppLocalizations.of(context)!.sectionSheetHintList,
      child: ExperienceListForm(experiences: experiences, onChanged: onChanged),
      onSave: onSave,
    );
  }

  static Future<void> education(
    BuildContext context, {
    required List<Education> education,
    required ValueChanged<List<Education>> onChanged,
    VoidCallback? onSave,
  }) {
    return show(
      context,
      title: AppLocalizations.of(context)!.educationHistory,
      hint: AppLocalizations.of(context)!.sectionSheetHintList,
      child: EducationListForm(education: education, onChanged: onChanged),
      onSave: onSave,
    );
  }

  static Future<void> certifications(
    BuildContext context, {
    required List<Certification> certifications,
    required ValueChanged<List<Certification>> onChanged,
    VoidCallback? onSave,
  }) {
    return show(
      context,
      title: AppLocalizations.of(context)!.certificationsLicenses,
      hint: AppLocalizations.of(context)!.sectionSheetHintList,
      child: CertificationListForm(
        certifications: certifications,
        onChanged: onChanged,
      ),
      onSave: onSave,
    );
  }

  static Future<void> skills(
    BuildContext context, {
    required List<Skill> skills,
    required ValueChanged<List<Skill>> onChanged,
    VoidCallback? onSave,
  }) {
    return show(
      context,
      title: AppLocalizations.of(context)!.skills,
      child: Column(
        children: [
          SkillsInputForm(skills: skills, onChanged: onChanged),
          const SizedBox(height: 24),
        ],
      ),
      onSave: onSave,
    );
  }
}

class _CloseButton extends StatelessWidget {
  const _CloseButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: CleverColors.surfaceSelected,
          shape: BoxShape.circle,
        ),
        child: const Icon(
          Icons.close_rounded,
          size: 18,
          color: CleverColors.textPrimary,
        ),
      ),
    );
  }
}
