import 'package:flutter/material.dart';

import '../../../../core/theme/clever/clever_colors.dart';
import '../../../../core/theme/clever/clever_dimensions.dart';
import '../../../../core/theme/clever/clever_typography.dart';
import '../../../../domain/entities/certification.dart';
import '../../../../domain/entities/education.dart';
import '../../../../domain/entities/experience.dart';
import '../../../../domain/entities/skill.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../profile/widgets/certification_list_form.dart';
import '../../../profile/widgets/education_list_form.dart';
import '../../../profile/widgets/experience_list_form.dart';
import '../../../profile/widgets/personal_info_form.dart';
import '../../../profile/widgets/skills_input_form.dart';
import '../form/summary_section.dart';

/// Interim section editors for the redesigned review screen (staging
/// 777:927 row taps): each row opens a bottom sheet hosting the existing
/// profile form widgets, preserving today's live editing behavior until
/// the dedicated per-section sheets land.
class ReviewSheets {
  static Future<void> show(
    BuildContext context, {
    required String title,
    required Widget child,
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
              const SizedBox(height: 16),
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(32, 0, 32, 32),
                  child: child,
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
  }) {
    return show(
      context,
      title: AppLocalizations.of(context)!.personalInfo,
      child: PersonalInfoForm(
        nameController: name,
        emailController: email,
        phoneController: phone,
        locationController: location,
        birthDateController: birthDate,
        genderController: gender,
        showPhotoField: false,
      ),
    );
  }

  static Future<void> summary(
    BuildContext context, {
    required TextEditingController controller,
  }) {
    return show(
      context,
      title: AppLocalizations.of(context)!.professionalSummary,
      child: SummarySection(controller: controller),
    );
  }

  static Future<void> experience(
    BuildContext context, {
    required List<Experience> experiences,
    required ValueChanged<List<Experience>> onChanged,
  }) {
    return show(
      context,
      title: AppLocalizations.of(context)!.workExperience,
      child: ExperienceListForm(experiences: experiences, onChanged: onChanged),
    );
  }

  static Future<void> education(
    BuildContext context, {
    required List<Education> education,
    required ValueChanged<List<Education>> onChanged,
  }) {
    return show(
      context,
      title: AppLocalizations.of(context)!.educationHistory,
      child: EducationListForm(education: education, onChanged: onChanged),
    );
  }

  static Future<void> certifications(
    BuildContext context, {
    required List<Certification> certifications,
    required ValueChanged<List<Certification>> onChanged,
  }) {
    return show(
      context,
      title: AppLocalizations.of(context)!.certificationsLicenses,
      child: CertificationListForm(
        certifications: certifications,
        onChanged: onChanged,
      ),
    );
  }

  static Future<void> skills(
    BuildContext context, {
    required List<Skill> skills,
    required ValueChanged<List<Skill>> onChanged,
  }) {
    return show(
      context,
      title: AppLocalizations.of(context)!.skills,
      child: SkillsInputForm(skills: skills, onChanged: onChanged),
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
