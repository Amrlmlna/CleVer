import 'package:clever/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_micro_interactions/flutter_micro_interactions.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/services/feedback_service.dart';
import '../../../core/theme/clever/clever_colors.dart';
import '../../../core/utils/template_display_name.dart';
import '../../common/widgets/clever/clever_button.dart';
import '../../common/widgets/clever/clever_sheet.dart';
import '../../drafts/providers/workspace_provider.dart';

class CoverLetterFolderPickResult {
  const CoverLetterFolderPickResult.folder(this.folder) : isManual = false;
  const CoverLetterFolderPickResult.manual()
    : folder = null,
      isManual = true;

  final WorkspaceFolder? folder;
  final bool isManual;
}

Future<CoverLetterFolderPickResult?> showCoverLetterFolderPickerSheet(
  BuildContext context, {
  required List<WorkspaceFolder> folders,
  required String? selectedFolderKey,
}) {
  return showModalBottomSheet<CoverLetterFolderPickResult>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: CleverColors.surfaceInverse.withValues(alpha: 0.52),
    builder: (sheetContext) => _CoverLetterFolderPickerSheet(
      folders: folders,
      initialFolderKey: selectedFolderKey,
    ),
  );
}

class _CoverLetterFolderPickerSheet extends StatefulWidget {
  const _CoverLetterFolderPickerSheet({
    required this.folders,
    required this.initialFolderKey,
  });

  final List<WorkspaceFolder> folders;
  final String? initialFolderKey;

  @override
  State<_CoverLetterFolderPickerSheet> createState() =>
      _CoverLetterFolderPickerSheetState();
}

class _CoverLetterFolderPickerSheetState
    extends State<_CoverLetterFolderPickerSheet> {
  final _searchController = TextEditingController();
  late String? _pendingFolderKey;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _pendingFolderKey =
        widget.initialFolderKey ?? widget.folders.firstOrNull?.key;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _confirm() {
    final folder = widget.folders
        .where((f) => f.key == _pendingFolderKey)
        .firstOrNull;
    if (folder == null) {
      Navigator.of(context).pop(const CoverLetterFolderPickResult.manual());
      return;
    }
    Navigator.of(context).pop(CoverLetterFolderPickResult.folder(folder));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final filtered = widget.folders
        .where(
          (f) => '${f.title} ${f.company ?? ''}'
              .toLowerCase()
              .contains(_query),
        )
        .toList(growable: false);

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: CleverSheet(
        showHandle: true,
        handleColor: CleverColors.borderSubtle,
        child: SafeArea(
          top: false,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(context).height * 0.78,
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 4, 24, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.coverLetterPickFolderTitle,
                              style: GoogleFonts.inter(
                                fontSize: 22,
                                height: 26 / 22,
                                fontWeight: FontWeight.w600,
                                letterSpacing: -0.44,
                                color: CleverColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              l10n.coverLetterPickFolderSubtitle,
                              style: GoogleFonts.inter(
                                fontSize: 13,
                                height: 18 / 13,
                                fontWeight: FontWeight.w400,
                                color: CleverColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Semantics(
                        button: true,
                        label: l10n.close,
                        child: GestureDetector(
                          onTap: () => Navigator.of(context).pop(),
                          child: Container(
                            width: 32,
                            height: 32,
                            decoration: const BoxDecoration(
                              color: CleverColors.surfaceSelected,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.close_rounded,
                              size: 16,
                              color: CleverColors.textPrimary,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (widget.folders.length > 3) ...[
                    const SizedBox(height: 14),
                    TextField(
                      controller: _searchController,
                      onChanged: (value) =>
                          setState(() => _query = value.trim().toLowerCase()),
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        height: 20 / 14,
                        color: CleverColors.textPrimary,
                      ),
                      decoration: InputDecoration(
                        hintText: l10n.coverLetterPickFolderSearchHint,
                        hintStyle: GoogleFonts.inter(
                          fontSize: 14,
                          height: 20 / 14,
                          color: CleverColors.textSecondary,
                        ),
                        prefixIcon: const Icon(
                          Icons.search_rounded,
                          size: 18,
                          color: CleverColors.textSecondary,
                        ),
                        filled: true,
                        fillColor: CleverColors.surfaceRaised,
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide.none,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide.none,
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 14),
                  Flexible(
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: filtered.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final folder = filtered[index];
                        final selected = folder.key == _pendingFolderKey;
                        final templateId =
                            folder.pdfs.firstOrNull?.templateId ??
                            folder.drafts.firstOrNull?.styleId;
                        final meta = [
                          if (folder.company?.trim().isNotEmpty == true)
                            folder.company!.trim(),
                          '${folder.pdfs.length} PDF',
                          if (templateId != null && templateId.isNotEmpty)
                            templateDisplayName(templateId, l10n),
                        ].join(' · ');

                        return TapFeedback.scale(
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () {
                              CleverFeedback.selection();
                              setState(() => _pendingFolderKey = folder.key);
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 160),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 14,
                              ),
                              decoration: BoxDecoration(
                                color: selected
                                    ? CleverColors.surfaceRaised
                                    : CleverColors.surfaceSelected,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          folder.title.isEmpty
                                              ? l10n.untitled
                                              : folder.title,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: GoogleFonts.inter(
                                            fontSize: 15,
                                            height: 20 / 15,
                                            fontWeight: FontWeight.w600,
                                            color: CleverColors.textPrimary,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          meta,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: GoogleFonts.inter(
                                            fontSize: 12,
                                            height: 16 / 12,
                                            fontWeight: FontWeight.w400,
                                            color: CleverColors.textSecondary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  _RadioDot(selected: selected),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 14),
                  Container(
                    height: 1,
                    color: CleverColors.borderSubtle.withValues(alpha: 0.5),
                  ),
                  const SizedBox(height: 8),
                  TapFeedback.scale(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () {
                        CleverFeedback.selection();
                        Navigator.of(context).pop(
                          const CoverLetterFolderPickResult.manual(),
                        );
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.add_rounded,
                              size: 18,
                              color: CleverColors.textPrimary,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              l10n.coverLetterPickFolderManualRow,
                              style: GoogleFonts.inter(
                                fontSize: 14,
                                height: 20 / 14,
                                fontWeight: FontWeight.w500,
                                color: CleverColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  CleverButton(
                    label: l10n.coverLetterPickFolderConfirm,
                    onTap: _confirm,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RadioDot extends StatelessWidget {
  const _RadioDot({required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context) {
    if (selected) {
      return Container(
        width: 22,
        height: 22,
        decoration: const BoxDecoration(
          color: CleverColors.surfaceInverse,
          shape: BoxShape.circle,
        ),
        alignment: Alignment.center,
        child: Container(
          width: 8,
          height: 8,
          decoration: const BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
          ),
        ),
      );
    }
    return Container(
      width: 22,
      height: 22,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: CleverColors.textSecondary.withValues(alpha: 0.4),
          width: 1.5,
        ),
      ),
    );
  }
}
