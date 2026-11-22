import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/clever/clever_colors.dart';
import '../../../../core/theme/clever/clever_dimensions.dart';
import '../../../../core/theme/clever/clever_typography.dart';
import '../../../../core/services/analytics_service.dart';
import '../../../../core/utils/custom_snackbar.dart';
import '../../../../domain/entities/user_profile.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../domain/entities/tailored_cv_result.dart';
import '../../../profile/providers/profile_provider.dart';
import '../../../profile/widgets/certification_bottom_sheet.dart';
import '../../../profile/widgets/certification_list_form.dart';
import '../../../profile/widgets/education_bottom_sheet.dart';
import '../../../profile/widgets/education_list_form.dart';
import '../../../profile/widgets/experience_bottom_sheet.dart';
import '../../../profile/widgets/experience_list_form.dart';
import '../../../profile/widgets/skills_bottom_sheet.dart';
import '../../../profile/widgets/skills_input_form.dart';
import '../review/add_from_bank.dart';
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
  /// Bumped whenever the draft lists change while a section sheet is open
  /// (tambah, picker, edits), so the sheet rebuilds with fresh lists — the
  /// forms mutate page state live, and page setState alone can't reach a
  /// route that is already open.
  final ValueNotifier<int> _sheetRevision = ValueNotifier(0);

  @override
  void dispose() {
    _sheetRevision.dispose();
    super.dispose();
  }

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

  // ---------- row taps ----------

  Future<void> _openPersonal() {
    unawaited(AnalyticsService().trackSectionSheetOpened(section: 'contact'));
    return _open(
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
    );
  }

  Future<void> _openSummary() {
    unawaited(AnalyticsService().trackSectionSheetOpened(section: 'summary'));
    return _open(
      () => ReviewSheets.summary(
        context,
        controller: widget.summaryController,
        onSave: _persistEditsToBank,
      ),
    );
  }

  Future<void> _openExperience() {
    final l10n = AppLocalizations.of(context)!;
    unawaited(
      AnalyticsService().trackSectionSheetOpened(section: 'experience'),
    );
    return _open(
      () => ReviewSheets.experience(
        context,
        refresh: _sheetRevision,
        contentBuilder: () => Column(
          children: [
            ExperienceListForm(
              experiences: widget.experience,
              onChanged: (v) {
                widget.onExperienceChanged(v);
                _sheetRevision.value++;
              },
              onAddOverride: () => TambahSheet.show(
                context,
                onPickFromBank: _pickExperienceFromBank,
                onCreateNew: _addNewExperience,
              ),
              removeConfirmTitle: l10n.removeFromCvTitle,
              removeConfirmAction: l10n.removeFromCvAction,
              onRemoveConfirmed: () => unawaited(
                AnalyticsService().trackCvItemRemoved(section: 'experience'),
              ),
            ),
            _bankOpenerIfAny(
              unused: _unusedExperienceCount(),
              onPick: _pickExperienceFromBank,
            ),
          ],
        ),
        onSave: _persistEditsToBank,
      ),
    );
  }

  Future<void> _openEducation() {
    final l10n = AppLocalizations.of(context)!;
    unawaited(
      AnalyticsService().trackSectionSheetOpened(section: 'education'),
    );
    return _open(
      () => ReviewSheets.education(
        context,
        refresh: _sheetRevision,
        contentBuilder: () => Column(
          children: [
            EducationListForm(
              education: widget.education,
              onChanged: (v) {
                widget.onEducationChanged(v);
                _sheetRevision.value++;
              },
              onAddOverride: () => TambahSheet.show(
                context,
                onPickFromBank: _pickEducationFromBank,
                onCreateNew: _addNewEducation,
              ),
              removeConfirmTitle: l10n.removeFromCvTitle,
              removeConfirmAction: l10n.removeFromCvAction,
              onRemoveConfirmed: () => unawaited(
                AnalyticsService().trackCvItemRemoved(section: 'education'),
              ),
            ),
            _bankOpenerIfAny(
              unused: _unusedEducationCount(),
              onPick: _pickEducationFromBank,
            ),
          ],
        ),
        onSave: _persistEditsToBank,
      ),
    );
  }

  Future<void> _openCertifications() {
    final l10n = AppLocalizations.of(context)!;
    unawaited(
      AnalyticsService().trackSectionSheetOpened(section: 'certifications'),
    );
    return _open(
      () => ReviewSheets.certifications(
        context,
        refresh: _sheetRevision,
        contentBuilder: () => Column(
          children: [
            CertificationListForm(
              certifications: widget.certifications,
              onChanged: (v) {
                widget.onCertificationsChanged(v);
                _sheetRevision.value++;
              },
              onAddOverride: () => TambahSheet.show(
                context,
                onPickFromBank: _pickCertificationsFromBank,
                onCreateNew: _addNewCertification,
              ),
              removeConfirmTitle: l10n.removeFromCvTitle,
              removeConfirmAction: l10n.removeFromCvAction,
              onRemoveConfirmed: () => unawaited(
                AnalyticsService().trackCvItemRemoved(section: 'certifications'),
              ),
            ),
            _bankOpenerIfAny(
              unused: _unusedCertificationsCount(),
              onPick: _pickCertificationsFromBank,
            ),
          ],
        ),
        onSave: _persistEditsToBank,
      ),
    );
  }

  Future<void> _openSkills() {
    unawaited(AnalyticsService().trackSectionSheetOpened(section: 'skills'));
    return _open(
      () => ReviewSheets.skills(
        context,
        refresh: _sheetRevision,
        contentBuilder: () => Column(
          children: [
            SkillsInputForm(
              skills: widget.skills,
              onChanged: (v) {
                widget.onSkillsChanged(v);
                _sheetRevision.value++;
              },
              onAddOverride: () => TambahSheet.show(
                context,
                onPickFromBank: _pickSkillsFromBank,
                onCreateNew: _addNewSkill,
              ),
              onRemoveConfirmed: () => unawaited(
                AnalyticsService().trackCvItemRemoved(section: 'skills'),
              ),
            ),
            _bankOpenerIfAny(
              unused: _unusedSkillsCount(),
              onPick: _pickSkillsFromBank,
            ),
            const SizedBox(height: 24),
          ],
        ),
        onSave: _persistEditsToBank,
      ),
    );
  }

  // ---------- tambah: buat baru (dedup mirrors the shared forms) ----------

  Future<void> _addNewExperience() async {
    final result = await ExperienceBottomSheet.show(context);
    if (result == null) return;
    final isDuplicate = widget.experience.any(
      (e) =>
          e.jobTitle.toLowerCase() == result.jobTitle.toLowerCase() &&
          e.companyName.toLowerCase() == result.companyName.toLowerCase() &&
          e.startDate == result.startDate,
    );
    if (isDuplicate) {
      if (!mounted) return;
      CustomSnackBar.showWarning(
        context,
        AppLocalizations.of(context)!.cvDataExists,
      );
      return;
    }
    widget.onExperienceChanged([...widget.experience, result]);
    _sheetRevision.value++;
    unawaited(
      AnalyticsService().trackCvManualItemCreated(section: 'experience'),
    );
    if (mounted) setState(() {});
  }

  Future<void> _addNewEducation() async {
    final result = await EducationBottomSheet.show(context);
    if (result == null) return;
    final isDuplicate = widget.education.any(
      (e) =>
          e.schoolName.toLowerCase() == result.schoolName.toLowerCase() &&
          e.degree.toLowerCase() == result.degree.toLowerCase(),
    );
    if (isDuplicate) {
      if (!mounted) return;
      CustomSnackBar.showWarning(
        context,
        AppLocalizations.of(context)!.cvDataExists,
      );
      return;
    }
    widget.onEducationChanged([...widget.education, result]);
    _sheetRevision.value++;
    unawaited(
      AnalyticsService().trackCvManualItemCreated(section: 'education'),
    );
    if (mounted) setState(() {});
  }

  Future<void> _addNewCertification() async {
    final result = await CertificationBottomSheet.show(context);
    if (result == null) return;
    final isDuplicate = widget.certifications.any(
      (c) =>
          c.name.toLowerCase() == result.name.toLowerCase() &&
          c.issuer.toLowerCase() == result.issuer.toLowerCase(),
    );
    if (isDuplicate) {
      if (!mounted) return;
      CustomSnackBar.showWarning(
        context,
        AppLocalizations.of(context)!.cvDataExists,
      );
      return;
    }
    widget.onCertificationsChanged([...widget.certifications, result]);
    _sheetRevision.value++;
    unawaited(
      AnalyticsService().trackCvManualItemCreated(section: 'certifications'),
    );
    if (mounted) setState(() {});
  }

  Future<void> _addNewSkill() async {
    final result = await SkillsBottomSheet.show(context, widget.skills);
    if (result == null) return;
    if (CvBankMembership.containsSkill(widget.skills, result)) {
      if (!mounted) return;
      CustomSnackBar.showWarning(
        context,
        AppLocalizations.of(context)!.cvDataExists,
      );
      return;
    }
    widget.onSkillsChanged([...widget.skills, result]);
    _sheetRevision.value++;
    unawaited(AnalyticsService().trackCvManualItemCreated(section: 'skills'));
    if (mounted) setState(() {});
  }

  // ---------- tambah: dari career bank ----------

  Future<void> _pickExperienceFromBank() async {
    final bank =
        ref.read(masterProfileProvider)?.experience ?? const <Experience>[];
    await BankPickerSheet.show<Experience>(
      context,
      bank: bank,
      isUsed: (b) => CvBankMembership.containsExperience(widget.experience, b),
      titleOf: (b) => b.jobTitle,
      metaOf: (b) => [
        if (b.companyName.trim().isNotEmpty) b.companyName,
        if (b.startDate.trim().isNotEmpty)
          ((b.endDate?.trim().isNotEmpty ?? false))
              ? '${b.startDate} – ${b.endDate}'
              : b.startDate,
      ].join(' · '),
      emptyMessage: bank.isEmpty
          ? AppLocalizations.of(context)!.pickerEmptyBank
          : AppLocalizations.of(context)!.pickerAllUsed,
      onCreateNew: bank.isEmpty ? _addNewExperience : null,
      onCommit: (picked) {
        widget.onExperienceChanged([...widget.experience, ...picked]);
        _sheetRevision.value++;
        unawaited(
          AnalyticsService().trackCvItemAddedFromBank(
            section: 'experience',
            count: picked.length,
          ),
        );
      },
    );
    if (mounted) setState(() {});
  }

  Future<void> _pickEducationFromBank() async {
    final bank =
        ref.read(masterProfileProvider)?.education ?? const <Education>[];
    await BankPickerSheet.show<Education>(
      context,
      bank: bank,
      isUsed: (b) => CvBankMembership.containsEducation(widget.education, b),
      titleOf: (b) => b.schoolName,
      metaOf: (b) => [
        if (b.degree.trim().isNotEmpty) b.degree,
        if (b.startDate.trim().isNotEmpty)
          ((b.endDate?.trim().isNotEmpty ?? false))
              ? '${b.startDate} – ${b.endDate}'
              : b.startDate,
      ].join(' · '),
      emptyMessage: bank.isEmpty
          ? AppLocalizations.of(context)!.pickerEmptyBank
          : AppLocalizations.of(context)!.pickerAllUsed,
      onCreateNew: bank.isEmpty ? _addNewEducation : null,
      onCommit: (picked) {
        widget.onEducationChanged([...widget.education, ...picked]);
        _sheetRevision.value++;
        unawaited(
          AnalyticsService().trackCvItemAddedFromBank(
            section: 'education',
            count: picked.length,
          ),
        );
      },
    );
    if (mounted) setState(() {});
  }

  Future<void> _pickCertificationsFromBank() async {
    final bank = ref.read(masterProfileProvider)?.certifications ??
        const <Certification>[];
    await BankPickerSheet.show<Certification>(
      context,
      bank: bank,
      isUsed: (b) =>
          CvBankMembership.containsCertification(widget.certifications, b),
      titleOf: (b) => b.name,
      metaOf: (b) =>
          [if (b.issuer.trim().isNotEmpty) b.issuer, '${b.date.year}']
              .join(' · '),
      emptyMessage: bank.isEmpty
          ? AppLocalizations.of(context)!.pickerEmptyBank
          : AppLocalizations.of(context)!.pickerAllUsed,
      onCreateNew: bank.isEmpty ? _addNewCertification : null,
      onCommit: (picked) {
        widget.onCertificationsChanged([...widget.certifications, ...picked]);
        _sheetRevision.value++;
        unawaited(
          AnalyticsService().trackCvItemAddedFromBank(
            section: 'certifications',
            count: picked.length,
          ),
        );
      },
    );
    if (mounted) setState(() {});
  }

  Future<void> _pickSkillsFromBank() async {
    final bank = ref.read(masterProfileProvider)?.skills ?? const <Skill>[];
    await BankPickerSheet.show<Skill>(
      context,
      bank: bank,
      isUsed: (b) => CvBankMembership.containsSkill(widget.skills, b),
      titleOf: (b) => b.name,
      metaOf: (_) => '',
      emptyMessage: bank.isEmpty
          ? AppLocalizations.of(context)!.pickerEmptyBank
          : AppLocalizations.of(context)!.pickerAllUsed,
      onCreateNew: bank.isEmpty ? _addNewSkill : null,
      onCommit: (picked) {
        widget.onSkillsChanged([...widget.skills, ...picked]);
        _sheetRevision.value++;
        unawaited(
          AnalyticsService().trackCvItemAddedFromBank(
            section: 'skills',
            count: picked.length,
          ),
        );
      },
    );
    if (mounted) setState(() {});
  }

  // ---------- counts + opener card ----------

  int _unusedExperienceCount() {
    final bank = ref.read(masterProfileProvider);
    return bank == null
        ? 0
        : CvBankMembership.unusedBankExperiences(bank.experience, widget.experience);
  }

  int _unusedEducationCount() {
    final bank = ref.read(masterProfileProvider);
    return bank == null
        ? 0
        : CvBankMembership.unusedBankEducation(bank.education, widget.education);
  }

  int _unusedCertificationsCount() {
    final bank = ref.read(masterProfileProvider);
    return bank == null
        ? 0
        : CvBankMembership.unusedBankCertifications(
            bank.certifications,
            widget.certifications,
          );
  }

  int _unusedSkillsCount() {
    final bank = ref.read(masterProfileProvider);
    return bank == null
        ? 0
        : CvBankMembership.unusedBankSkills(bank.skills, widget.skills);
  }

  /// "dari career bank · n entry belum dipakai" opener under the entries
  /// (staging 782:1500). Hidden while nothing is unused — v1 membership
  /// semantics mean that is the initial state until something is removed.
  Widget _bankOpenerIfAny({
    required int unused,
    required Future<void> Function() onPick,
  }) {
    if (unused <= 0) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context)!;
    return Column(
      children: [
        const SizedBox(height: 24),
        GestureDetector(
          onTap: () async => onPick(),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
            decoration: BoxDecoration(
              color: CleverColors.surfaceSelected,
              borderRadius: BorderRadius.circular(CleverRadius.field),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.tambahFromBank,
                        style: CleverTypography.h4.copyWith(
                          color: CleverColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        l10n.pickerOpenerCount(unused),
                        style: CleverTypography.bodySm.copyWith(
                          color: CleverColors.textSecondary,
                        ),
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
        ),
      ],
    );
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
              onTap: () {
                AnalyticsService().trackAnalysisReopened();
                AnalysisSheet.show(context, analysis: analysis);
              },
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
        onTap: _openPersonal,
      ),
      _RowSpec(
        icon: Icons.work_outline,
        title: l10n.workExperience,
        preview: _listPreview(l10n, widget.experience.length, unusedExperiences),
        onTap: _openExperience,
      ),
      _RowSpec(
        icon: Icons.school_outlined,
        title: l10n.educationHistory,
        preview: _listPreview(l10n, widget.education.length, unusedEducation),
        onTap: _openEducation,
      ),
      _RowSpec(
        icon: Icons.card_membership,
        title: l10n.certificationsLicenses,
        preview: _listPreview(
          l10n,
          widget.certifications.length,
          unusedCertifications,
        ),
        onTap: _openCertifications,
      ),
      _RowSpec(
        icon: Icons.lightbulb_outline,
        title: l10n.skills,
        preview: _listPreview(l10n, widget.skills.length, unusedSkills),
        onTap: _openSkills,
      ),
      _RowSpec(
        icon: Icons.description_outlined,
        title: l10n.professionalSummary,
        preview: summaryFirstLine.isEmpty
            ? l10n.summaryRowEmpty
            : summaryFirstLine,
        onTap: _openSummary,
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
