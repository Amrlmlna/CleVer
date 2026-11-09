import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:open_filex/open_filex.dart';
import 'package:clever/l10n/generated/app_localizations.dart';

import '../../../domain/entities/completed_cv.dart';
import '../providers/completed_cv_provider.dart';
import '../utils/completed_cv_tap_handler.dart';
import '../../common/widgets/clever_cv_card.dart';

/// Drafts-grid card: the shared [CleverCvCard] visual plus the grid-only
/// interactions (download-in-progress overlay, long-press options sheet).
class CompletedCVCard extends ConsumerWidget {
  final CompletedCV cv;

  const CompletedCVCard({super.key, required this.cv});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDownloading = ref.watch(downloadingCVsProvider).contains(cv.id);
    final colorScheme = Theme.of(context).colorScheme;

    return GestureDetector(
      onTap: () => handleCompletedCVTap(context, ref, cv),
      onLongPress: () => _showOptions(context, ref),
      child: Stack(
        children: [
          CleverCvCard(cv: cv),
          if (isDownloading)
            Positioned.fill(
              child: Container(
                color: Colors.black.withValues(alpha: 0.4),
                child: Center(
                  child: SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation(
                        colorScheme.onPrimary,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  void _openPDF() async {
    final file = File(cv.pdfPath);
    if (await file.exists()) {
      await OpenFilex.open(cv.pdfPath);
    }
  }

  void _showOptions(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final colorScheme = Theme.of(context).colorScheme;

    showModalBottomSheet(
      context: context,
      useRootNavigator: true,
      backgroundColor: colorScheme.surfaceContainerHigh,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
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
                  color: colorScheme.outlineVariant,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 16),
              ListTile(
                leading: Icon(Icons.open_in_new, color: colorScheme.onSurface),
                title: Text(
                  l10n.openPDF,
                  style: TextStyle(color: colorScheme.onSurface),
                ),
                onTap: () {
                  Navigator.pop(context);
                  _openPDF();
                },
              ),
              ListTile(
                leading: Icon(Icons.delete_outline, color: colorScheme.error),
                title: Text(
                  l10n.delete,
                  style: TextStyle(color: colorScheme.error),
                ),
                onTap: () {
                  Navigator.pop(context);
                  ref
                      .read(completedCVProvider.notifier)
                      .deleteCompletedCV(cv.id);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
