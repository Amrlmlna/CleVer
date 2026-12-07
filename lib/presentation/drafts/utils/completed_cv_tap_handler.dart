import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:open_filex/open_filex.dart';
import 'package:clever/l10n/generated/app_localizations.dart';
import 'package:clever/core/utils/custom_snackbar.dart';

import '../../../domain/entities/completed_cv.dart';
import '../providers/completed_cv_provider.dart';
import '../../common/widgets/clever/clever_confirm_sheet.dart';

/// Opens a completed CV: local file → system viewer (OpenFilex); cloud-only
/// record → confirm-download dialog, then download + open. Shared by the
/// Drafts grid and the home Recent PDFs cards.
Future<void> handleCompletedCVTap(
  BuildContext context,
  WidgetRef ref,
  CompletedCV cv,
) async {
  final l10n = AppLocalizations.of(context)!;
  final hasLocal = cv.pdfPath.isNotEmpty && await File(cv.pdfPath).exists();
  final hasRemote =
      (cv.remotePdfUrl?.isNotEmpty ?? false) ||
      (cv.remotePath?.isNotEmpty ?? false);

  if (hasLocal) {
    await OpenFilex.open(cv.pdfPath);
  } else if (hasRemote) {
    if (!context.mounted) return;
    final shouldDownload = await CleverConfirmSheet.show(
      context,
      title: l10n.downloadPDF,
      message: l10n.downloadPDFDescription,
      confirmLabel: l10n.download,
    );

    if (!context.mounted) return;

    if (shouldDownload == true) {
      try {
        final downloaded = await ref
            .read(completedCVProvider.notifier)
            .downloadCVFile(cv, ref);
        if (context.mounted) {
          CustomSnackBar.showSuccess(context, l10n.downloadComplete);
        }
        await OpenFilex.open(downloaded.pdfPath);
      } catch (e) {
        if (context.mounted) {
          CustomSnackBar.showError(context, l10n.downloadFailed(e.toString()));
        }
      }
    }
  }
}
