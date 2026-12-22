import 'dart:io';

import 'package:clever/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/clever/clever_colors.dart';
import '../../../core/theme/clever/clever_dimensions.dart';
import '../../../core/theme/clever/clever_typography.dart';
import '../../../core/utils/relative_time_formatter.dart';
import '../../../core/utils/template_display_name.dart';
import '../../../domain/entities/completed_cv.dart';
import '../../../domain/entities/job_application.dart';
import '../../common/widgets/clever/clever_confirm_sheet.dart';
import '../providers/completed_cv_provider.dart';
import '../utils/completed_cv_tap_handler.dart';
import 'application_sheets.dart';

class WorkspacePdfStatus extends StatelessWidget {
  const WorkspacePdfStatus({super.key, required this.applications, this.onTap});

  final List<JobApplication> applications;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final status = applications.length == 1 ? applications.single.status : null;
    final color = status == null
        ? CleverColors.textSecondary
        : applicationStatusColor(status);
    final label = status != null
        ? applicationStatusLabel(l10n, status)
        : applications.isEmpty
        ? (onTap == null ? l10n.workspaceUntracked : l10n.workspaceRecord)
        : l10n.workspaceLinkedCount(applications.length);
    final child = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          status != null
              ? applicationStatusIcon(status)
              : applications.isEmpty
              ? Icons.add
              : Icons.layers_outlined,
          size: 13,
          color: color,
        ),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            label,
            style: CleverTypography.caption.copyWith(color: color),
            overflow: TextOverflow.ellipsis,
          ),
        ),
        if (onTap != null)
          Icon(Icons.keyboard_arrow_down_rounded, size: 14, color: color),
      ],
    );
    return onTap == null
        ? child
        : InkWell(
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 44),
              child: child,
            ),
          );
  }
}

class WorkspacePdfThumbnail extends StatelessWidget {
  const WorkspacePdfThumbnail({
    super.key,
    required this.pdf,
    this.fit = BoxFit.cover,
  });

  final CompletedCV pdf;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    const placeholder = ColoredBox(
      color: CleverColors.surfaceSelected,
      child: Center(
        child: Icon(
          Icons.description_outlined,
          color: CleverColors.textSecondary,
        ),
      ),
    );
    final path = pdf.thumbnailPath;
    return ClipRRect(
      borderRadius: BorderRadius.circular(CleverRadius.icon),
      child: path == null || path.isEmpty
          ? placeholder
          : Image.file(
              File(path),
              fit: fit,
              errorBuilder: (_, _, _) => placeholder,
            ),
    );
  }
}

class WorkspacePdfRow extends ConsumerWidget {
  const WorkspacePdfRow({
    super.key,
    required this.pdf,
    this.applications,
    this.onStatus,
    this.onRecordAnother,
  });
  final CompletedCV pdf;
  final List<JobApplication>? applications;
  final VoidCallback? onStatus;
  final VoidCallback? onRecordAnother;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final downloading = ref.watch(
      downloadingCVsProvider.select((ids) => ids.contains(pdf.id)),
    );
    final local = pdf.pdfPath.isNotEmpty && File(pdf.pdfPath).existsSync();
    final label = local ? l10n.openPDF : l10n.download;
    final date = formatRelativeTime(pdf.generatedAt, l10n);
    final templateName = templateDisplayName(pdf.templateId, l10n);
    Future<void> open() => handleCompletedCVTap(context, ref, pdf);
    Future<void> showMenu() async {
      final pendingApp = applications
          ?.where((a) => a.status == JobApplicationStatus.pending)
          .firstOrNull;
      final choice = await showWorkspaceSheet<String>(
        context,
        templateName,
        Column(
          children: [
            ListTile(
              title: Text(label),
              leading: Icon(
                local ? Icons.open_in_new_rounded : Icons.download_outlined,
              ),
              onTap: () => Navigator.pop(context, 'open'),
            ),
            if (pendingApp != null)
              ListTile(
                title: Text(
                  pendingApp.reminderAt == null
                      ? l10n.workspaceReminderSet
                      : l10n.workspaceReminderScheduled,
                ),
                subtitle: pendingApp.reminderAt == null
                    ? null
                    : Text(reminderLabel(context, pendingApp.reminderAt!)),
                leading: Icon(
                  pendingApp.reminderAt == null
                      ? Icons.notifications_active_outlined
                      : Icons.notifications_active_rounded,
                ),
                onTap: () => Navigator.pop(context, 'reminder'),
              ),
            if (onRecordAnother != null)
              ListTile(
                title: Text(l10n.workspaceRecordAnother),
                leading: const Icon(Icons.add),
                onTap: () => Navigator.pop(context, 'record'),
              ),
            ListTile(
              title: Text(l10n.delete),
              leading: const Icon(Icons.delete_outline),
              onTap: () => Navigator.pop(context, 'delete'),
            ),
          ],
        ),
      );
      if (!context.mounted) return;
      if (choice == 'open') return open();
      if (choice == 'reminder' && pendingApp != null) {
        return showApplicationReminder(context, ref, pendingApp);
      }
      if (choice == 'record') onRecordAnother?.call();
      if (choice == 'delete') {
        final yes = await CleverConfirmSheet.show(
          context,
          title: l10n.delete,
          message: pdf.jobTitle,
          confirmLabel: l10n.delete,
        );
        if (!context.mounted || yes != true) return;
        await runWorkspaceMutation(
          context,
          () =>
              ref.read(completedCVProvider.notifier).deleteCompletedCV(pdf.id),
        );
      }
    }

    return Material(
      color: CleverColors.surfaceRaised,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: CleverColors.borderSubtle),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: downloading ? null : open,
        onLongPress: downloading ? null : showMenu,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
          child: Row(
            children: [
              SizedBox(
                width: 61,
                height: 86,
                child: WorkspacePdfThumbnail(pdf: pdf),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      pdf.sourceDraftId == null && pdf.jobTitle.isNotEmpty
                          ? pdf.jobTitle
                          : templateName,
                      style: CleverTypography.bodyStrong,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      [
                        if (pdf.sourceDraftId == null &&
                            pdf.jobTitle.isNotEmpty)
                          templateName,
                        date,
                        if (!local) l10n.workspaceInCloud,
                      ].join(' · '),
                      style: CleverTypography.caption.copyWith(
                        color: CleverColors.textSecondary,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (applications != null)
                      WorkspacePdfStatus(
                        applications: applications!,
                        onTap: onStatus,
                      ),
                  ],
                ),
              ),
              IconButton(
                tooltip: label,
                onPressed: downloading ? null : open,
                icon: downloading
                    ? const SizedBox.square(
                        dimension: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Icon(
                        local
                            ? Icons.open_in_new_rounded
                            : Icons.download_outlined,
                        size: 19,
                      ),
              ),
              IconButton(
                tooltip: MaterialLocalizations.of(context).moreButtonTooltip,
                icon: const Icon(Icons.more_horiz),
                onPressed: downloading ? null : showMenu,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
