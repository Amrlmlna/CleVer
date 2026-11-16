import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:clever/l10n/generated/app_localizations.dart';
import '../../../core/theme/clever/clever_colors.dart';
import '../../../core/theme/clever/clever_dimensions.dart';
import '../../../core/theme/clever/clever_typography.dart';
import '../../common/widgets/clever/clever_pill.dart';
import '../../common/widgets/clever/clever_text_field.dart';
import '../providers/completed_cv_provider.dart';
import 'completed_cv_card.dart';

class CompletedCVsGrid extends ConsumerStatefulWidget {
  const CompletedCVsGrid({super.key});

  @override
  ConsumerState<CompletedCVsGrid> createState() => _CompletedCVsGridState();
}

class _CompletedCVsGridState extends ConsumerState<CompletedCVsGrid> {
  String _searchQuery = '';
  String? _selectedTemplateFilter;

  // The controller owns the field's text: rebuilding the field with a fresh
  // controller drops the cursor and the typed query on every parent rebuild.
  late final TextEditingController _searchController = TextEditingController(
    text: _searchQuery,
  );

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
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
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, _) => Center(
        child: Text(
          err.toString(),
          style: CleverTypography.bodySm.copyWith(
            color: CleverColors.textDanger,
          ),
        ),
      ),
      data: (cvs) {
        if (cvs.isEmpty) {
          return _buildEmptyState(l10n);
        }

        // --- Derive unique template IDs for filter pills ---
        final uniqueTemplateIds =
            cvs.map((cv) => cv.templateId).toSet().toList()..sort();

        // --- Apply filters ---
        final filteredCvs = cvs.where((cv) {
          final matchesSearch =
              _searchQuery.isEmpty ||
              cv.jobTitle.toLowerCase().contains(_searchQuery);
          final matchesFilter =
              _selectedTemplateFilter == null ||
              cv.templateId == _selectedTemplateFilter;
          return matchesSearch && matchesFilter;
        }).toList();

        return Column(
          children: [
            // --- SEARCH BAR ---
            CleverTextField(
              controller: _searchController,
              hintText: l10n.searchGeneratedCvs,
              surface: CleverFieldSurface.raised,
              prefixIcon: Icons.search,
              onChanged: (val) =>
                  setState(() => _searchQuery = val.toLowerCase()),
            ),
            const SizedBox(height: CleverSpacing.space12),

            // --- TEMPLATE FILTER PILLS ---
            SizedBox(
              height: 40,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  CleverPill(
                    label: l10n.allFilter,
                    selected: _selectedTemplateFilter == null,
                    dense: true,
                    onTap: () => setState(() => _selectedTemplateFilter = null),
                  ),
                  ...uniqueTemplateIds.map(
                    (id) => Padding(
                      padding: const EdgeInsets.only(left: 8),
                      child: CleverPill(
                        label: _getTemplateDisplayName(context, id),
                        selected: _selectedTemplateFilter == id,
                        dense: true,
                        onTap: () =>
                            setState(() => _selectedTemplateFilter = id),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // --- GRID ---
            Expanded(
              child: filteredCvs.isEmpty
                  ? _buildNoResultsState(l10n)
                  : GridView.builder(
                      padding: EdgeInsets.zero,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 16,
                            mainAxisSpacing: 16,
                            // Matches the new card's proportions (preview +
                            // two-line title + relative time).
                            childAspectRatio: 0.63,
                          ),
                      itemCount: filteredCvs.length,
                      itemBuilder: (context, index) {
                        return CompletedCVCard(cv: filteredCvs[index]);
                      },
                    ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildEmptyState(AppLocalizations l10n) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.picture_as_pdf_outlined,
            size: 48,
            color: CleverColors.textSecondary,
          ),
          const SizedBox(height: CleverSpacing.space16),
          Text(
            l10n.noCompletedCVs,
            style: CleverTypography.h4.copyWith(
              color: CleverColors.textPrimary,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: CleverSpacing.space8),
          Text(
            l10n.generateCVFirst,
            style: CleverTypography.label.copyWith(
              color: CleverColors.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildNoResultsState(AppLocalizations l10n) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.search_off_rounded,
            size: 48,
            color: CleverColors.textSecondary,
          ),
          const SizedBox(height: CleverSpacing.space16),
          Text(
            l10n.noMatchingPdfs,
            style: CleverTypography.h4.copyWith(
              color: CleverColors.textPrimary,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
