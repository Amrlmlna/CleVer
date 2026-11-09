import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_micro_interactions/flutter_micro_interactions.dart';

import '../../../core/services/analytics_service.dart';
import '../../../domain/entities/completed_cv.dart';
import '../../common/widgets/clever_cv_card.dart';
import '../../drafts/utils/completed_cv_tap_handler.dart';

/// Home Recent PDFs carousel card: the shared [CleverCvCard] at the Figma's
/// fixed carousel width, with tap analytics and the open-PDF handler.
class RecentPdfCard extends ConsumerWidget {
  final CompletedCV cv;

  const RecentPdfCard({super.key, required this.cv});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return TapFeedback.scale(
      child: GestureDetector(
        onTap: () {
          AnalyticsService().trackRecentPdfCardTapped(cvId: cv.id);
          handleCompletedCVTap(context, ref, cv);
        },
        child: CleverCvCard(cv: cv, width: 205),
      ),
    );
  }
}
