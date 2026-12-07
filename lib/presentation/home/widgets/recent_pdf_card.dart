import 'package:flutter/material.dart';
import 'package:flutter_micro_interactions/flutter_micro_interactions.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/services/analytics_service.dart';
import '../../../domain/entities/completed_cv.dart';
import '../../common/widgets/clever_cv_card.dart';
import '../../drafts/providers/completed_cv_provider.dart';
import '../../drafts/utils/completed_cv_tap_handler.dart';
import '../../drafts/widgets/drafts_sheet_helpers.dart';

/// Home Recent PDFs carousel card: the shared [CleverCvCard] at the Figma's
/// fixed carousel width, with tap analytics, download-in-progress overlay,
/// and the open-PDF handler.
class RecentPdfCard extends ConsumerWidget {
  final CompletedCV cv;

  const RecentPdfCard({super.key, required this.cv});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDownloading = ref.watch(
      downloadingCVsProvider.select((s) => s.contains(cv.id)),
    );

    return TapFeedback.scale(
      child: GestureDetector(
        onTap: isDownloading
            ? null
            : () {
                AnalyticsService().trackRecentPdfCardTapped(cvId: cv.id);
                handleCompletedCVTap(context, ref, cv);
              },
        child: Stack(
          children: [
            CleverCvCard(cv: cv, width: 205),
            if (isDownloading) const CompletedCvDownloadOverlay(),
          ],
        ),
      ),
    );
  }
}
