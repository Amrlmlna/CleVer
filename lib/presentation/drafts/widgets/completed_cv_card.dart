import 'package:flutter/material.dart';
import 'package:flutter_micro_interactions/flutter_micro_interactions.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:clever/l10n/generated/app_localizations.dart';

import '../../../domain/entities/completed_cv.dart';
import '../../../core/theme/clever/clever_colors.dart';
import '../../../core/theme/clever/clever_dimensions.dart';
import '../providers/completed_cv_provider.dart';
import '../utils/completed_cv_tap_handler.dart';
import '../../common/widgets/clever/clever_confirm_sheet.dart';
import '../../common/widgets/clever_cv_card.dart';
import 'drafts_sheet_helpers.dart';

/// Drafts-grid card: the shared [CleverCvCard] visual plus the grid-only
/// interactions (download-in-progress overlay, long-press options sheet).
class CompletedCVCard extends ConsumerWidget {
  final CompletedCV cv;

  const CompletedCVCard({super.key, required this.cv});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDownloading = ref.watch(downloadingCVsProvider).contains(cv.id);

    return TapFeedback.scale(
      child: GestureDetector(
        onTap: () => handleCompletedCVTap(context, ref, cv),
        onLongPress: () => _showOptions(context, ref),
        child: Stack(
          children: [
            CleverCvCard(cv: cv),
            if (isDownloading)
              Positioned.fill(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(CleverRadius.card),
                  child: Container(
                    color: CleverColors.textPrimary.withValues(alpha: 0.4),
                    child: const Center(
                      child: SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation(
                            CleverColors.textOnDark,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _showOptions(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;

    showDraftOptionsSheet(
      context,
      actionsBuilder: (sheetContext) => [
        DraftSheetActionRow(
          icon: Icons.open_in_new,
          label: l10n.openPDF,
          onTap: () {
            Navigator.pop(sheetContext);
            handleCompletedCVTap(context, ref, cv);
          },
        ),
        DraftSheetActionRow(
          icon: Icons.delete_outline,
          label: l10n.delete,
          danger: true,
          onTap: () async {
            Navigator.pop(sheetContext);
            final confirmed = await CleverConfirmSheet.show(
              context,
              title: l10n.delete,
              message: cv.jobTitle,
              confirmLabel: l10n.cleverConfirmDelete,
            );
            if (confirmed == true && context.mounted) {
              await ref
                  .read(completedCVProvider.notifier)
                  .deleteCompletedCV(cv.id);
            }
          },
        ),
      ],
    );
  }
}
