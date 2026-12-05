import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:clever/l10n/generated/app_localizations.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/services/storage_service.dart';
import '../../../../core/theme/clever/clever_colors.dart';
import '../../../../core/theme/clever/clever_dimensions.dart';
import '../../../../core/utils/custom_snackbar.dart';
import '../../../../core/utils/image_normalizer.dart';
import '../../common/widgets/clever/clever_media_sheet.dart';
import '../../profile/providers/profile_provider.dart';

/// Unified studio photo dock docked at the bottom of `PreviewStage`:
/// left avatar + edit pill and right 2-way `tanpa foto` / `dengan foto` switch.
class PhotoToggleSettings extends ConsumerStatefulWidget {
  final String? photoUrl;
  final bool usePhoto;
  final Function(bool) onToggleChanged;
  final Function(bool) onUploadingChanged;
  final String? userInitials;

  const PhotoToggleSettings({
    super.key,
    required this.photoUrl,
    required this.usePhoto,
    required this.onToggleChanged,
    required this.onUploadingChanged,
    this.userInitials,
  });

  @override
  ConsumerState<PhotoToggleSettings> createState() =>
      _PhotoToggleSettingsState();
}

class _PhotoToggleSettingsState extends ConsumerState<PhotoToggleSettings> {
  bool _isUploading = false;

  void _setUploading(bool val) {
    setState(() => _isUploading = val);
    widget.onUploadingChanged(val);
  }

  Future<void> _pickAndUploadPhoto(ImageSource source) async {
    final picker = ImagePicker();
    final image = await picker.pickImage(
      source: source,
      maxWidth: 1024,
      maxHeight: 1024,
      imageQuality: 85,
    );

    if (image == null) return;

    _setUploading(true);
    File? normalizedFile;

    try {
      final userId = FirebaseAuth.instance.currentUser?.uid;
      if (userId == null) {
        if (mounted) {
          throw Exception(AppLocalizations.of(context)!.userNotLoggedIn);
        }
        return;
      }

      normalizedFile = await ImageNormalizer.cropToSquare(File(image.path));

      final storageService = StorageService();
      final downloadUrl = await storageService.uploadProfilePhoto(
        normalizedFile,
        userId,
      );

      if (downloadUrl != null) {
        ref.read(profileControllerProvider.notifier).updatePhoto(downloadUrl);
        await ref.read(profileControllerProvider.notifier).saveProfile();

        widget.onToggleChanged(true);

        if (mounted) {
          CustomSnackBar.showSuccess(
            context,
            AppLocalizations.of(context)!.photoUpdateSuccess,
          );
        }
      }
    } catch (e) {
      if (mounted) {
        CustomSnackBar.showError(
          context,
          AppLocalizations.of(context)!.photoUpdateError(e.toString()),
        );
      }
    } finally {
      if (normalizedFile != null) {
        try {
          if (await normalizedFile.exists()) {
            await normalizedFile.delete();
          }
        } catch (_) {}
      }
      if (mounted) {
        _setUploading(false);
      }
    }
  }

  void _openPhotoPicker() {
    if (_isUploading) return;
    final l10n = AppLocalizations.of(context)!;

    showCleverMediaSheet(
      context,
      title: l10n.uploadPhoto,
      subtitle: l10n.cleverUploadPhotoHint,
      onPickImage: _pickAndUploadPhoto,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final hasPhoto = widget.photoUrl != null && widget.photoUrl!.isNotEmpty;
    final initials = (widget.userInitials ?? '').trim();

    return Container(
      height: 50,
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
      decoration: BoxDecoration(
        color: CleverColors.bgCanvas,
        borderRadius: BorderRadius.circular(CleverRadius.chip),
        border: Border.all(
          color: CleverColors.borderSubtle,
          width: CleverStrokes.hairline,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          GestureDetector(
            onTap: _openPhotoPicker,
            child: Container(
              height: 38,
              padding: const EdgeInsets.fromLTRB(3, 3, 10, 3),
              decoration: BoxDecoration(
                color: CleverColors.surfaceSelected,
                borderRadius: BorderRadius.circular(CleverRadius.chip),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: const BoxDecoration(
                      color: CleverColors.surfaceField,
                      shape: BoxShape.circle,
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: _isUploading
                        ? const Center(
                            child: SizedBox(
                              width: 14,
                              height: 14,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: CleverColors.textPrimary,
                              ),
                            ),
                          )
                        : hasPhoto
                        ? CachedNetworkImage(
                            imageUrl: widget.photoUrl!,
                            fit: BoxFit.cover,
                            errorWidget: (_, _, _) => _AvatarFallback(
                              initials: initials,
                            ),
                          )
                        : _AvatarFallback(initials: initials),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    l10n.previewEditPhotoShort,
                    style: GoogleFonts.inter(
                      fontSize: 11,
                      height: 14 / 11,
                      fontWeight: FontWeight.w600,
                      color: CleverColors.textPrimary,
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Icon(
                    Icons.edit_outlined,
                    size: 12,
                    color: CleverColors.textPrimary,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 6),
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _SegmentPill(
                    label: l10n.previewWithoutPhoto,
                    selected: !widget.usePhoto,
                    onTap: () => widget.onToggleChanged(false),
                  ),
                  const SizedBox(width: 2),
                  _SegmentPill(
                    label: l10n.previewWithPhoto,
                    selected: widget.usePhoto,
                    onTap: () => widget.onToggleChanged(true),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AvatarFallback extends StatelessWidget {
  const _AvatarFallback({required this.initials});

  final String initials;

  @override
  Widget build(BuildContext context) {
    if (initials.isNotEmpty) {
      return Center(
        child: Text(
          initials,
          style: GoogleFonts.inter(
            fontSize: 11,
            height: 14 / 11,
            fontWeight: FontWeight.w600,
            color: CleverColors.textPrimary,
          ),
        ),
      );
    }
    return const Center(
      child: Icon(
        Icons.add_a_photo_outlined,
        size: 15,
        color: CleverColors.textPrimary,
      ),
    );
  }
}

class _SegmentPill extends StatelessWidget {
  const _SegmentPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
        height: 36,
        padding: EdgeInsets.symmetric(horizontal: selected ? 14 : 12),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? CleverColors.surfaceInverse : Colors.transparent,
          borderRadius: BorderRadius.circular(CleverRadius.chip),
        ),
        child: Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 12,
            height: 16 / 12,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            color: selected
                ? CleverColors.textOnDark
                : CleverColors.textSecondary,
          ),
        ),
      ),
    );
  }
}
