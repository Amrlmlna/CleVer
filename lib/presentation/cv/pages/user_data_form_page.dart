import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../domain/entities/user_profile.dart';
import '../providers/cv_generation_provider.dart';
import '../../drafts/providers/draft_provider.dart';
import '../../profile/providers/profile_provider.dart';
import '../widgets/form/user_data_form_content.dart';
import '../widgets/review/analysis_sheet.dart';
import '../widgets/review/review_sheets.dart';
import '../../../core/utils/custom_snackbar.dart';
import '../../../core/theme/clever/clever_colors.dart';
import '../../../core/theme/clever/clever_dimensions.dart';
import '../../../core/theme/clever/clever_typography.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../common/widgets/clever/clever_button.dart';
import '../../common/widgets/clever_page_scaffold.dart';

import '../../../domain/entities/tailored_cv_result.dart';
import '../../auth/utils/auth_guard.dart';
import '../../../core/services/analytics_service.dart';

/// The redesigned "tinjau data" screen (staging 777:927): header band,
/// job subtitle, plum analysis card + flat section rows, and the
/// "lanjut: pilih template" action bar. Editors live in sheets, so the
/// old Form-level validators are enforced manually in [_submit].
class UserDataFormPage extends ConsumerStatefulWidget {
  final TailoredCVResult? tailoredResult;
  const UserDataFormPage({super.key, this.tailoredResult});

  @override
  ConsumerState<UserDataFormPage> createState() => _UserDataFormPageState();
}

class _UserDataFormPageState extends ConsumerState<UserDataFormPage> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _locationController = TextEditingController();
  final _birthDateController = TextEditingController();
  final _genderController = TextEditingController();

  final _summaryController = TextEditingController();

  List<Experience> _experience = [];
  List<Education> _education = [];
  List<Skill> _skills = [];
  List<Certification> _certifications = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      AnalyticsService().trackGrowth('cv_data_review_viewed');
      final masterProfile = ref.read(masterProfileProvider);
      final creationState = ref.read(cvCreationProvider);

      final profileToUse = widget.tailoredResult?.profile ?? masterProfile;
      final isTailored = widget.tailoredResult != null;

      if (profileToUse != null && _nameController.text.isEmpty) {
        setState(() {
          _nameController.text = profileToUse.fullName;
          _emailController.text = profileToUse.email;
          _phoneController.text = profileToUse.phoneNumber ?? '';
          _locationController.text = profileToUse.location ?? '';
          _birthDateController.text = profileToUse.birthDate ?? '';
          _genderController.text = profileToUse.gender ?? '';

          _experience = List<Experience>.from(profileToUse.experience);
          _education = List<Education>.from(profileToUse.education);
          _skills = List<Skill>.from(profileToUse.skills);
          _certifications = List<Certification>.from(
            profileToUse.certifications,
          );
        });

        final initialSummary =
            widget.tailoredResult?.summary ?? creationState.summary;
        if (initialSummary != null) {
          _summaryController.text = initialSummary;
        }

        CustomSnackBar.showSuccess(
          context,
          isTailored
              ? AppLocalizations.of(context)!.reviewedByAI
              : AppLocalizations.of(context)!.autoFillFromMaster,
        );

        // The analysis sheet auto-opens only on fresh tailoring — a draft
        // resume carries fromDraft and the card covers reopening.
        final analysis = widget.tailoredResult?.analysis;
        if (analysis != null && !(widget.tailoredResult?.fromDraft ?? false)) {
          AnalyticsService().trackAnalysisSheetShown(staged: true);
          AnalysisSheet.show(context, analysis: analysis, stagedLoading: true);
        }
      }
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _locationController.dispose();
    _birthDateController.dispose();
    _genderController.dispose();
    _summaryController.dispose();
    super.dispose();
  }

  UserProfile _buildCurrentProfile({bool applyDefaultSkills = false}) {
    return UserProfile(
      fullName: _nameController.text,
      email: _emailController.text,
      phoneNumber: _phoneController.text,
      location: _locationController.text,
      birthDate: _birthDateController.text,
      gender: _genderController.text,
      experience: _experience,
      education: _education,
      skills: _skills.isNotEmpty || !applyDefaultSkills
          ? _skills
          : const [
              Skill(name: 'Leadership', category: SkillCategory.soft),
              Skill(name: 'Communication', category: SkillCategory.soft),
            ],
      certifications: _certifications,
      photoUrl:
          ref.read(cvCreationProvider).userProfile?.photoUrl ??
          ref.read(masterProfileProvider)?.photoUrl,
    );
  }

  List<T> _changedItems<T>(List<T> current, List<T>? baseline) {
    if (baseline == null) return current;
    return current.where((item) => !baseline.contains(item)).toList();
  }

  void _persistSectionToBank(ReviewProfileSection section) {
    final notifier = ref.read(masterProfileProvider.notifier);
    final current = ref.read(masterProfileProvider);
    final draft = _buildCurrentProfile();
    final baseline = widget.tailoredResult?.profile;

    if (current == null) {
      unawaited(notifier.saveProfile(draft));
      return;
    }

    switch (section) {
      case ReviewProfileSection.contact:
        final updated = current.copyWith(
          fullName: draft.fullName.trim().isNotEmpty
              ? draft.fullName
              : current.fullName,
          email: draft.email.trim().isNotEmpty ? draft.email : current.email,
          phoneNumber: draft.phoneNumber,
          location: draft.location,
          birthDate: draft.birthDate,
          gender: draft.gender,
        );
        if (updated != current) unawaited(notifier.saveProfile(updated));
      case ReviewProfileSection.experience:
        final changed = _changedItems(_experience, baseline?.experience);
        if (changed.isEmpty) return;
        unawaited(
          notifier.mergeProfile(
            current.copyWith(experience: changed),
            preferIncomingOnIdMatch: true,
          ),
        );
      case ReviewProfileSection.education:
        final changed = _changedItems(_education, baseline?.education);
        if (changed.isEmpty) return;
        unawaited(
          notifier.mergeProfile(
            current.copyWith(education: changed),
            preferIncomingOnIdMatch: true,
          ),
        );
      case ReviewProfileSection.certifications:
        final changed = _changedItems(
          _certifications,
          baseline?.certifications,
        );
        if (changed.isEmpty) return;
        unawaited(
          notifier.mergeProfile(
            current.copyWith(certifications: changed),
            preferIncomingOnIdMatch: true,
          ),
        );
      case ReviewProfileSection.skills:
        final changed = _changedItems(_skills, baseline?.skills);
        if (changed.isEmpty) return;
        unawaited(
          notifier.mergeProfile(
            current.copyWith(skills: changed),
            preferIncomingOnIdMatch: true,
          ),
        );
    }
  }

  Future<void> _syncDraft({UserProfile? profileOverride}) async {
    final profile = profileOverride ?? _buildCurrentProfile();
    final summary = _summaryController.text;
    final current = ref.read(cvCreationProvider);
    if (current.userProfile == profile && current.summary == summary) {
      return;
    }

    final notifier = ref.read(cvCreationProvider.notifier);
    notifier.setUserProfile(profile);
    notifier.setSummary(summary);
    await ref
        .read(draftsProvider.notifier)
        .saveFromState(ref.read(cvCreationProvider));
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context)!;

    // The editors moved into sheets, so the old in-Form validators no
    // longer see them — enforce the same rules (contact + summary) here
    // and reopen the offending sheet.
    if (_nameController.text.trim().isEmpty ||
        _emailController.text.trim().isEmpty) {
      CustomSnackBar.showWarning(context, l10n.requiredField);
      await ReviewSheets.personalInfo(
        context,
        name: _nameController,
        email: _emailController,
        phone: _phoneController,
        location: _locationController,
        birthDate: _birthDateController,
        gender: _genderController,
        onSave: () => _persistSectionToBank(ReviewProfileSection.contact),
      );
      if (mounted) {
        setState(() {});
        await _syncDraft();
      }
      return;
    }
    if (_summaryController.text.trim().isEmpty) {
      CustomSnackBar.showWarning(context, l10n.summaryEmpty);
      await ReviewSheets.summary(
        context,
        controller: _summaryController,
      );
      if (mounted) {
        setState(() {});
        await _syncDraft();
      }
      return;
    }

    final profile = _buildCurrentProfile(applyDefaultSkills: true);
    await _syncDraft(profileOverride: profile);

    if (mounted) {
      if (!AuthGuard.check(
        context,
        featureTitle: AppLocalizations.of(context)!.authWallSelectTemplate,
        featureDescription: AppLocalizations.of(
          context,
        )!.authWallSelectTemplateDesc,
      ))
        return;
      context.push('/create/style-selection');
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final jobInput = ref.watch(cvCreationProvider).jobInput;
    final subtitle = (jobInput?.jobTitle.isNotEmpty ?? false)
        ? (jobInput?.company?.isNotEmpty ?? false)
              ? l10n.reviewForJob(jobInput!.jobTitle, jobInput.company!)
              : l10n.reviewForJobTitleOnly(jobInput!.jobTitle)
        : null;

    return CleverPageScaffold(
      title: l10n.reviewData,
      showBack: true,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (subtitle != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                CleverSpacing.space24,
                CleverSpacing.space12,
                CleverSpacing.space24,
                0,
              ),
              child: Text(
                subtitle,
                style: CleverTypography.bodySm.copyWith(
                  color: CleverColors.textSecondary,
                ),
              ),
            ),
          Expanded(
            child: SingleChildScrollView(
              child: UserDataFormContent(
                tailoredResult: widget.tailoredResult,
                nameController: _nameController,
                emailController: _emailController,
                phoneController: _phoneController,
                locationController: _locationController,
                summaryController: _summaryController,
                birthDateController: _birthDateController,
                genderController: _genderController,
                experience: _experience,
                education: _education,
                skills: _skills,
                certifications: _certifications,
                onExperienceChanged: (val) => setState(() => _experience = val),
                onEducationChanged: (val) => setState(() => _education = val),
                onSkillsChanged: (val) => setState(() => _skills = val),
                onCertificationsChanged: (val) =>
                    setState(() => _certifications = val),
                onSaveSectionToBank: _persistSectionToBank,
                onDraftChanged: _syncDraft,
              ),
            ),
          ),
        ],
      ),
      bottomBarPadding: const EdgeInsets.all(CleverSpacing.space24),
      bottomBar: CleverButton(
        label: l10n.continueChooseTemplate,
        onTap: _submit,
      ),
    );
  }
}
