import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_micro_interactions/flutter_micro_interactions.dart';
import 'package:go_router/go_router.dart';
import 'package:clever/l10n/generated/app_localizations.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/services/analytics_service.dart';
import '../../../core/theme/clever/clever_colors.dart';
import '../../../core/theme/clever/clever_dimensions.dart';
import '../../../core/theme/clever/clever_typography.dart';
import '../../../domain/entities/completed_cv.dart';
import '../../drafts/providers/completed_cv_provider.dart';
import '../../drafts/providers/draft_provider.dart';
import 'recent_pdf_card.dart';

/// "pdf terbaru" — horizontal carousel of recently GENERATED documents
/// (CompletedCV records, newest first, capped at 3), with loading, empty,
/// and error states. Not drafts.
class RecentPdfsSection extends ConsumerWidget {
  /// How many records the carousel shows — bounds Firestore/API reads.
  static const int maxCards = 3;

  const RecentPdfsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final cvsAsync = ref.watch(completedCVProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  l10n.recentPdfsTitle,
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
                    ref.read(draftsPendingTabProvider.notifier).state = 1;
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
        const SizedBox(height: 20),
        cvsAsync.when(
          loading: () => const _RecentPdfsSkeleton(),
          error: (error, stackTrace) => _RecentPdfsError(ref: ref),
          data: (cvs) {
            if (cvs.isEmpty) return const _RecentPdfsEmpty();
            final sorted = List<CompletedCV>.from(cvs)
              ..sort((a, b) => b.generatedAt.compareTo(a.generatedAt));
            final shown = sorted.length > maxCards
                ? sorted.sublist(0, maxCards)
                : sorted;
            return SizedBox(
              height: 264,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                scrollDirection: Axis.horizontal,
                itemCount: shown.length,
                separatorBuilder: (_, __) => const SizedBox(width: 9),
                itemBuilder: (context, index) => RecentPdfCard(cv: shown[index]),
              ),
            );
          },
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

    // Center: the section column is crossAxisAlignment.start, so without it
    // this block shrink-wraps to its widest child and sits flush left.
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              'assets/images/home/empty_recent_pdfs.png',
              width: 190,
              cacheWidth: 570,
              fit: BoxFit.contain,
            ),
            const SizedBox(height: 16),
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
                color: CleverColors.textPrimary,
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
        separatorBuilder: (_, __) => const SizedBox(width: 9),
        itemBuilder: (_, __) => Container(
          width: 205,
          height: 264,
          decoration: BoxDecoration(
            color: CleverColors.surfaceInverse.withValues(alpha: 0.15),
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
              onTap: () => ref.invalidate(completedCVProvider),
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
