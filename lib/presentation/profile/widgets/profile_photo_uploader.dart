import 'dart:async';
import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/services/storage_service.dart';
import '../../../core/utils/custom_snackbar.dart';
import '../../../core/utils/image_normalizer.dart';
import '../../auth/providers/auth_state_provider.dart';
import '../providers/master_profile_provider.dart';
import 'package:clever/l10n/generated/app_localizations.dart';
import '../../../core/theme/clever/clever_colors.dart';
import '../../common/widgets/clever/clever_media_sheet.dart';

class ProfilePhotoUploader extends ConsumerStatefulWidget {
  final String? photoUrl;
  final ValueChanged<String>? onPhotoChanged;

  /// Called when an expired signed URL is refreshed in the background. Kept
  /// separate from [onPhotoChanged] so callers with dirty-tracking (e.g.
  /// ProfileController) can update baseline + persisted profile without
  /// falsely marking the form dirty.
  final ValueChanged<String>? onPhotoRefreshed;

  const ProfilePhotoUploader({
    super.key,
    this.photoUrl,
    this.onPhotoChanged,
    this.onPhotoRefreshed,
  });

  @override
  ConsumerState<ProfilePhotoUploader> createState() =>
      _ProfilePhotoUploaderState();
}

class _ProfilePhotoUploaderState extends ConsumerState<ProfilePhotoUploader> {
  static const int _maxRefreshAttempts = 2;

  final _picker = ImagePicker();
  final _storageService = StorageService();
  bool _isUploading = false;
  bool _isRefreshing = false;
  int _refreshAttempts = 0;

  @override
  void didUpdateWidget(covariant ProfilePhotoUploader oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.photoUrl != oldWidget.photoUrl) {
      _refreshAttempts = 0;
    }
  }

  Future<void> _refreshExpiredPhotoUrl() async {
    if (_isRefreshing || _refreshAttempts >= _maxRefreshAttempts) return;
    _isRefreshing = true;
    _refreshAttempts++;
    try {
      final freshUrl = await _storageService.getFreshProfilePhotoUrl();
      if (freshUrl != null && freshUrl.isNotEmpty && mounted) {
        if (widget.onPhotoRefreshed != null) {
          widget.onPhotoRefreshed!(freshUrl);
        } else {
          final master = ref.read(masterProfileProvider);
          if (master != null && master.photoUrl != freshUrl) {
            unawaited(
              ref
                  .read(masterProfileProvider.notifier)
                  .saveProfile(master.copyWith(photoUrl: freshUrl)),
            );
          }
          widget.onPhotoChanged?.call(freshUrl);
        }
      }
    } finally {
      _isRefreshing = false;
    }
  }

  Future<void> _evictPhotoCache(String userId, String newUrl) async {
    try {
      final cacheKey = StorageService.profilePhotoCacheKey(userId);
      final oldUrl = widget.photoUrl;
      if (oldUrl != null && oldUrl.isNotEmpty) {
        await CachedNetworkImage.evictFromCache(oldUrl, cacheKey: cacheKey);
      }
      await CachedNetworkImage.evictFromCache(newUrl, cacheKey: cacheKey);
    } catch (_) {}
  }

  Future<void> _pickAndUploadImage(ImageSource source) async {
    File? normalizedFile;
    try {
      final authState = ref.read(authStateProvider);
      final userId = authState.value?.uid;

      if (userId == null) {
        if (mounted) {
          CustomSnackBar.showError(
            context,
            AppLocalizations.of(context)!.userNotLoggedIn,
          );
        }
        return;
      }

      final XFile? image = await _picker.pickImage(
        source: source,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 75,
      );

      if (image == null) return;

      setState(() => _isUploading = true);

      normalizedFile = await ImageNormalizer.cropToSquare(File(image.path));
      final downloadUrl = await _storageService.uploadProfilePhoto(
        normalizedFile,
        userId,
      );

      if (downloadUrl != null && mounted) {
        await _evictPhotoCache(userId, downloadUrl);
        if (widget.onPhotoRefreshed != null) {
          widget.onPhotoRefreshed!(downloadUrl);
        } else {
          final master = ref.read(masterProfileProvider);
          if (master != null) {
            await ref
                .read(masterProfileProvider.notifier)
                .saveProfile(master.copyWith(photoUrl: downloadUrl));
          }
          widget.onPhotoChanged?.call(downloadUrl);
        }
        if (mounted) {
          CustomSnackBar.showSuccess(
            context,
            AppLocalizations.of(context)!.photoUpdateSuccess,
          );
        }
      } else if (mounted) {
        CustomSnackBar.showError(
          context,
          AppLocalizations.of(context)!.photoUpdateError('Upload failed'),
        );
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
        setState(() => _isUploading = false);
      }
    }
  }

  void _openPhotoPicker() {
    final l10n = AppLocalizations.of(context)!;

    showCleverMediaSheet(
      context,
      title: l10n.uploadPhoto,
      subtitle: l10n.cleverUploadPhotoHint,
      onPickImage: _pickAndUploadImage,
    );
  }

  Widget _fallbackIcon() => !_isUploading
      ? const Icon(
          Icons.person,
          size: 50,
          color: CleverColors.textSecondary,
        )
      : const SizedBox.shrink();

  @override
  Widget build(BuildContext context) {
    final photoUrl = widget.photoUrl;
    final hasPhoto = photoUrl != null && photoUrl.isNotEmpty;
    final userId = hasPhoto
        ? ref.watch(authStateProvider).valueOrNull?.uid
        : null;

    return Center(
      child: Tooltip(
        message: AppLocalizations.of(context)!.profilePhotoExportTooltip,
        triggerMode: TooltipTriggerMode.tap,
        child: Stack(
          children: [
            GestureDetector(
              onTap: _openPhotoPicker,
              child: CircleAvatar(
                radius: 50,
                backgroundColor: CleverColors.surfaceSelected,
                child: hasPhoto
                    ? ClipOval(
                        child: SizedBox(
                          width: 100,
                          height: 100,
                          child: CachedNetworkImage(
                            imageUrl: photoUrl,
                            cacheKey: userId != null
                                ? StorageService.profilePhotoCacheKey(userId)
                                : null,
                            fit: BoxFit.cover,
                            placeholder: (_, __) => _fallbackIcon(),
                            errorWidget: (_, __, ___) {
                              WidgetsBinding.instance.addPostFrameCallback((_) {
                                if (mounted) {
                                  unawaited(_refreshExpiredPhotoUrl());
                                }
                              });
                              return _fallbackIcon();
                            },
                          ),
                        ),
                      )
                    : _fallbackIcon(),
              ),
            ),
            if (_isUploading)
              const Positioned.fill(
                child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
              ),
            Positioned(
              bottom: 0,
              right: 0,
              child: GestureDetector(
                onTap: _openPhotoPicker,
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: CleverColors.surfaceInverse,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: CleverColors.textPrimary.withValues(alpha: 0.15),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.camera_alt_rounded,
                    size: 18,
                    color: CleverColors.textOnDark,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
