import 'package:flutter/material.dart';
import '../../../domain/entities/user_profile.dart';
import '../../common/widgets/clever/clever_button.dart';
import '../../common/widgets/clever/clever_sheet.dart';
import '../../../core/theme/clever/clever_colors.dart';
import '../../../core/theme/clever/clever_dimensions.dart';
import '../../../core/theme/clever/clever_typography.dart';
import 'package:clever/l10n/generated/app_localizations.dart';

class ImportSuccessBottomSheet extends StatelessWidget {
  final UserProfile extractedProfile;
  final VoidCallback onContinue;

  const ImportSuccessBottomSheet({
    super.key,
    required this.extractedProfile,
    required this.onContinue,
  });

  static Future<void> show({
    required BuildContext context,
    required UserProfile extractedProfile,
    required VoidCallback onContinue,
  }) {
    return showModalBottomSheet(
      context: context,
      useRootNavigator: true,
      backgroundColor: CleverColors.bgCanvas,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(CleverRadius.sheet),
        ),
      ),
      isScrollControlled: true,
      isDismissible: false,
      enableDrag: false,
      builder: (_) => ImportSuccessBottomSheet(
        extractedProfile: extractedProfile,
        onContinue: onContinue,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final hasPersonalInfo =
        extractedProfile.fullName.isNotEmpty ||
        extractedProfile.email.isNotEmpty;
    final expCount = extractedProfile.experience.length;
    final eduCount = extractedProfile.education.length;
    final skillCount = extractedProfile.skills.length;
    final certCount = extractedProfile.certifications.length;

    final summaryItems = <_SummaryItem>[];

    if (hasPersonalInfo) {
      summaryItems.add(
        _SummaryItem(
          icon: Icons.person_outline,
          label: l10n.importSuccessPersonalInfo,
        ),
      );
    }
    if (expCount > 0) {
      summaryItems.add(
        _SummaryItem(
          icon: Icons.work_outline,
          label: l10n.importSuccessExperience(expCount),
        ),
      );
    }
    if (eduCount > 0) {
      summaryItems.add(
        _SummaryItem(
          icon: Icons.school_outlined,
          label: l10n.importSuccessEducation(eduCount),
        ),
      );
    }
    if (skillCount > 0) {
      summaryItems.add(
        _SummaryItem(
          icon: Icons.psychology_outlined,
          label: l10n.importSuccessSkills(skillCount),
        ),
      );
    }
    if (certCount > 0) {
      summaryItems.add(
        _SummaryItem(
          icon: Icons.verified_outlined,
          label: l10n.importSuccessCertifications(certCount),
        ),
      );
    }

    return CleverSheet(
      showHandle: true,
      handleColor: CleverColors.surfaceInverse.withValues(alpha: 0.25),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(32, 0, 32, CleverSpacing.space32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: CleverSpacing.space16),
                Container(
                  width: 80,
                  height: 80,
                  decoration: const BoxDecoration(
                    color: CleverColors.surfaceInverse,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check_rounded,
                    color: CleverColors.textOnDark,
                    size: 48,
                  ),
                ),
                const SizedBox(height: CleverSpacing.space24),
                Text(
                  l10n.importSuccessTitle,
                  textAlign: TextAlign.center,
                  style: CleverTypography.h3.copyWith(
                    color: CleverColors.textPrimary,
                  ),
                ),
                const SizedBox(height: CleverSpacing.space12),
                Text(
                  summaryItems.isEmpty
                      ? l10n.importSuccessNoNewData
                      : l10n.importSuccessSubtitle,
                  style: CleverTypography.body.copyWith(
                    color: CleverColors.textSecondary,
                  ),
                  textAlign: TextAlign.center,
                ),
                if (summaryItems.isNotEmpty) ...[
                  const SizedBox(height: CleverSpacing.space24),
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: CleverColors.surfaceSelected,
                      borderRadius: BorderRadius.circular(CleverRadius.card),
                    ),
                    child: Column(
                      children: [
                        for (var i = 0; i < summaryItems.length; i++)
                          Padding(
                            padding: EdgeInsets.only(
                              bottom: i == summaryItems.length - 1
                                  ? 0
                                  : CleverSpacing.space12,
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  summaryItems[i].icon,
                                  color: CleverColors.textPrimary,
                                  size: 20,
                                ),
                                const SizedBox(width: CleverSpacing.space12),
                                Expanded(
                                  child: Text(
                                    summaryItems[i].label,
                                    style: CleverTypography.bodyStrong.copyWith(
                                      color: CleverColors.textPrimary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: CleverSpacing.space32),
                CleverButton(
                  label: l10n.importSuccessContinue,
                  onTap: () {
                    Navigator.pop(context);
                    onContinue();
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SummaryItem {
  final IconData icon;
  final String label;

  const _SummaryItem({required this.icon, required this.label});
}
