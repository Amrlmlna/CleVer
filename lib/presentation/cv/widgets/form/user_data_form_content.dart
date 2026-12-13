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

/// Sections of the CV review screen that can write manual edits back to the
/// Career Bank when the user taps "simpan".
enum ReviewProfileSection { contact, experience, education, certifications, skills }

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
  final ValueChanged<ReviewProfileSection>? onSaveSectionToBank;
  final Future<void> Function()? onDraftChanged;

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
    this.onSaveSectionToBank,
    this.onDraftChanged,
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
    if (mounted) {
      setState(() {});
      if (widget.onDraftChanged != null) {
        unawaited(widget.onDraftChanged!());
      }
    }
  }

  /// Decision 1.4: "simpan" in a section sheet writes ONLY that section's
  /// manual content edits back to the Career Bank (edits/additions merge in;
  /// removals stay CV-only). Summary is CV-draft-only. The ✕ / back path
  /// skips this so those edits live in the CV draft only.
  void _persistSectionToBank(ReviewProfileSection section) {
    widget.onSaveSectionToBank?.call(section);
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
        onSave: () => _persistSectionToBank(ReviewProfileSection.contact),
      ),
    );
  }

  Future<void> _openSummary() {
    unawaited(AnalyticsService().trackSectionSheetOpened(section: 'summary'));
    return _open(
      () => ReviewSheets.summary(
        context,
        controller: widget.summaryController,
      ),
    );
  }

  Future<void> _openSectionSheet({
    required ReviewProfileSection sectionKey,
    required String section,
    required Future<void> Function(
      Widget Function() contentBuilder,
      VoidCallback onSave,
    )
    openSheet,
    required Widget Function() formBuilder,
    required int Function() unusedCount,
    required Future<void> Function() onPickFromBank,
    double bottomSpacing = 0,
  }) {
    unawaited(AnalyticsService().trackSectionSheetOpened(section: section));
    return _open(
      () => openSheet(
        () => Column(
          children: [
            formBuilder(),
            _bankOpenerIfAny(unused: unusedCount(), onPick: onPickFromBank),
            if (bottomSpacing > 0) SizedBox(height: bottomSpacing),
          ],
        ),
        () => _persistSectionToBank(sectionKey),
      ),
    );
  }

  Future<void> _openExperience() {
    final l10n = AppLocalizations.of(context)!;
    return _openSectionSheet(
      sectionKey: ReviewProfileSection.experience,
      section: 'experience',
      openSheet: (contentBuilder, onSave) => ReviewSheets.experience(
        context,
        refresh: _sheetRevision,
        contentBuilder: contentBuilder,
        onSave: onSave,
      ),
      formBuilder: () => ExperienceListForm(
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
      unusedCount: () => _unusedCount(
        (b) => b.experience,
        CvBankMembership.unusedBankExperiences,
        widget.experience,
      ),
      onPickFromBank: _pickExperienceFromBank,
    );
  }

  Future<void> _openEducation() {
    final l10n = AppLocalizations.of(context)!;
    return _openSectionSheet(
      sectionKey: ReviewProfileSection.education,
      section: 'education',
      openSheet: (contentBuilder, onSave) => ReviewSheets.education(
        context,
        refresh: _sheetRevision,
        contentBuilder: contentBuilder,
        onSave: onSave,
      ),
      formBuilder: () => EducationListForm(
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
      unusedCount: () => _unusedCount(
        (b) => b.education,
        CvBankMembership.unusedBankEducation,
        widget.education,
      ),
      onPickFromBank: _pickEducationFromBank,
    );
  }

  Future<void> _openCertifications() {
    final l10n = AppLocalizations.of(context)!;
    return _openSectionSheet(
      sectionKey: ReviewProfileSection.certifications,
      section: 'certifications',
      openSheet: (contentBuilder, onSave) => ReviewSheets.certifications(
        context,
        refresh: _sheetRevision,
        contentBuilder: contentBuilder,
        onSave: onSave,
      ),
      formBuilder: () => CertificationListForm(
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
      unusedCount: () => _unusedCount(
        (b) => b.certifications,
        CvBankMembership.unusedBankCertifications,
        widget.certifications,
      ),
      onPickFromBank: _pickCertificationsFromBank,
    );
  }

  Future<void> _openSkills() {
    return _openSectionSheet(
      sectionKey: ReviewProfileSection.skills,
      section: 'skills',
      openSheet: (contentBuilder, onSave) => ReviewSheets.skills(
        context,
        refresh: _sheetRevision,
        contentBuilder: contentBuilder,
        onSave: onSave,
      ),
      formBuilder: () => SkillsInputForm(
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
        onRemoveConfirmed: () =>
            unawaited(AnalyticsService().trackCvItemRemoved(section: 'skills')),
      ),
      unusedCount: () => _unusedCount(
        (b) => b.skills,
        CvBankMembership.unusedBankSkills,
        widget.skills,
      ),
      onPickFromBank: _pickSkillsFromBank,
      bottomSpacing: 24,
    );
  }

  // ---------- tambah: buat baru (dedup aligned with CvBankMembership) ----------

  Future<void> _addNewItem<T>({
    required String section,
    required Future<T?> Function() openSheet,
    required List<T> current,
    required bool Function(List<T>, T) contains,
    required ValueChanged<List<T>> onChanged,
  }) async {
    final result = await openSheet();
    if (result == null) return;
    if (contains(current, result)) {
      if (!mounted) return;
      CustomSnackBar.showWarning(
        context,
        AppLocalizations.of(context)!.cvDataExists,
      );
      return;
    }
    onChanged([...current, result]);
    _sheetRevision.value++;
    unawaited(AnalyticsService().trackCvManualItemCreated(section: section));
    if (mounted) setState(() {});
  }

  Future<void> _addNewExperience() => _addNewItem<Experience>(
    section: 'experience',
    openSheet: () => ExperienceBottomSheet.show(context),
    current: widget.experience,
    contains: CvBankMembership.containsExperience,
    onChanged: widget.onExperienceChanged,
  );

  Future<void> _addNewEducation() => _addNewItem<Education>(
    section: 'education',
    openSheet: () => EducationBottomSheet.show(context),
    current: widget.education,
    contains: CvBankMembership.containsEducation,
    onChanged: widget.onEducationChanged,
  );

  Future<void> _addNewCertification() => _addNewItem<Certification>(
    section: 'certifications',
    openSheet: () => CertificationBottomSheet.show(context),
    current: widget.certifications,
    contains: CvBankMembership.containsCertification,
    onChanged: widget.onCertificationsChanged,
  );

  Future<void> _addNewSkill() => _addNewItem<Skill>(
    section: 'skills',
    openSheet: () => SkillsBottomSheet.show(context, widget.skills),
    current: widget.skills,
    contains: CvBankMembership.containsSkill,
    onChanged: widget.onSkillsChanged,
  );

  // ---------- tambah: dari career bank ----------

  Future<void> _pickFromBank<T>({
    required String section,
    required List<T> bank,
    required List<T> current,
    required bool Function(List<T>, T) contains,
    required String Function(T) titleOf,
    required String Function(T) metaOf,
    required VoidCallback onCreateNew,
    required ValueChanged<List<T>> onChanged,
  }) async {
    await BankPickerSheet.show<T>(
      context,
      bank: bank,
      isUsed: (b) => contains(current, b),
      titleOf: titleOf,
      metaOf: metaOf,
      emptyMessage: bank.isEmpty
          ? AppLocalizations.of(context)!.pickerEmptyBank
          : AppLocalizations.of(context)!.pickerAllUsed,
      onCreateNew: bank.isEmpty ? onCreateNew : null,
      onCommit: (picked) {
        onChanged([...current, ...picked]);
        _sheetRevision.value++;
        unawaited(
          AnalyticsService().trackCvItemAddedFromBank(
            section: section,
            count: picked.length,
          ),
        );
      },
    );
    if (mounted) setState(() {});
  }

  String _formatPeriod(String startDate, String? endDate) {
    if (startDate.trim().isEmpty) return '';
    return (endDate?.trim().isNotEmpty ?? false)
        ? '$startDate – $endDate'
        : startDate;
  }

  Future<void> _pickExperienceFromBank() => _pickFromBank<Experience>(
    section: 'experience',
    bank: ref.read(masterProfileProvider)?.experience ?? const <Experience>[],
    current: widget.experience,
    contains: CvBankMembership.containsExperience,
    titleOf: (b) => b.jobTitle,
    metaOf: (b) => [
      if (b.companyName.trim().isNotEmpty) b.companyName,
      if (b.startDate.trim().isNotEmpty) _formatPeriod(b.startDate, b.endDate),
    ].join(' · '),
    onCreateNew: _addNewExperience,
    onChanged: widget.onExperienceChanged,
  );

  Future<void> _pickEducationFromBank() => _pickFromBank<Education>(
    section: 'education',
    bank: ref.read(masterProfileProvider)?.education ?? const <Education>[],
    current: widget.education,
    contains: CvBankMembership.containsEducation,
    titleOf: (b) => b.schoolName,
    metaOf: (b) => [
      if (b.degree.trim().isNotEmpty) b.degree,
      if (b.startDate.trim().isNotEmpty) _formatPeriod(b.startDate, b.endDate),
    ].join(' · '),
    onCreateNew: _addNewEducation,
    onChanged: widget.onEducationChanged,
  );

  Future<void> _pickCertificationsFromBank() => _pickFromBank<Certification>(
    section: 'certifications',
    bank:
        ref.read(masterProfileProvider)?.certifications ??
        const <Certification>[],
    current: widget.certifications,
    contains: CvBankMembership.containsCertification,
    titleOf: (b) => b.name,
    metaOf: (b) =>
        [if (b.issuer.trim().isNotEmpty) b.issuer, '${b.date.year}'].join(' · '),
    onCreateNew: _addNewCertification,
    onChanged: widget.onCertificationsChanged,
  );

  Future<void> _pickSkillsFromBank() => _pickFromBank<Skill>(
    section: 'skills',
    bank: ref.read(masterProfileProvider)?.skills ?? const <Skill>[],
    current: widget.skills,
    contains: CvBankMembership.containsSkill,
    titleOf: (b) => b.name,
    metaOf: (_) => '',
    onCreateNew: _addNewSkill,
    onChanged: widget.onSkillsChanged,
  );

  // ---------- counts + opener card ----------

  int _unusedCount<T>(
    List<T> Function(UserProfile) bankOf,
    int Function(List<T>, List<T>) countUnused,
    List<T> used, [
    UserProfile? bankOverride,
  ]) {
    final bank = bankOverride ?? ref.read(masterProfileProvider);
    return bank == null ? 0 : countUnused(bankOf(bank), used);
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
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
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

    final unusedExperiences = _unusedCount(
      (b) => b.experience,
      CvBankMembership.unusedBankExperiences,
      widget.experience,
      bank,
    );
    final unusedEducation = _unusedCount(
      (b) => b.education,
      CvBankMembership.unusedBankEducation,
      widget.education,
      bank,
    );
    final unusedCertifications = _unusedCount(
      (b) => b.certifications,
      CvBankMembership.unusedBankCertifications,
      widget.certifications,
      bank,
    );
    final unusedSkills = _unusedCount(
      (b) => b.skills,
      CvBankMembership.unusedBankSkills,
      widget.skills,
      bank,
    );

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
