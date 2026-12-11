import 'package:flutter/material.dart';
import 'package:flutter_micro_interactions/flutter_micro_interactions.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:clever/l10n/generated/app_localizations.dart';

import '../../../core/services/analytics_service.dart';
import '../../../domain/entities/completed_cv.dart';
import '../../../core/theme/clever/clever_colors.dart';
import '../../../core/theme/clever/clever_typography.dart';
import '../../../core/utils/relative_time_formatter.dart';
import '../../drafts/providers/application_library_provider.dart';
import '../../drafts/widgets/workspace_pdf_row.dart';
import '../../drafts/providers/completed_cv_provider.dart';
import '../../drafts/utils/completed_cv_tap_handler.dart';
import '../../drafts/widgets/drafts_sheet_helpers.dart';

/// Recent exports keep their preview and open action on the Home surface.
class RecentPdfCard extends ConsumerWidget {
  final CompletedCV cv;

  const RecentPdfCard({super.key, required this.cv});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final apps = cv.sourceDraftId == null
        ? null
        : ref.watch(applicationLibraryProvider).value;
    final isDownloading = ref.watch(
      downloadingCVsProvider.select((s) => s.contains(cv.id)),
    );

    return TapFeedback.scale(
      child: GestureDetector(
        onTap: isDownloading
            ? null
            : () {
                AnalyticsService().trackRecentPdfCardTapped();
                handleCompletedCVTap(context, ref, cv);
              },
        child: Stack(
          children: [
            Container(
              width: 205,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: CleverColors.surfaceRaised,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: CleverColors.borderSubtle),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Flexible(
                    flex: 2,
                    child: SizedBox(
                      width: double.infinity,
                      child: WorkspacePdfThumbnail(
                        pdf: cv,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    templateDisplayName(context, cv.templateId),
                    style: CleverTypography.caption,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    cv.jobTitle.isEmpty ? l10n.untitled : cv.jobTitle,
                    style: CleverTypography.bodyStrong,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    [
                      if (cv.company?.isNotEmpty == true) cv.company!,
                      formatRelativeTime(cv.generatedAt, l10n),
                      if (cv.pdfPath.isEmpty) l10n.workspaceInCloud,
                    ].join(' · '),
                    style: CleverTypography.caption.copyWith(
                      color: CleverColors.textSecondary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (apps != null && cv.sourceDraftId != null)
                    WorkspacePdfStatus(applications: apps.forPdf(cv.id)),
                ],
              ),
            ),
            if (isDownloading) const CompletedCvDownloadOverlay(),
          ],
        ),
      ),
    );
  }
}
