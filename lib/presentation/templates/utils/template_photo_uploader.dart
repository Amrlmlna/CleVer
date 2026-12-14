import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:clever/l10n/generated/app_localizations.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/services/storage_service.dart';
import '../../../core/utils/custom_snackbar.dart';
import '../../../core/utils/image_normalizer.dart';
import '../../profile/providers/profile_provider.dart';

/// Picks, square-crops, uploads, and saves a profile photo for template preview.
/// Returns `true` when a new photo URL is persisted.
Future<bool> pickAndUploadProfilePhoto({
  required BuildContext context,
  required WidgetRef ref,
  required ImageSource source,
  required ValueChanged<bool> onUploadingChanged,
  bool notifyWhenSignedOut = false,
}) async {
  final image = await ImagePicker().pickImage(
    source: source,
    maxWidth: 1024,
    maxHeight: 1024,
    imageQuality: 85,
  );
  if (image == null) return false;

  onUploadingChanged(true);
  File? normalizedFile;

  try {
    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId == null) {
      if (notifyWhenSignedOut && context.mounted) {
        throw Exception(AppLocalizations.of(context)!.userNotLoggedIn);
      }
      return false;
    }

    normalizedFile = await ImageNormalizer.cropToSquare(File(image.path));
    final downloadUrl = await StorageService().uploadProfilePhoto(
      normalizedFile,
      userId,
    );

    if (downloadUrl != null) {
      try {
        await CachedNetworkImage.evictFromCache(
          downloadUrl,
          cacheKey: StorageService.profilePhotoCacheKey(userId),
        );
      } catch (_) {}
      await ref
          .read(profileControllerProvider.notifier)
          .persistPhotoUrl(downloadUrl);
      if (context.mounted) {
        CustomSnackBar.showSuccess(
          context,
          AppLocalizations.of(context)!.photoUpdateSuccess,
        );
      }
      return true;
    }
    if (context.mounted) {
      CustomSnackBar.showError(
        context,
        AppLocalizations.of(context)!.photoUpdateError('upload failed'),
      );
    }
    return false;
  } catch (e) {
    if (context.mounted) {
      CustomSnackBar.showError(
        context,
        AppLocalizations.of(context)!.photoUpdateError(e.toString()),
      );
    }
    return false;
  } finally {
    if (normalizedFile != null) {
      try {
        if (await normalizedFile.exists()) {
          await normalizedFile.delete();
        }
      } catch (_) {}
    }
    if (context.mounted) {
      onUploadingChanged(false);
    }
  }
}
