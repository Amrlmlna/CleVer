import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../domain/entities/job_input.dart';
import '../../../core/utils/custom_snackbar.dart';
import '../../../core/services/analytics_service.dart';
import '../../../data/utils/data_error_mapper.dart';
import '../providers/cv_generation_provider.dart';
import '../providers/ocr_provider.dart';
import '../../profile/providers/profile_provider.dart';
import '../../drafts/providers/draft_provider.dart';
import '../../auth/widgets/email_verification_bottom_sheet.dart';
import '../../common/widgets/clever/clever_loading_screen.dart';
import '../../../core/providers/locale_provider.dart';
import 'package:clever/l10n/generated/app_localizations.dart';

class JobInputController extends AutoDisposeAsyncNotifier<void> {
  static const String _kDraftTitleKey = 'draft_job_title';
  static const String _kDraftCompanyKey = 'draft_job_company';
  static const String _kDraftDescKey = 'draft_job_desc';

  @override
  Future<void> build() async {}

  Future<Map<String, String>> loadDrafts() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      'title': prefs.getString(_kDraftTitleKey) ?? '',
      'company': prefs.getString(_kDraftCompanyKey) ?? '',
      'description': prefs.getString(_kDraftDescKey) ?? '',
    };
  }

  Future<void> saveDrafts({
    required String title,
    required String company,
    required String description,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kDraftTitleKey, title);
    await prefs.setString(_kDraftCompanyKey, company);
    await prefs.setString(_kDraftDescKey, description);
  }

  Future<void> clearDrafts() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kDraftTitleKey);
    await prefs.remove(_kDraftCompanyKey);
    await prefs.remove(_kDraftDescKey);
  }

  Future<void> submit({
    required BuildContext context,
    required String title,
    required String company,
    required String description,
  }) async {
    final l10n = AppLocalizations.of(context)!;
    final masterProfile = ref.read(masterProfileProvider);

    if (masterProfile == null) {
      CustomSnackBar.showWarning(context, l10n.completeProfileFirst);
      return;
    }

    // The tailoring screen can be dismissed early ("batal" or system back);
    // the push future reports that so a late result neither pops the
    // job-input page nor navigates on against a cancelled wait.
    var loadingVisible = true;
    var settled = false;
    final stageLabel = ValueNotifier<String>(l10n.aiTailoringResearchingCompany);
    Navigator.of(context)
        .push(
          PageRouteBuilder(
            pageBuilder: (context, animation, secondaryAnimation) =>
                CleverLoadingScreen(liveMessage: stageLabel),
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              return FadeTransition(opacity: animation, child: child);
            },
          ),
        )
        .then((_) {
          loadingVisible = false;
          // The route closed before the tailor settled — the user dismissed
          // via batal / system back (our own pop only happens post-settle).
          if (!settled) {
            unawaited(AnalyticsService().trackTailoringCancelled());
          }
          stageLabel.dispose();
        });

    unawaited(AnalyticsService().trackCvTailorStarted());

    try {
      final jobInput = JobInput(
        jobTitle: title,
        company: company.isNotEmpty ? company : null,
        jobDescription: description,
      );

      ref.read(cvCreationProvider.notifier).setJobInput(jobInput);

      final repository = ref.read(cvRepositoryProvider);
      final locale = ref.read(localeNotifierProvider);
      final creationState = ref.read(cvCreationProvider);

      final effectiveLocale =
          creationState.tailoringOptions.outputLanguage ?? locale.languageCode;

      ref.read(cvCreationProvider.notifier).setContentLocale(effectiveLocale);

      final tailoredResult = await repository.tailorProfile(
        masterProfile: masterProfile,
        jobInput: jobInput,
        locale: effectiveLocale,
        options: creationState.tailoringOptions,
        onStage: (stage) {
          final label = _mapTailorStage(stage, l10n);
          if (label != null && loadingVisible) {
            stageLabel.value = label;
          }
        },
      );

      unawaited(AnalyticsService().trackCvTailorSucceeded());
      settled = true;

      // Autosave (approved decision): the moment tailoring succeeds the
      // tailored state becomes a resumable draft — even when the loading
      // screen was dismissed early and nobody is watching.
      final creationNotifier = ref.read(cvCreationProvider.notifier);
      creationNotifier.setUserProfile(tailoredResult.profile);
      creationNotifier.setSummary(tailoredResult.summary);
      creationNotifier.setAnalysis(tailoredResult.analysis);
      await ref
          .read(draftsProvider.notifier)
          .saveFromState(ref.read(cvCreationProvider));

      if (context.mounted && loadingVisible) {
        Navigator.of(context).pop();
        await clearDrafts();
        if (context.mounted) {
          context.push('/create/user-data', extra: tailoredResult);
        }
      }
    } catch (e) {
      settled = true;
      unawaited(
        AnalyticsService().trackCvTailorFailed(
          reason: e is DataError
              ? (e.code ?? 'error')
              : e.runtimeType.toString(),
        ),
      );
      // A result arriving after "batal" is silently dropped — the user
      // already chose to stop waiting and their typed job input stays.
      if (context.mounted && loadingVisible) {
        Navigator.of(context).pop();
        if (e is DataError && e.code == 'email_not_verified') {
          EmailVerificationBottomSheet.show(context);
        } else {
          CustomSnackBar.showError(
            context,
            l10n.analyzeProfileError(e.toString()),
          );
        }
      }
    }
  }

  Future<void> scanJobPosting({
    required BuildContext context,
    required ImageSource source,
    required Function(JobInput) onFound,
  }) async {
    final ocrNotifier = ref.read(ocrProvider.notifier);
    var loadingVisible = false;

    final result = await ocrNotifier.scanJobPosting(
      source,
      onProcessingStart: () {
        loadingVisible = true;
        unawaited(
          _showOCRProcessingLoading(context).then((_) {
            loadingVisible = false;
          }),
        );
      },
    );

    // "batal" / system back on the loading screen already popped it — only
    // pop here when it is still up; the extracted data lands either way.
    if (loadingVisible && context.mounted) {
      Navigator.of(context).pop();
    }

    if (!context.mounted) return;
    _handleOCRResult(context, result, onFound);
  }

  Future<void> scanJobPostingFromPDF({
    required BuildContext context,
    required Function(JobInput) onFound,
  }) async {
    final ocrNotifier = ref.read(ocrProvider.notifier);
    var loadingVisible = false;

    final result = await ocrNotifier.scanJobPostingFromPDF(
      onProcessingStart: () {
        loadingVisible = true;
        unawaited(
          _showOCRProcessingLoading(context).then((_) {
            loadingVisible = false;
          }),
        );
      },
    );

    if (loadingVisible && context.mounted) {
      Navigator.of(context).pop();
    }

    if (!context.mounted) return;
    _handleOCRResult(context, result, onFound);
  }

  Future<void> _showOCRProcessingLoading(BuildContext context) {
    if (!context.mounted) return Future.value();
    final l10n = AppLocalizations.of(context)!;

    return Navigator.of(context).push(
      PageRouteBuilder(
        opaque: false,
        barrierDismissible: false,
        pageBuilder: (context, animation, secondaryAnimation) =>
            CleverLoadingScreen(
              messages: [
                l10n.ocrReadingDocument,
                l10n.ocrExtractingText,
                l10n.ocrReadingVacancy,
                l10n.ocrFilteringRequirements,
                l10n.ocrOrganizingData,
              ],
            ),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
      ),
    );
  }

  String? _mapTailorStage(String stage, AppLocalizations l10n) {
    return switch (stage) {
      'researching_company' => l10n.aiTailoringResearchingCompany,
      'analyzing_profile' => l10n.aiTailoringCheckingCareerBank,
      'writing_summary' => l10n.aiTailoringRewritingDescriptions,
      'tailoring_experience' => l10n.aiTailoringPickingRelevantHistory,
      'matching_skills' => l10n.aiTailoringMatchingKeywords,
      'checking_fit' => l10n.aiTailoringCheckingRecruiter,
      _ => null,
    };
  }

  void _handleOCRResult(
    BuildContext context,
    OCRResult result,
    Function(JobInput) onFound,
  ) {
    if (!context.mounted) return;
    final l10n = AppLocalizations.of(context)!;

    switch (result.status) {
      case OCRStatus.success:
        onFound(result.jobInput!);
        CustomSnackBar.showSuccess(context, l10n.jobExtractionSuccess);
      case OCRStatus.cancelled:
        break; // Just ignore cancellation
      case OCRStatus.noText:
        CustomSnackBar.showWarning(context, l10n.noTextFound);
      case OCRStatus.error:
        CustomSnackBar.showError(
          context,
          result.errorMessage ?? l10n.jobExtractionFailed,
        );
    }
  }
}

final jobInputControllerProvider =
    AutoDisposeAsyncNotifierProvider<JobInputController, void>(() {
      return JobInputController();
    });
