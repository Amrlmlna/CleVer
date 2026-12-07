import 'package:clever/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';

import '../../../core/theme/clever/clever_colors.dart';

enum SectionType { personalInfo, experience, education, certifications, skills }

class ProfileSectionData {
  final SectionType type;
  final String title;
  final IconData icon;
  final Color bgColor;
  final Color textColor;
  final Color iconBgColor;
  final Color iconColor;

  const ProfileSectionData({
    required this.type,
    required this.title,
    required this.icon,
    required this.bgColor,
    required this.textColor,
    required this.iconBgColor,
    required this.iconColor,
  });

  static ProfileSectionData forType(SectionType type, AppLocalizations l10n) {
    return switch (type) {
      SectionType.personalInfo => ProfileSectionData(
        type: type,
        title: l10n.personalInfo,
        icon: Icons.person_outline,
        bgColor: CleverColors.surfaceInverse,
        textColor: CleverColors.textOnInverse,
        iconBgColor: CleverColors.textOnInverse,
        iconColor: CleverColors.textPrimary,
      ),
      SectionType.skills => ProfileSectionData(
        type: type,
        title: l10n.skills,
        icon: Icons.code,
        bgColor: CleverColors.surfaceSuccess,
        textColor: CleverColors.textSuccess,
        iconBgColor: CleverColors.textOnInverse,
        iconColor: CleverColors.textPrimary,
      ),
      SectionType.education => ProfileSectionData(
        type: type,
        title: l10n.educationHistory,
        icon: Icons.school_outlined,
        bgColor: CleverColors.bgOnboarding,
        textColor: CleverColors.textOnInverse,
        iconBgColor: CleverColors.textOnInverse,
        iconColor: CleverColors.textPrimary,
      ),
      SectionType.certifications => ProfileSectionData(
        type: type,
        title: l10n.certifications,
        icon: Icons.card_membership,
        bgColor: CleverColors.bgAction,
        textColor: CleverColors.textOnAction,
        iconBgColor: CleverColors.textOnInverse,
        iconColor: CleverColors.textPrimary,
      ),
      SectionType.experience => ProfileSectionData(
        type: type,
        title: l10n.experience,
        icon: Icons.work_outline,
        bgColor: CleverColors.surfaceRaised,
        textColor: CleverColors.textPrimary,
        iconBgColor: CleverColors.surfaceInverse,
        iconColor: CleverColors.textOnInverse,
      ),
    };
  }

  /// Career Bank stacked card order (top to bottom).
  static List<ProfileSectionData> allSections(AppLocalizations l10n) => [
    forType(SectionType.personalInfo, l10n),
    forType(SectionType.skills, l10n),
    forType(SectionType.education, l10n),
    forType(SectionType.certifications, l10n),
    forType(SectionType.experience, l10n),
  ];
}
