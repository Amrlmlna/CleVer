import 'package:flutter/material.dart';
import 'package:flutter_micro_interactions/flutter_micro_interactions.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:clever/l10n/generated/app_localizations.dart';

import '../../../domain/entities/completed_cv.dart';
import '../../../core/theme/clever/clever_colors.dart';
import '../../../core/theme/clever/clever_dimensions.dart';
import '../../../core/theme/clever/clever_typography.dart';
import '../providers/completed_cv_provider.dart';
import '../utils/completed_cv_tap_handler.dart';
import '../../common/widgets/clever/clever_confirm_sheet.dart';
import '../../common/widgets/clever_cv_card.dart';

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

    showModalBottomSheet(
      context: context,
      useRootNavigator: true,
      backgroundColor: CleverColors.bgCanvas,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(CleverRadius.sheet),
        ),
      ),
      builder: (sheetContext) => SafeArea(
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
                icon: Icons.open_in_new,
                label: l10n.openPDF,
                onTap: () {
                  Navigator.pop(sheetContext);
                  handleCompletedCVTap(context, ref, cv);
                },
              ),
              _SheetRow(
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
          ),
        ),
      ),
    );
  }
}

/// One row of the completed-CV action sheet.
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
