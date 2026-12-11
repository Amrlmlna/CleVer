import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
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
  }) {
    final l10n = AppLocalizations.of(context)!;
    if (!AuthGuard.check(context, featureTitle: l10n.importFromCV)) return;

    showCleverMediaSheet(
      context,
      title: l10n.importCVTitle,
      subtitle: l10n.importCVMessage,
      onPickImage: (source) =>
          importFromImage(context, ref, source, onImportSuccess),
      onPickFile: () => importFromPDF(context, ref, onImportSuccess),
    );
  }

  /// Shows the staging import loading screen and runs [import]. Returns the
  /// import result; "batal" on the loading screen only dismisses it — the
  /// import keeps running and its result is still reported.
  static Future<CVImportState> _runImport(
    BuildContext context,
    Future<CVImportState> Function(VoidCallback onProcessingStart) import,
  ) async {
    var loadingOpen = false;

    final result = await import(() {
      if (loadingOpen) return;
      loadingOpen = true;
      Navigator.of(context)
          .push(
            MaterialPageRoute(
              builder: (ctx) {
                final l10n = AppLocalizations.of(ctx)!;
                return CleverImportLoadingScreen(
                  messages: [
                    l10n.importCvReading,
                    l10n.importCvExtractingHistory,
                    l10n.importCvDetectingSkills,
                    l10n.importCvFillingBank,
                  ],
                );
              },
            ),
          )
          .whenComplete(() => loadingOpen = false);
    });

    // Pop only if the user has not already dismissed via "batal".
    if (loadingOpen && context.mounted) {
      Navigator.pop(context);
    }
    return result;
  }

  static Future<void> importFromImage(
    BuildContext context,
    WidgetRef ref,
    ImageSource source,
    Function(UserProfile) onImportSuccess,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    if (!AuthGuard.check(context, featureTitle: l10n.importFromCV)) return;

    final result = await _runImport(
      context,
      (onProcessingStart) => ref
          .read(cvImportProvider.notifier)
          .importFromImage(source, onProcessingStart: onProcessingStart),
    );

    if (!context.mounted) return;
    _handleResult(context, ref, result, onImportSuccess);
  }

  static Future<void> importFromPDF(
    BuildContext context,
    WidgetRef ref,
    Function(UserProfile) onImportSuccess,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    if (!AuthGuard.check(context, featureTitle: l10n.importFromCV)) return;

    final result = await _runImport(
      context,
      (onProcessingStart) => ref
          .read(cvImportProvider.notifier)
          .importFromPDF(onProcessingStart: onProcessingStart),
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
