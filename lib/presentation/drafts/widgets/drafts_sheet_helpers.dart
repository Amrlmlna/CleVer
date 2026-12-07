import 'package:clever/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';

import '../../../core/theme/clever/clever_colors.dart';
import '../../../core/theme/clever/clever_dimensions.dart';
import '../../../core/theme/clever/clever_typography.dart';

String templateDisplayName(BuildContext context, String id) {
  final l10n = AppLocalizations.of(context)!;
  return switch (id) {
    'ATS' => l10n.atsStandard,
    'Creative' => l10n.creativeDesign,
    _ => id,
  };
}

/// Shared modal options sheet chrome for draft, folder, and completed-CV
/// long-press menus.
Future<void> showDraftOptionsSheet(
  BuildContext context, {
  String? headerTitle,
  required List<Widget> Function(BuildContext sheetContext) actionsBuilder,
}) {
  return showModalBottomSheet<void>(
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
            if (headerTitle != null) ...[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  headerTitle,
                  style: CleverTypography.bodyStrong.copyWith(
                    color: CleverColors.textSecondary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(height: 8),
            ],
            ...actionsBuilder(sheetContext),
          ],
        ),
      ),
    ),
  );
}

/// One row of a draft or completed-CV action sheet.
class DraftSheetActionRow extends StatelessWidget {
  const DraftSheetActionRow({
    super.key,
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

/// Dimmed spinner overlay rendered on completed-CV cards while downloading.
class CompletedCvDownloadOverlay extends StatelessWidget {
  const CompletedCvDownloadOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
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
                valueColor: AlwaysStoppedAnimation(CleverColors.textOnDark),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
