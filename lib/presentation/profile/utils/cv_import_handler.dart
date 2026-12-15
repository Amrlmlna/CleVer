import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';
import '../../../core/services/analytics_service.dart';
import '../../../domain/entities/user_profile.dart';
import '../providers/cv_import_provider.dart';
import '../../common/widgets/clever/clever_import_loading_screen.dart';
import '../../common/widgets/clever/clever_media_sheet.dart';
import '../../../core/utils/custom_snackbar.dart';
import '../../auth/utils/auth_guard.dart';
import '../widgets/import_success_bottom_sheet.dart';
import 'package:clever/l10n/generated/app_localizations.dart';

class CVImportHandler {
  static void showImportDialog({
    required BuildContext context,
    required WidgetRef ref,
    required Function(UserProfile) onImportSuccess,
    String surface = 'career_bank',
  }) {
    final l10n = AppLocalizations.of(context)!;
    if (!AuthGuard.check(context, featureTitle: l10n.importFromCV)) return;

    showCleverMediaSheet(
      context,
      title: l10n.importCVTitle,
      subtitle: l10n.importCVMessage,
      onPickImage: (source) => importFromImage(
        context,
        ref,
        source,
        onImportSuccess,
        surface: surface,
      ),
      onPickFile: () =>
          importFromPDF(context, ref, onImportSuccess, surface: surface),
    );
  }

  /// Shows the staging import loading screen and runs [import]. Returns the
  /// import result; "batal" on the loading screen only dismisses it - the
  /// import keeps running and its result is still reported.
  static Future<CVImportState> _runImport(
    BuildContext context,
    String surface,
    String source,
    Future<CVImportState> Function(
      VoidCallback onProcessingStart,
      VoidCallback onReadError,
    )
    import,
  ) async {
    CleverImportLoadingHandle? loading;

    final analytics = AnalyticsService();
    final fields = <String, Object>{
      'import_attempt_id': const Uuid().v4(),
      'surface': surface,
      'source': source,
    };
    final timer = Stopwatch()..start();
    var outcome = 'error';
    var readError = false;
    analytics.trackGrowth('cv_import_started', fields);
    try {
      final result = await import(() {
        if (loading != null || !context.mounted) return;
        final l10n = AppLocalizations.of(context)!;
        loading = CleverImportLoadingScreen.push(
          context,
          messages: [
            l10n.importCvReading,
            l10n.importCvExtractingHistory,
            l10n.importCvDetectingSkills,
            l10n.importCvFillingBank,
          ],
        );
      }, () => readError = true);
      outcome = result.status.analyticsOutcome(
        readError: readError,
        hasProfile: result.extractedProfile != null,
      );
      return result;
    } finally {
      analytics.trackGrowth('cv_import_resolved', {
        ...fields,
        'outcome': outcome,
        'elapsed_ms': timer.elapsedMilliseconds,
        'had_read_error': readError,
      });
      loading?.dismiss();
    }
  }

  static Future<void> importFromImage(
    BuildContext context,
    WidgetRef ref,
    ImageSource source,
    Function(UserProfile) onImportSuccess, {
    String surface = 'career_bank',
  }) async {
    final l10n = AppLocalizations.of(context)!;
    if (!AuthGuard.check(context, featureTitle: l10n.importFromCV)) return;

    final result = await _runImport(
      context,
      surface,
      source.name,
      (onProcessingStart, onReadError) => ref
          .read(cvImportProvider.notifier)
          .importFromImage(
            source,
            onProcessingStart: onProcessingStart,
            onReadError: onReadError,
          ),
    );

    if (!context.mounted) return;
    _handleResult(context, ref, result, onImportSuccess);
  }

  static Future<void> importFromPDF(
    BuildContext context,
    WidgetRef ref,
    Function(UserProfile) onImportSuccess, {
    String surface = 'career_bank',
  }) async {
    final l10n = AppLocalizations.of(context)!;
    if (!AuthGuard.check(context, featureTitle: l10n.importFromCV)) return;

    final result = await _runImport(
      context,
      surface,
      'pdf',
      (onProcessingStart, onReadError) => ref
          .read(cvImportProvider.notifier)
          .importFromPDF(
            onProcessingStart: onProcessingStart,
            onReadError: onReadError,
          ),
    );

    if (!context.mounted) return;
    _handleResult(context, ref, result, onImportSuccess);
  }

  static void _handleResult(
    BuildContext context,
    WidgetRef ref,
    CVImportState result,
    Function(UserProfile) onImportSuccess,
  ) {
    if (!context.mounted) return;

    switch (result.status) {
      case CVImportStatus.success:
        if (result.extractedProfile != null) {
          ImportSuccessBottomSheet.show(
            context: context,
            extractedProfile: result.extractedProfile!,
            onContinue: () => onImportSuccess(result.extractedProfile!),
          );
        }
        break;
      case CVImportStatus.cancelled:
        break;
      case CVImportStatus.noText:
        CustomSnackBar.showWarning(
          context,
          AppLocalizations.of(context)!.noTextFoundInCV,
        );
        break;
      case CVImportStatus.error:
        CustomSnackBar.showError(
          context,
          AppLocalizations.of(context)!.importFailedMessage,
        );
        break;
      default:
        break;
    }
  }
}
