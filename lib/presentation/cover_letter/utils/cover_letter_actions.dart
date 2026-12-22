import 'dart:io';

import 'package:clever/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:open_filex/open_filex.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/services/analytics_service.dart';
import '../../../core/services/feedback_service.dart';
import '../../../core/utils/custom_snackbar.dart';
import '../../../domain/entities/cover_letter.dart';
import '../../common/widgets/clever/clever_confirm_sheet.dart';
import '../../drafts/widgets/application_sheets.dart';
import '../../profile/providers/profile_provider.dart';
import '../providers/cover_letter_provider.dart';

String encodeCoverLetterMailto(Map<String, String> params) => params.entries
    .map(
      (e) => '${Uri.encodeComponent(e.key)}=${Uri.encodeComponent(e.value)}',
    )
    .join('&');

Future<void> showCoverLetterActions(
  BuildContext context,
  WidgetRef ref,
  CoverLetter letter,
) async {
  CleverFeedback.tap();
  final l10n = AppLocalizations.of(context)!;
  final localPath = letter.pdfPath;
  final localExists =
      localPath != null && localPath.isNotEmpty && File(localPath).existsSync();
  final title = letter.jobTitle.trim().isNotEmpty
      ? letter.jobTitle.trim()
      : l10n.coverLetterTitle;

  final choice = await showWorkspaceSheet<String>(
    context,
    title,
    Column(
      children: [
        ListTile(
          leading: const Icon(Icons.edit_outlined),
          title: Text(l10n.coverLetterEditorTitle),
          onTap: () => Navigator.pop(context, 'edit'),
        ),
        ListTile(
          leading: Icon(
            localExists ? Icons.open_in_new_rounded : Icons.download_outlined,
          ),
          title: Text(localExists ? l10n.openPDF : l10n.download),
          onTap: () => Navigator.pop(context, 'pdf'),
        ),
        ListTile(
          leading: const Icon(Icons.copy_rounded),
          title: Text(l10n.coverLetterCopyText),
          onTap: () => Navigator.pop(context, 'copy'),
        ),
        ListTile(
          leading: const Icon(Icons.mail_outline_rounded),
          title: Text(l10n.coverLetterSendEmail),
          onTap: () => Navigator.pop(context, 'email'),
        ),
        ListTile(
          leading: const Icon(Icons.delete_outline),
          title: Text(l10n.delete),
          onTap: () => Navigator.pop(context, 'delete'),
        ),
      ],
    ),
  );
  if (!context.mounted || choice == null) return;

  final senderName = ref.read(masterProfileProvider)?.fullName;

  switch (choice) {
    case 'edit':
      context.push(AppRoutes.coverLetterEditor, extra: letter);
    case 'pdf':
      if (localExists) {
        await OpenFilex.open(localPath);
        return;
      }
      final remotePath = letter.remotePath;
      if (remotePath != null && remotePath.isNotEmpty) {
        try {
          final freshUrl = await ref
              .read(remoteCoverLetterDataSourceProvider)
              .getFreshUrl(remotePath);
          if (freshUrl.isNotEmpty) {
            final pdfResp = await http
                .get(Uri.parse(freshUrl))
                .timeout(const Duration(seconds: 60));
            if (pdfResp.statusCode == 200) {
              final safeFilename = remotePath.split('/').last;
              final saved = await ref
                  .read(coverLetterSyncProvider)
                  .saveLocalPdfWithThumbnail(
                    letter.id,
                    safeFilename,
                    pdfResp.bodyBytes,
                  );
              final updated = letter.copyWith(
                pdfPath: saved.pdfPath,
                thumbnailPath: saved.thumbnailPath,
                pdfUrl: freshUrl,
                updatedAt: DateTime.now(),
              );
              await ref.read(coverLettersProvider.notifier).save(updated);
              await OpenFilex.open(saved.pdfPath);
              return;
            }
          }
        } catch (_) {
          if (context.mounted) {
            CustomSnackBar.showError(context, l10n.errorGeneric);
          }
          return;
        }
      }
      if (context.mounted) {
        context.push(AppRoutes.coverLetterPreview, extra: letter);
      }
    case 'copy':
      await Clipboard.setData(
        ClipboardData(text: letter.toPlainText(senderName: senderName)),
      );
      AnalyticsService().trackEvent(
        'cover_letter_copied',
        properties: {'surface': 'hold_sheet'},
      );
      if (context.mounted) {
        CustomSnackBar.showSuccess(context, l10n.coverLetterCopied);
      }
    case 'email':
      final body = letter.toPlainText(
        senderName: senderName,
        includeSubject: false,
      );
      final uri = Uri(
        scheme: 'mailto',
        query: encodeCoverLetterMailto({'subject': letter.subject, 'body': body}),
      );
      AnalyticsService().trackEvent(
        'cover_letter_emailed',
        properties: {'locale': letter.locale, 'surface': 'hold_sheet'},
      );
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    case 'delete':
      final confirmed = await CleverConfirmSheet.show(
        context,
        title: l10n.coverLetterDeleteConfirmTitle,
        message: l10n.coverLetterDeleteConfirmMessage,
        confirmLabel: l10n.delete,
      );
      if (confirmed == true && context.mounted) {
        await ref.read(coverLettersProvider.notifier).delete(letter.id);
      }
  }
}
