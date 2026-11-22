import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../core/theme/clever/clever_colors.dart';
import '../../../../core/theme/clever/clever_dimensions.dart';
import '../../../../core/theme/clever/clever_typography.dart';
import 'package:clever/l10n/generated/app_localizations.dart';

/// The OCR scan picker (camera / gallery / PDF) in the tambah-sheet
/// language: handle, title + hint, option cards on the canvas.
class JobScanBottomSheet extends StatelessWidget {
  final Function(ImageSource) onImageSelected;
  final VoidCallback onPdfSelected;

  const JobScanBottomSheet({
    super.key,
    required this.onImageSelected,
    required this.onPdfSelected,
  });

  static Future<void> show(
    BuildContext context, {
    required Function(ImageSource) onImageSelected,
    required VoidCallback onPdfSelected,
  }) {
    return showModalBottomSheet(
      context: context,
      useRootNavigator: true,
      backgroundColor: CleverColors.bgCanvas,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(CleverRadius.sheet),
        ),
      ),
      builder: (context) => JobScanBottomSheet(
        onImageSelected: onImageSelected,
        onPdfSelected: onPdfSelected,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(32, 16, 32, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 47,
                height: 4,
                decoration: BoxDecoration(
                  color: CleverColors.surfaceInverse,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              l10n.scanJobPosting,
              style: CleverTypography.h3.copyWith(
                color: CleverColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.jobListScannerHint,
              style: CleverTypography.bodySm.copyWith(
                color: CleverColors.textSecondary,
              ),
            ),
            const SizedBox(height: 24),
            _ScanOption(
              icon: Icons.camera_alt_rounded,
              label: l10n.camera,
              onTap: () {
                Navigator.pop(context);
                onImageSelected(ImageSource.camera);
              },
            ),
            const SizedBox(height: 12),
            _ScanOption(
              icon: Icons.photo_library_rounded,
              label: l10n.gallery,
              onTap: () {
                Navigator.pop(context);
                onImageSelected(ImageSource.gallery);
              },
            ),
            const SizedBox(height: 12),
            _ScanOption(
              icon: Icons.picture_as_pdf_rounded,
              label: l10n.pdfFile,
              onTap: () {
                Navigator.pop(context);
                onPdfSelected();
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _ScanOption extends StatelessWidget {
  const _ScanOption({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(CleverRadius.field),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          decoration: BoxDecoration(
            color: CleverColors.surfaceSelected,
            borderRadius: BorderRadius.circular(CleverRadius.field),
          ),
          child: Row(
            children: [
              Icon(icon, color: CleverColors.textPrimary, size: 24),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  style: CleverTypography.bodyStrong.copyWith(
                    color: CleverColors.textPrimary,
                  ),
                ),
              ),
              const Icon(
                Icons.north_east_rounded,
                size: 20,
                color: CleverColors.textPrimary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
