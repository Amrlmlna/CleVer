import 'package:clever/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_micro_interactions/flutter_micro_interactions.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/services/analytics_service.dart';
import '../../../core/theme/clever/clever_colors.dart';
import '../../../core/theme/clever/clever_dimensions.dart';
import '../../../core/theme/clever/clever_typography.dart';
import '../../../domain/entities/completed_cv.dart';
import '../../../domain/entities/cover_letter.dart';
import '../../cover_letter/providers/cover_letter_provider.dart';
import '../../drafts/providers/completed_cv_provider.dart';
import 'recent_cover_letter_card.dart';
import 'recent_pdf_card.dart';

sealed class _RecentItem {
  _RecentItem(this.timestamp);
  final DateTime timestamp;
}

class _RecentCvItem extends _RecentItem {
  _RecentCvItem(this.cv) : super(cv.generatedAt);
  final CompletedCV cv;
}

class _RecentLetterItem extends _RecentItem {
  _RecentLetterItem(this.letter) : super(letter.updatedAt);
  final CoverLetter letter;
}

/// "terbaru" — horizontal carousel mixing recent CV PDFs and Cover Letters,
/// newest first, capped at [maxCards].
class RecentPdfsSection extends ConsumerWidget {
  static const int maxCards = 3;

  const RecentPdfsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final cvsAsync = ref.watch(completedCVProvider);
    final lettersAsync = ref.watch(coverLettersProvider);

    final isInitialLoading =
        cvsAsync.isLoading &&
        lettersAsync.isLoading &&
        cvsAsync.valueOrNull == null &&
        lettersAsync.valueOrNull == null;

    final cvs = cvsAsync.valueOrNull ?? const <CompletedCV>[];
    final letters = lettersAsync.valueOrNull ?? const <CoverLetter>[];

    final mixed = <_RecentItem>[
      for (final cv in cvs) _RecentCvItem(cv),
      for (final letter in letters) _RecentLetterItem(letter),
    ]..sort((a, b) => b.timestamp.compareTo(a.timestamp));

    final shown = mixed.length > maxCards ? mixed.sublist(0, maxCards) : mixed;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  l10n.homeRecentMixedTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: CleverTypography.h4.copyWith(
                    color: CleverColors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              TapFeedback.scale(
                child: GestureDetector(
                  onTap: () {
                    AnalyticsService().trackRecentPdfViewAll();
                    context.go(AppRoutes.drafts);
                  },
                  child: Text(
                    l10n.viewAll,
                    style: CleverTypography.bodyStrong.copyWith(
                      color: CleverColors.textPrimary,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        if (isInitialLoading)
          const _RecentPdfsSkeleton()
        else if (cvsAsync.hasError && shown.isEmpty)
          _RecentPdfsError(ref: ref)
        else if (shown.isEmpty)
          const _RecentPdfsEmpty()
        else
          SizedBox(
            height: 264,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              scrollDirection: Axis.horizontal,
              itemCount: shown.length,
              separatorBuilder: (_, _) => const SizedBox(width: 10),
              itemBuilder: (context, index) => switch (shown[index]) {
                _RecentCvItem(:final cv) => RecentPdfCard(cv: cv),
                _RecentLetterItem(:final letter) =>
                  RecentCoverLetterCard(letter: letter),
              },
            ),
          ),
      ],
    );
  }
}

class _RecentPdfsEmpty extends StatelessWidget {
  const _RecentPdfsEmpty();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              'assets/images/home/empty_recent_pdfs.png',
              width: 180,
              cacheWidth: 540,
              fit: BoxFit.contain,
            ),
            const SizedBox(height: 14),
            Text(
              l10n.recentPdfsEmptyTitle,
              textAlign: TextAlign.center,
              style: CleverTypography.h4.copyWith(
                color: CleverColors.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              l10n.recentPdfsEmptySubtitle,
              style: CleverTypography.label.copyWith(
                color: CleverColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _RecentPdfsSkeleton extends StatelessWidget {
  const _RecentPdfsSkeleton();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 264,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        scrollDirection: Axis.horizontal,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: 3,
        separatorBuilder: (_, _) => const SizedBox(width: 10),
        itemBuilder: (_, _) => Container(
          width: 205,
          height: 264,
          decoration: BoxDecoration(
            color: CleverColors.surfaceInverse.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(CleverRadius.card),
          ),
        ),
      ),
    );
  }
}

class _RecentPdfsError extends StatelessWidget {
  final WidgetRef ref;

  const _RecentPdfsError({required this.ref});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        children: [
          Text(
            l10n.recentPdfsError,
            style: CleverTypography.label.copyWith(
              color: CleverColors.textPrimary,
            ),
          ),
          const Spacer(),
          TapFeedback.scale(
            child: GestureDetector(
              onTap: () {
                ref.invalidate(completedCVProvider);
                ref.invalidate(coverLettersProvider);
              },
              child: Text(
                l10n.retry,
                style: CleverTypography.bodyStrong.copyWith(
                  color: CleverColors.textLink,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
