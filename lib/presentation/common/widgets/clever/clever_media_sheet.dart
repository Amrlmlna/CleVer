import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/theme/clever/clever_colors.dart';
import '../../../../core/theme/clever/clever_dimensions.dart';
import '../../../../core/theme/clever/clever_typography.dart';
import '../../../../l10n/generated/app_localizations.dart';
import 'clever_sheet.dart';
import 'clever_source_row.dart';

/// The single media-source chooser for every import / upload flow in the app:
/// CV import, job-post scan, KHS scan and profile photo.
///
/// Layout is the onboarding panel's sheet (the reference): handle, centred
/// title + subtitle, then the outlined upload cards — photo, and file when
/// [onPickFile] is given. The photo card fans out into a camera / gallery
/// sub-sheet.
Future<void> showCleverMediaSheet(
  BuildContext context, {
  required String title,
  required String subtitle,
  required ValueChanged<ImageSource> onPickImage,
  VoidCallback? onPickFile,
}) {
  final l10n = AppLocalizations.of(context)!;

  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    backgroundColor: CleverColors.bgCanvas,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(CleverRadius.sheet)),
    ),
    builder: (sheetContext) => CleverSheet(
      showHandle: true,
      handleColor: CleverColors.surfaceInverse.withValues(alpha: 0.25),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 0, 23, CleverSpacing.space32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                title,
                textAlign: TextAlign.center,
                style: CleverTypography.h3.copyWith(
                  color: CleverColors.textPrimary,
                ),
              ),
              const SizedBox(height: CleverSpacing.space8),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: CleverTypography.bodyStrong.copyWith(
                  color: CleverColors.textPrimary,
                ),
              ),
              const SizedBox(height: CleverSpacing.space24),
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: CleverUploadCard(
                        icon: Icons.add_photo_alternate_outlined,
                        label: l10n.cleverUploadPhoto,
                        hint: l10n.cleverUploadPhotoHint,
                        onTap: () {
                          Navigator.pop(sheetContext);
                          _pickPhoto(context, onPickImage);
                        },
                      ),
                    ),
                    if (onPickFile != null) ...[
                      const SizedBox(width: CleverSpacing.space16),
                      Expanded(
                        child: CleverUploadCard(
                          icon: Icons.upload_file_outlined,
                          label: l10n.cleverUploadFile,
                          hint: l10n.cleverUploadFileHint,
                          onTap: () {
                            Navigator.pop(sheetContext);
                            onPickFile();
                          },
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

/// "Unggah foto" covers both camera and gallery — the copy names both sources
/// under one card.
Future<void> _pickPhoto(
  BuildContext context,
  ValueChanged<ImageSource> onPickImage,
) {
  final l10n = AppLocalizations.of(context)!;

  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    backgroundColor: CleverColors.bgCanvas,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(CleverRadius.sheet)),
    ),
    builder: (sheetContext) => CleverSheet(
      showHandle: true,
      handleColor: CleverColors.surfaceInverse.withValues(alpha: 0.25),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 0, 23, CleverSpacing.space24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CleverSourceRow(
                icon: Icons.photo_camera_outlined,
                label: l10n.camera,
                onTap: () {
                  Navigator.pop(sheetContext);
                  onPickImage(ImageSource.camera);
                },
              ),
              const SizedBox(height: CleverSpacing.space12),
              CleverSourceRow(
                icon: Icons.photo_library_outlined,
                label: l10n.gallery,
                onTap: () {
                  Navigator.pop(sheetContext);
                  onPickImage(ImageSource.gallery);
                },
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

/// One outlined upload option on the media sheet: icon, label, hint.
class CleverUploadCard extends StatelessWidget {
  const CleverUploadCard({
    super.key,
    required this.icon,
    required this.label,
    required this.hint,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String hint;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(26),
        child: Container(
          padding: const EdgeInsets.all(CleverSpacing.space16),
          decoration: BoxDecoration(
            border: Border.all(
              color: CleverColors.surfaceInverse,
              width: CleverStrokes.hairline,
            ),
            borderRadius: BorderRadius.circular(26),
          ),
          child: Column(
            children: [
              Icon(icon, size: 26, color: CleverColors.surfaceInverse),
              const SizedBox(height: CleverSpacing.space8),
              Text(
                label,
                style: CleverTypography.bodyStrong.copyWith(
                  color: CleverColors.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                hint,
                textAlign: TextAlign.center,
                style: CleverTypography.caption.copyWith(
                  color: CleverColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
