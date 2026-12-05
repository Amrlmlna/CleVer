import 'dart:math' as math;

import 'package:clever/l10n/generated/app_localizations.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/clever/clever_colors.dart';
import '../../../core/theme/clever/clever_dimensions.dart';
import '../../../core/theme/clever/clever_typography.dart';
import '../../../domain/entities/completed_cv.dart';
import '../../common/widgets/clever/clever_pagination_bar.dart';
import '../../common/widgets/clever/clever_pill.dart';
import '../../common/widgets/clever/clever_scroll_fade.dart';
import '../../common/widgets/clever/clever_text_field.dart';
import '../providers/completed_cv_provider.dart';
import 'completed_cv_card.dart';
import 'drafts_empty_state.dart';

class CompletedCVsGrid extends ConsumerStatefulWidget {
  static const int pageSize = 6;

  const CompletedCVsGrid({super.key});

  @override
  ConsumerState<CompletedCVsGrid> createState() => _CompletedCVsGridState();
}

class _CompletedCVsGridState extends ConsumerState<CompletedCVsGrid> {
  String _searchQuery = '';
  String? _selectedTemplateFilter;
  int _currentPage = 0;

  late final ScrollController _scrollController = ScrollController();

  // The controller owns the field's text: rebuilding the field with a fresh
  // controller drops the cursor and the typed query on every parent rebuild.
  late final TextEditingController _searchController = TextEditingController(
    text: _searchQuery,
  );

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _resetPage() {
    _currentPage = 0;
    if (_scrollController.hasClients) {
      _scrollController.jumpTo(0);
    }
  }

  void _goToPage(int page) {
    setState(() => _currentPage = page);
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
      );
    }
  }

  String _getTemplateDisplayName(BuildContext context, String id) {
    final l10n = AppLocalizations.of(context)!;
    switch (id) {
      case 'ATS':
        return l10n.atsStandard;
      case 'Creative':
        return l10n.creativeDesign;
      default:
        return id;
    }
  }

  @override
  Widget build(BuildContext context) {
    final completedAsync = ref.watch(completedCVProvider);
    final l10n = AppLocalizations.of(context)!;

    return completedAsync.when(
      loading: () => Padding(
        padding: EdgeInsets.only(
          bottom: CleverScrollFade.bottomFadeHeight(context),
        ),
        child: const Center(
          child: CupertinoActivityIndicator(
            radius: 14,
            color: CleverColors.textPrimary,
          ),
        ),
      ),
      error: (err, _) => Padding(
        padding: EdgeInsets.fromLTRB(
          24,
          24,
          24,
          CleverScrollFade.bottomFadeHeight(context),
        ),
        child: Center(
          child: Text(
            err.toString(),
            textAlign: TextAlign.center,
            style: CleverTypography.bodySm.copyWith(
              color: CleverColors.textDanger,
            ),
          ),
        ),
      ),
      data: (cvs) {
        if (cvs.isEmpty) {
          return _buildEmptyState(l10n);
        }

        final sortedCvs = List<CompletedCV>.from(cvs)
          ..sort((a, b) => b.generatedAt.compareTo(a.generatedAt));

        // --- Derive unique template IDs for filter pills ---
        final uniqueTemplateIds =
            sortedCvs.map((cv) => cv.templateId).toSet().toList()..sort();

        // --- Apply filters ---
        final normalizedQuery = _searchQuery.trim().toLowerCase();
        final filteredCvs = sortedCvs.where((cv) {
          final matchesSearch =
              normalizedQuery.isEmpty ||
              cv.jobTitle.toLowerCase().contains(normalizedQuery);
          final matchesFilter =
              _selectedTemplateFilter == null ||
              cv.templateId == _selectedTemplateFilter;
          return matchesSearch && matchesFilter;
        }).toList();

        final hasActiveFilter =
            normalizedQuery.isNotEmpty || _selectedTemplateFilter != null;

        final totalPages = filteredCvs.isEmpty
            ? 1
            : (filteredCvs.length / CompletedCVsGrid.pageSize).ceil();
        final effectivePage = _currentPage.clamp(0, totalPages - 1);
        final startIndex = effectivePage * CompletedCVsGrid.pageSize;
        final endIndex = math.min(
          startIndex + CompletedCVsGrid.pageSize,
          filteredCvs.length,
        );
        final pageItems = filteredCvs.isEmpty
            ? const <CompletedCV>[]
            : filteredCvs.sublist(startIndex, endIndex);

        return Column(
          children: [
            // --- SEARCH BAR ---
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: CleverTextField(
                controller: _searchController,
                hintText: l10n.searchGeneratedCvs,
                surface: CleverFieldSurface.raised,
                prefixIcon: Icons.search,
                suffixIcon: _searchQuery.isEmpty
                    ? null
                    : IconButton(
                        onPressed: () {
                          _searchController.clear();
                          setState(() {
                            _searchQuery = '';
                            _resetPage();
                          });
                        },
                        icon: const Icon(
                          Icons.close_rounded,
                          size: 18,
                          color: CleverColors.textSecondary,
                        ),
                      ),
                onChanged: (val) => setState(() {
                  _searchQuery = val;
                  _resetPage();
                }),
              ),
            ),
            const SizedBox(height: CleverSpacing.space12),

            // --- TEMPLATE FILTER PILLS ---
            SizedBox(
              height: 38,
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                scrollDirection: Axis.horizontal,
                children: [
                  CleverPill(
                    label: l10n.allFilter,
                    selected: _selectedTemplateFilter == null,
                    dense: true,
                    onTap: () => setState(() {
                      _selectedTemplateFilter = null;
                      _resetPage();
                    }),
                  ),
                  ...uniqueTemplateIds.map(
                    (id) => Padding(
                      padding: const EdgeInsets.only(left: 8),
                      child: CleverPill(
                        label: _getTemplateDisplayName(context, id),
                        selected: _selectedTemplateFilter == id,
                        dense: true,
                        onTap: () => setState(() {
                          _selectedTemplateFilter = id;
                          _resetPage();
                        }),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: CleverSpacing.space12),

            // --- COMPACT COUNT & PAGE SUMMARY ---
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      hasActiveFilter
                          ? l10n.pdfItemFilteredCount(
                              filteredCvs.length,
                              sortedCvs.length,
                            )
                          : l10n.pdfItemCount(sortedCvs.length),
                      style: CleverTypography.microWeight(
                        FontWeight.w600,
                      ).copyWith(color: CleverColors.textSecondary),
                    ),
                  ),
                  if (totalPages > 1)
                    Text(
                      l10n.paginationPageOf(effectivePage + 1, totalPages),
                      style: CleverTypography.microWeight(
                        FontWeight.w600,
                      ).copyWith(color: CleverColors.textPrimary),
                    ),
                ],
              ),
            ),
            const SizedBox(height: CleverSpacing.space8),

            // --- PAGINATED GRID WITH SCROLL FADE & NAVBAR CLEARANCE ---
            Expanded(
              child: filteredCvs.isEmpty
                  ? _buildNoResultsState(l10n)
                  : CleverScrollFade(
                      child: CustomScrollView(
                        controller: _scrollController,
                        physics: const AlwaysScrollableScrollPhysics(),
                        slivers: [
                          SliverPadding(
                            padding: const EdgeInsets.fromLTRB(24, 6, 24, 0),
                            sliver: SliverGrid(
                              gridDelegate:
                                  const SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: 2,
                                    crossAxisSpacing: 14,
                                    mainAxisSpacing: 14,
                                    childAspectRatio: 0.68,
                                  ),
                              delegate: SliverChildBuilderDelegate(
                                (context, index) =>
                                    CompletedCVCard(cv: pageItems[index]),
                                childCount: pageItems.length,
                              ),
                            ),
                          ),
                          if (totalPages > 1)
                            SliverPadding(
                              padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
                              sliver: SliverToBoxAdapter(
                                child: CleverPaginationBar(
                                  currentPage: effectivePage,
                                  totalPages: totalPages,
                                  rangeLabel: l10n.paginationRange(
                                    startIndex + 1,
                                    endIndex,
                                    filteredCvs.length,
                                  ),
                                  onPageChanged: _goToPage,
                                ),
                              ),
                            ),
                          SliverToBoxAdapter(
                            child: SizedBox(
                              height: CleverScrollFade.bottomNavClearance(
                                context,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildEmptyState(AppLocalizations l10n) {
    return DraftsEmptyState(
      title: l10n.noCompletedCVs,
      subtitle: l10n.generateCVFirst,
    );
  }

  Widget _buildNoResultsState(AppLocalizations l10n) {
    return DraftsEmptyState(title: l10n.noMatchingPdfs);
  }
}
