import 'package:flutter/material.dart';
import 'package:timeago/timeago.dart' as timeago;
import 'package:clever/l10n/generated/app_localizations.dart';
import '../../../core/theme/clever/clever_colors.dart';
import '../../../core/theme/clever/clever_dimensions.dart';
import '../../../core/theme/clever/clever_typography.dart';
import '../../../domain/entities/cv_data.dart';
import '../../common/widgets/clever/clever_confirm_sheet.dart';
import '../../common/widgets/clever/clever_pill.dart';
import '../../common/widgets/clever/clever_text_field.dart';

class DraftsContent extends StatefulWidget {
  final Map<String, List<CVData>> folders;
  final List<CVData> currentDrafts;
  final String? selectedFolderName;
  final String searchQuery;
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
  // The controller owns the field's text: rebuilding the field with a fresh
  // controller (as the old inline TextField did) dropped the cursor and the
  // typed query on every parent rebuild.
  late final TextEditingController _searchController = TextEditingController(
    text: widget.searchQuery,
  );

  @override
  void didUpdateWidget(covariant DraftsContent oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.searchQuery != oldWidget.searchQuery &&
        widget.searchQuery != _searchController.text) {
      _searchController.value = TextEditingValue(
        text: widget.searchQuery,
        selection: TextSelection.collapsed(offset: widget.searchQuery.length),
      );
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: widget.selectedFolderName == null,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        if (widget.selectedFolderName != null) {
          widget.onFolderSelected(null);
        }
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (widget.selectedFolderName == null) ...[
              CleverTextField(
                controller: _searchController,
                hintText: AppLocalizations.of(context)!.searchJob,
                surface: CleverFieldSurface.raised,
                prefixIcon: Icons.search,
                onChanged: widget.onSearchChanged,
              ),
              const SizedBox(height: CleverSpacing.space12),
            ],
            Expanded(child: _buildContent(context)),
          ],
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context) {
    if (widget.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (widget.errorMessage != null) {
      return Center(child: Text('Error: ${widget.errorMessage}'));
    }

    if (widget.selectedFolderName != null) {
      return _buildDraftList(context, widget.currentDrafts);
    } else {
      if (widget.folders.isEmpty) {
        return Center(
          child: Text(
            AppLocalizations.of(context)!.noDrafts,
            style: CleverTypography.body.copyWith(
              color: CleverColors.textSecondary,
            ),
          ),
        );
      }
      return _buildFolderGrid(context, widget.folders);
    }
  }

  Widget _buildFolderGrid(
    BuildContext context,
    Map<String, List<CVData>> folders,
  ) {
    final keys = folders.keys.toList()..sort();

    if (keys.isEmpty) {
      return Center(child: Text(AppLocalizations.of(context)!.noMatchingJobs));
    }

    return GridView.builder(
      padding: EdgeInsets.zero,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 0.85,
      ),
      itemCount: keys.length,
      itemBuilder: (context, index) {
        final title = keys[index];
        final count = folders[title]!.length;

        return InkWell(
          onTap: () => widget.onFolderSelected(title),
          onLongPress: () =>
              _showFolderOptions(context, title, folders[title]!),
          borderRadius: BorderRadius.circular(CleverRadius.card),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: CleverColors.surfaceSelected,
              borderRadius: BorderRadius.circular(CleverRadius.card),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
                  'DRAFTS',
                  style: CleverTypography.micro.copyWith(
                    color: CleverColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildDraftList(BuildContext context, List<CVData> drafts) {
    if (drafts.isEmpty)
      return Center(child: Text(AppLocalizations.of(context)!.folderEmpty));

    return ListView.separated(
      padding: const EdgeInsets.only(bottom: 24),
      itemCount: drafts.length,
      separatorBuilder: (context, index) =>
          const SizedBox(height: CleverSpacing.space16),
      itemBuilder: (context, index) {
        final draft = drafts[index];
        final version = drafts.length - index;
        final templateName = _getTemplateName(context, draft.styleId);

        return Dismissible(
          key: Key(draft.id),
          direction: DismissDirection.endToStart,
          background: Container(
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 24),
            decoration: BoxDecoration(
              color: CleverColors.bgDanger,
              borderRadius: BorderRadius.circular(CleverRadius.button),
            ),
            child: const Icon(
              Icons.delete_outline_rounded,
              color: CleverColors.textOnDark,
            ),
          ),
          onDismissed: (_) => widget.onDraftDeleted(draft.id),
          child: InkWell(
            onTap: () => widget.onDraftSelected(draft),
            onLongPress: () => _showOptions(context, draft),
            borderRadius: BorderRadius.circular(CleverRadius.button),
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: CleverColors.surfaceSelected,
                borderRadius: BorderRadius.circular(CleverRadius.button),
              ),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: CleverColors.surfaceInverse,
                      borderRadius: BorderRadius.circular(CleverRadius.field),
                    ),
                    child: Center(
                      child: Text(
                        'V${version.toString().padLeft(2, '0')}',
                        style: CleverTypography.micro.copyWith(
                          color: CleverColors.textOnDark,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: CleverSpacing.space16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          templateName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: CleverTypography.bodyStrong.copyWith(
                            color: CleverColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: CleverSpacing.space4),
                        Text(
                          timeago.format(draft.createdAt),
                          style: CleverTypography.micro.copyWith(
                            color: CleverColors.textSecondary,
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
        );
      },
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
      message:
          "are you sure you want to delete all ${drafts.length} drafts in '$title'?",
      confirmLabel: l10n.delete,
      discardLabel: l10n.cancel,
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
