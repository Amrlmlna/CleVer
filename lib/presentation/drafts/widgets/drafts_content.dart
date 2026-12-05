import 'dart:math' as math;

import 'package:clever/l10n/generated/app_localizations.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_micro_interactions/flutter_micro_interactions.dart';

import '../../../core/theme/clever/clever_colors.dart';
import '../../../core/theme/clever/clever_dimensions.dart';
import '../../../core/theme/clever/clever_typography.dart';
import '../../../core/utils/relative_time_formatter.dart';
import '../../../domain/entities/cv_data.dart';
import '../../common/widgets/clever/clever_confirm_sheet.dart';
import '../../common/widgets/clever/clever_pagination_bar.dart';
import '../../common/widgets/clever/clever_pill.dart';
import '../../common/widgets/clever/clever_scroll_fade.dart';
import '../../common/widgets/clever/clever_text_field.dart';
import 'drafts_empty_state.dart';

class DraftsContent extends StatefulWidget {
  static const int foldersPerPage = 6;
  static const int draftsPerPage = 8;

  final Map<String, List<CVData>> folders;
  final List<CVData> currentDrafts;
  final String? selectedFolderName;
  final String searchQuery;
  final int? totalFolderCount;
  final bool isLoading;
  final String? errorMessage;

  final ValueChanged<String> onSearchChanged;
  final ValueChanged<String?> onFolderSelected;
  final ValueChanged<CVData> onDraftSelected;
  final ValueChanged<String> onDraftDeleted;
  final Function(String jobTitle, List<String> ids) onFolderDeleted;

  const DraftsContent({
    super.key,
    required this.folders,
    required this.currentDrafts,
    required this.selectedFolderName,
    required this.searchQuery,
    this.totalFolderCount,
    required this.isLoading,
    this.errorMessage,
    required this.onSearchChanged,
    required this.onFolderSelected,
    required this.onDraftSelected,
    required this.onDraftDeleted,
    required this.onFolderDeleted,
  });

  @override
  State<DraftsContent> createState() => _DraftsContentState();
}

class _DraftsContentState extends State<DraftsContent> {
  int _folderPage = 0;
  int _draftPage = 0;

  late final ScrollController _folderScrollController = ScrollController();
  late final ScrollController _draftScrollController = ScrollController();

  // The controller owns the field's text: rebuilding the field with a fresh
  // controller (as the old inline TextField did) dropped the cursor and the
  // typed query on every parent rebuild.
  late final TextEditingController _searchController = TextEditingController(
    text: widget.searchQuery,
  );

  @override
  void didUpdateWidget(covariant DraftsContent oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.searchQuery != oldWidget.searchQuery) {
      _folderPage = 0;
      if (_folderScrollController.hasClients) {
        _folderScrollController.jumpTo(0);
      }
      if (widget.searchQuery != _searchController.text) {
        _searchController.value = TextEditingValue(
          text: widget.searchQuery,
          selection: TextSelection.collapsed(offset: widget.searchQuery.length),
        );
      }
    }
    if (widget.selectedFolderName != oldWidget.selectedFolderName) {
      _draftPage = 0;
      if (_draftScrollController.hasClients) {
        _draftScrollController.jumpTo(0);
      }
    }
  }

  @override
  void dispose() {
    _folderScrollController.dispose();
    _draftScrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _goToFolderPage(int page) {
    setState(() => _folderPage = page);
    if (_folderScrollController.hasClients) {
      _folderScrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
      );
    }
  }

  void _goToDraftPage(int page) {
    setState(() => _draftPage = page);
    if (_draftScrollController.hasClients) {
      _draftScrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return PopScope(
      canPop: widget.selectedFolderName == null,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        if (widget.selectedFolderName != null) {
          widget.onFolderSelected(null);
        }
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (widget.selectedFolderName == null) ...[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: CleverTextField(
                controller: _searchController,
                hintText: l10n.searchJob,
                surface: CleverFieldSurface.raised,
                prefixIcon: Icons.search,
                suffixIcon: widget.searchQuery.isEmpty
                    ? null
                    : IconButton(
                        onPressed: () {
                          _searchController.clear();
                          widget.onSearchChanged('');
                        },
                        icon: const Icon(
                          Icons.close_rounded,
                          size: 18,
                          color: CleverColors.textSecondary,
                        ),
                      ),
                onChanged: widget.onSearchChanged,
              ),
            ),
            const SizedBox(height: CleverSpacing.space12),
          ],
          Expanded(child: _buildContent(context)),
        ],
      ),
    );
  }

  Widget _buildContent(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    if (widget.isLoading) {
      return Padding(
        padding: EdgeInsets.only(
          bottom: CleverScrollFade.bottomFadeHeight(context),
        ),
        child: const Center(
          child: CupertinoActivityIndicator(
            radius: 14,
            color: CleverColors.textPrimary,
          ),
        ),
      );
    }

    if (widget.errorMessage != null) {
      return Padding(
        padding: EdgeInsets.fromLTRB(
          24,
          24,
          24,
          CleverScrollFade.bottomFadeHeight(context),
        ),
        child: Center(
          child: Text(
            'Error: ${widget.errorMessage}',
            textAlign: TextAlign.center,
            style: CleverTypography.bodySm.copyWith(
              color: CleverColors.textDanger,
            ),
          ),
        ),
      );
    }

    if (widget.selectedFolderName != null) {
      return _buildDraftList(context, widget.currentDrafts);
    }

    if (widget.folders.isEmpty) {
      if (widget.searchQuery.trim().isNotEmpty) {
        return DraftsEmptyState(title: l10n.noMatchingJobs);
      }
      return DraftsEmptyState(
        title: l10n.noDrafts,
        subtitle: l10n.draftsEmptySubtitle,
      );
    }

    return _buildFolderGrid(context, widget.folders);
  }

  DateTime _latestFolderDate(List<CVData> drafts) {
    var latest = drafts.first.createdAt;
    for (var i = 1; i < drafts.length; i++) {
      if (drafts[i].createdAt.isAfter(latest)) {
        latest = drafts[i].createdAt;
      }
    }
    return latest;
  }

  Widget _buildFolderGrid(
    BuildContext context,
    Map<String, List<CVData>> folders,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final keys = folders.keys.toList()
      ..sort((a, b) {
        final dateCompare = _latestFolderDate(
          folders[b]!,
        ).compareTo(_latestFolderDate(folders[a]!));
        if (dateCompare != 0) return dateCompare;
        return a.toLowerCase().compareTo(b.toLowerCase());
      });

    if (keys.isEmpty) {
      return DraftsEmptyState(title: l10n.noMatchingJobs);
    }

    final totalPages = (keys.length / DraftsContent.foldersPerPage).ceil();
    final effectivePage = _folderPage.clamp(0, totalPages - 1);
    final startIndex = effectivePage * DraftsContent.foldersPerPage;
    final endIndex = math.min(
      startIndex + DraftsContent.foldersPerPage,
      keys.length,
    );
    final pageKeys = keys.sublist(startIndex, endIndex);
    final isFiltering = widget.searchQuery.trim().isNotEmpty;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  isFiltering && widget.totalFolderCount != null
                      ? l10n.draftsFolderFilteredCount(
                          keys.length,
                          widget.totalFolderCount!,
                        )
                      : l10n.draftsFolderCount(keys.length),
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
        Expanded(
          child: CleverScrollFade(
            child: CustomScrollView(
              controller: _folderScrollController,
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
                          childAspectRatio: 0.92,
                        ),
                    delegate: SliverChildBuilderDelegate((context, index) {
                      final title = pageKeys[index];
                      final folderDrafts = folders[title]!;
                      final count = folderDrafts.length;
                      final latestDate = _latestFolderDate(folderDrafts);

                      return TapFeedback.scale(
                        child: Material(
                          color: CleverColors.surfaceSelected,
                          borderRadius: BorderRadius.circular(
                            CleverRadius.card,
                          ),
                          child: InkWell(
                            onTap: () => widget.onFolderSelected(title),
                            onLongPress: () => _showFolderOptions(
                              context,
                              title,
                              folderDrafts,
                            ),
                            borderRadius: BorderRadius.circular(
                              CleverRadius.card,
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(18),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      CleverPill(
                                        label: count.toString().padLeft(2, '0'),
                                        selected: true,
                                        labelStyle: CleverTypography.micro,
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 7,
                                        ),
                                      ),
                                      Container(
                                        width: 32,
                                        height: 32,
                                        decoration: const BoxDecoration(
                                          color: CleverColors.surfaceInverse,
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Icon(
                                          Icons.arrow_outward_rounded,
                                          color: CleverColors.textOnDark,
                                          size: 16,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const Spacer(),
                                  Text(
                                    title,
                                    style: CleverTypography.h4.copyWith(
                                      color: CleverColors.textPrimary,
                                    ),
                                    maxLines: 3,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: CleverSpacing.space8),
                                  Text(
                                    formatRelativeTime(latestDate, l10n),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: CleverTypography.micro.copyWith(
                                      color: CleverColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    }, childCount: pageKeys.length),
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
                          keys.length,
                        ),
                        onPageChanged: _goToFolderPage,
                      ),
                    ),
                  ),
                SliverToBoxAdapter(
                  child: SizedBox(
                    height: CleverScrollFade.bottomNavClearance(context),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDraftList(BuildContext context, List<CVData> drafts) {
    final l10n = AppLocalizations.of(context)!;

    if (drafts.isEmpty) {
      return DraftsEmptyState(title: l10n.folderEmpty);
    }

    final sortedDrafts = List<CVData>.from(drafts)
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

    final totalPages =
        (sortedDrafts.length / DraftsContent.draftsPerPage).ceil();
    final effectivePage = _draftPage.clamp(0, totalPages - 1);
    final startIndex = effectivePage * DraftsContent.draftsPerPage;
    final endIndex = math.min(
      startIndex + DraftsContent.draftsPerPage,
      sortedDrafts.length,
    );
    final pageDrafts = sortedDrafts.sublist(startIndex, endIndex);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  l10n.draftsItemCount(sortedDrafts.length),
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
        Expanded(
          child: CleverScrollFade(
            child: CustomScrollView(
              controller: _draftScrollController,
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(24, 6, 24, 0),
                  sliver: SliverList.separated(
                    itemCount: pageDrafts.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: CleverSpacing.space12),
                    itemBuilder: (context, index) {
                      final draft = pageDrafts[index];
                      final version =
                          sortedDrafts.length - (startIndex + index);
                      final templateName = _getTemplateName(
                        context,
                        draft.styleId,
                      );

                      return Dismissible(
                        key: Key(draft.id),
                        direction: DismissDirection.endToStart,
                        background: Container(
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 24),
                          decoration: BoxDecoration(
                            color: CleverColors.bgDanger,
                            borderRadius: BorderRadius.circular(
                              CleverRadius.button,
                            ),
                          ),
                          child: const Icon(
                            Icons.delete_outline_rounded,
                            color: CleverColors.textOnDark,
                          ),
                        ),
                        onDismissed: (_) => widget.onDraftDeleted(draft.id),
                        child: TapFeedback.scale(
                          child: Material(
                            color: CleverColors.surfaceSelected,
                            borderRadius: BorderRadius.circular(
                              CleverRadius.button,
                            ),
                            child: InkWell(
                              onTap: () => widget.onDraftSelected(draft),
                              onLongPress: () => _showOptions(context, draft),
                              borderRadius: BorderRadius.circular(
                                CleverRadius.button,
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(18),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 48,
                                      height: 48,
                                      decoration: BoxDecoration(
                                        color: CleverColors.surfaceInverse,
                                        borderRadius: BorderRadius.circular(
                                          CleverRadius.field,
                                        ),
                                      ),
                                      child: Center(
                                        child: Text(
                                          'V${version.toString().padLeft(2, '0')}',
                                          style: CleverTypography.micro
                                              .copyWith(
                                                color: CleverColors.textOnDark,
                                              ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: CleverSpacing.space16),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            templateName,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: CleverTypography.bodyStrong
                                                .copyWith(
                                                  color:
                                                      CleverColors.textPrimary,
                                                ),
                                          ),
                                          const SizedBox(
                                            height: CleverSpacing.space4,
                                          ),
                                          Text(
                                            formatRelativeTime(
                                              draft.createdAt,
                                              l10n,
                                            ),
                                            style: CleverTypography.micro
                                                .copyWith(
                                                  color: CleverColors
                                                      .textSecondary,
                                                ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: CleverSpacing.space12),
                                    Container(
                                      width: 32,
                                      height: 32,
                                      decoration: const BoxDecoration(
                                        color: CleverColors.surfaceInverse,
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(
                                        Icons.arrow_outward_rounded,
                                        color: CleverColors.textOnDark,
                                        size: 16,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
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
                          sortedDrafts.length,
                        ),
                        onPageChanged: _goToDraftPage,
                      ),
                    ),
                  ),
                SliverToBoxAdapter(
                  child: SizedBox(
                    height: CleverScrollFade.bottomNavClearance(context),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  String _getTemplateName(BuildContext context, String id) {
    switch (id) {
      case 'ATS':
        return AppLocalizations.of(context)!.atsStandard;
      case 'Creative':
        return AppLocalizations.of(context)!.creativeDesign;
      default:
        return id;
    }
  }

  void _showOptions(BuildContext context, CVData draft) {
    final l10n = AppLocalizations.of(context)!;

    showModalBottomSheet(
      context: context,
      useRootNavigator: true,
      backgroundColor: CleverColors.bgCanvas,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(CleverRadius.sheet),
        ),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: CleverColors.textPrimary.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 16),
              _SheetRow(
                icon: Icons.edit_document,
                label: l10n.viewDrafts,
                onTap: () {
                  Navigator.pop(context);
                  widget.onDraftSelected(draft);
                },
              ),
              _SheetRow(
                icon: Icons.delete_outline,
                label: l10n.delete,
                danger: true,
                onTap: () {
                  Navigator.pop(context);
                  widget.onDraftDeleted(draft.id);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showFolderOptions(
    BuildContext context,
    String title,
    List<CVData> drafts,
  ) {
    final l10n = AppLocalizations.of(context)!;

    showModalBottomSheet(
      context: context,
      useRootNavigator: true,
      backgroundColor: CleverColors.bgCanvas,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(CleverRadius.sheet),
        ),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: CleverColors.textPrimary.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  title,
                  style: CleverTypography.bodyStrong.copyWith(
                    color: CleverColors.textSecondary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(height: 8),
              _SheetRow(
                icon: Icons.folder_open,
                label: l10n.viewDrafts,
                onTap: () {
                  Navigator.pop(context);
                  widget.onFolderSelected(title);
                },
              ),
              _SheetRow(
                icon: Icons.delete_sweep,
                label: '${l10n.delete} FOLDER',
                danger: true,
                onTap: () {
                  Navigator.pop(context);
                  _confirmFolderDelete(context, title, drafts);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _confirmFolderDelete(
    BuildContext context,
    String title,
    List<CVData> drafts,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await CleverConfirmSheet.show(
      context,
      title: l10n.confirmDelete,
      message: l10n.folderDeleteConfirm(drafts.length, title),
      confirmLabel: l10n.delete,
    );
    if (confirmed != true || !context.mounted) return;

    widget.onFolderDeleted(title, drafts.map((d) => d.id).toList());
  }
}

/// One row of the draft action sheet.
class _SheetRow extends StatelessWidget {
  const _SheetRow({
    required this.icon,
    required this.label,
    required this.onTap,
    this.danger = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final color = danger ? CleverColors.textDanger : CleverColors.textPrimary;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(CleverRadius.field),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(width: CleverSpacing.space16),
            Text(
              label,
              style: CleverTypography.bodyStrong.copyWith(color: color),
            ),
          ],
        ),
      ),
    );
  }
}
