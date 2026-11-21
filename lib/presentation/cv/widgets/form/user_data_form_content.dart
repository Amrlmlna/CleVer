import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/clever/clever_colors.dart';
import '../../../../core/theme/clever/clever_dimensions.dart';
import '../../../../core/theme/clever/clever_typography.dart';
import '../../../../domain/entities/user_profile.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../domain/entities/tailored_cv_result.dart';
import '../../../profile/providers/profile_provider.dart';
import '../review/analisis_ai_card.dart';
import '../review/analysis_sheet.dart';
import '../review/review_sheets.dart';
import '../../utils/cv_bank_membership.dart';

/// The redesigned "tinjau data" body (staging 777:927): the plum analysis
/// card up top, then one flat card of section rows — each row a preview of
/// what goes into this CV with usage counts. Tapping a row opens its
/// editor sheet; no accordions, nothing inline.
class UserDataFormContent extends ConsumerStatefulWidget {
  final TailoredCVResult? tailoredResult;

  final TextEditingController nameController;
  final TextEditingController emailController;
  final TextEditingController phoneController;
  final TextEditingController locationController;
  final TextEditingController summaryController;
  final TextEditingController birthDateController;
  final TextEditingController genderController;

  final List<Experience> experience;
  final List<Education> education;
  final List<Skill> skills;
  final List<Certification> certifications;

  final ValueChanged<List<Experience>> onExperienceChanged;
  final ValueChanged<List<Education>> onEducationChanged;
  final ValueChanged<List<Skill>> onSkillsChanged;
  final ValueChanged<List<Certification>> onCertificationsChanged;

  const UserDataFormContent({
    super.key,
    required this.tailoredResult,
    required this.nameController,
    required this.emailController,
    required this.phoneController,
    required this.locationController,
    required this.summaryController,
    required this.birthDateController,
    required this.genderController,
    required this.experience,
    required this.education,
    required this.skills,
    required this.certifications,
    required this.onExperienceChanged,
    required this.onEducationChanged,
    required this.onSkillsChanged,
    required this.onCertificationsChanged,
  });

  @override
  ConsumerState<UserDataFormContent> createState() =>
      _UserDataFormContentState();
}

class _UserDataFormContentState extends ConsumerState<UserDataFormContent> {
  Future<void> _open(Future<void> Function() sheet) async {
    await sheet();
    // Previews read the controllers/lists — refresh once the editor closes.
    if (mounted) setState(() {});
  }

  /// Decision 1.4: "simpan" in a section sheet writes content edits back
  /// to the Career Bank immediately (edits/additions merge in; removals
  /// stay CV-only). The ✕ / back path skips this, so those edits live in
  /// the CV draft only. Silent — no snackbar on every save.
  void _persistEditsToBank() {
    final profile = UserProfile(
      fullName: widget.nameController.text,
      email: widget.emailController.text,
      phoneNumber: widget.phoneController.text,
      location: widget.locationController.text,
      birthDate: widget.birthDateController.text,
      gender: widget.genderController.text,
      experience: widget.experience,
      education: widget.education,
      skills: widget.skills,
      certifications: widget.certifications,
    );
    unawaited(ref.read(masterProfileProvider.notifier).mergeProfile(profile));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final bank = ref.watch(masterProfileProvider);
    final analysis = widget.tailoredResult?.analysis;

    return Padding(
      padding: const EdgeInsets.fromLTRB(32, 16, 32, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (analysis != null) ...[
            AnalisisAiCard(
              analysis: analysis,
              onTap: () => AnalysisSheet.show(context, analysis: analysis),
            ),
            const SizedBox(height: 28),
          ],
          Text(
            l10n.cvDataLabel,
            style: CleverTypography.label.copyWith(
              color: CleverColors.textSecondary,
            ),
          ),
          const SizedBox(height: 6),
          _RowsCard(rows: _buildRows(l10n, bank)),
          const SizedBox(height: 16),
          Text(
            l10n.reviewRowsHint,
            style: CleverTypography.bodySm.copyWith(
              color: CleverColors.textSecondary,
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  List<_RowSpec> _buildRows(AppLocalizations l10n, UserProfile? bank) {
    final contactPreview = [
      widget.nameController.text,
      widget.emailController.text,
    ].where((s) => s.trim().isNotEmpty).join(' · ');

    final summaryFirstLine = widget.summaryController.text.isEmpty
        ? ''
        : widget.summaryController.text.split('\n').first;

    final unusedExperiences = bank == null
        ? 0
        : CvBankMembership.unusedBankExperiences(bank.experience, widget.experience);
    final unusedEducation = bank == null
        ? 0
        : CvBankMembership.unusedBankEducation(bank.education, widget.education);
    final unusedCertifications = bank == null
        ? 0
        : CvBankMembership.unusedBankCertifications(
            bank.certifications,
            widget.certifications,
          );
    final unusedSkills = bank == null
        ? 0
        : CvBankMembership.unusedBankSkills(bank.skills, widget.skills);

    return [
      _RowSpec(
        icon: Icons.person_outline,
        title: l10n.personalInfo,
        preview: contactPreview.isEmpty ? l10n.sectionRowEmpty : contactPreview,
        onTap: () => _open(
          () => ReviewSheets.personalInfo(
            context,
            name: widget.nameController,
            email: widget.emailController,
            phone: widget.phoneController,
            location: widget.locationController,
            birthDate: widget.birthDateController,
            gender: widget.genderController,
            onSave: _persistEditsToBank,
          ),
        ),
      ),
      _RowSpec(
        icon: Icons.work_outline,
        title: l10n.workExperience,
        preview: _listPreview(
          l10n,
          widget.experience.length,
          unusedExperiences,
        ),
        onTap: () => _open(
          () => ReviewSheets.experience(
            context,
            experiences: widget.experience,
            onChanged: widget.onExperienceChanged,
            onSave: _persistEditsToBank,
          ),
        ),
      ),
      _RowSpec(
        icon: Icons.school_outlined,
        title: l10n.educationHistory,
        preview: _listPreview(l10n, widget.education.length, unusedEducation),
        onTap: () => _open(
          () => ReviewSheets.education(
            context,
            education: widget.education,
            onChanged: widget.onEducationChanged,
            onSave: _persistEditsToBank,
          ),
        ),
      ),
      _RowSpec(
        icon: Icons.card_membership,
        title: l10n.certificationsLicenses,
        preview: _listPreview(
          l10n,
          widget.certifications.length,
          unusedCertifications,
        ),
        onTap: () => _open(
          () => ReviewSheets.certifications(
            context,
            certifications: widget.certifications,
            onChanged: widget.onCertificationsChanged,
            onSave: _persistEditsToBank,
          ),
        ),
      ),
      _RowSpec(
        icon: Icons.lightbulb_outline,
        title: l10n.skills,
        preview: _listPreview(l10n, widget.skills.length, unusedSkills),
        onTap: () => _open(
          () => ReviewSheets.skills(
            context,
            skills: widget.skills,
            onChanged: widget.onSkillsChanged,
            onSave: _persistEditsToBank,
          ),
        ),
      ),
      _RowSpec(
        icon: Icons.description_outlined,
        title: l10n.professionalSummary,
        preview: summaryFirstLine.isEmpty
            ? l10n.summaryRowEmpty
            : summaryFirstLine,
        onTap: () => _open(
          () => ReviewSheets.summary(
            context,
            controller: widget.summaryController,
            onSave: _persistEditsToBank,
          ),
        ),
      ),
    ];
  }

  String _listPreview(AppLocalizations l10n, int used, int unusedBank) {
    if (used == 0 && unusedBank == 0) return l10n.sectionRowEmpty;
    return [
      if (used > 0) l10n.usedCount(used),
      if (unusedBank > 0) l10n.fromBankCount(unusedBank),
    ].join(' · ');
  }
}

class _RowSpec {
  const _RowSpec({
    required this.icon,
    required this.title,
    required this.preview,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String preview;
  final Future<void> Function() onTap;
}

class _RowsCard extends StatelessWidget {
  const _RowsCard({required this.rows});

  final List<_RowSpec> rows;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: CleverColors.surfaceSelected,
        borderRadius: BorderRadius.circular(CleverRadius.card),
      ),
      child: Material(
        color: Colors.transparent,
        child: Column(
          children: [
            for (var i = 0; i < rows.length; i++) ...[
              if (i > 0)
                const Divider(
                  height: 1,
                  thickness: 1,
                  color: CleverColors.borderSubtle,
                  indent: 20,
                  endIndent: 12,
                ),
              _buildRow(rows[i]),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildRow(_RowSpec spec) {
    return InkWell(
      onTap: spec.onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
        child: Row(
          children: [
            Icon(spec.icon, size: 24, color: CleverColors.textPrimary),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    spec.title,
                    style: CleverTypography.h4.copyWith(
                      color: CleverColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    spec.preview,
                    style: CleverTypography.bodySm.copyWith(
                      color: CleverColors.textSecondary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            const Icon(
              Icons.north_east_rounded,
              size: 20,
              color: CleverColors.textPrimary,
            ),
          ],
        ),
      ),
    );
  }
}
