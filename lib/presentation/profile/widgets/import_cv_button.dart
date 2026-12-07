import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../domain/entities/user_profile.dart';
import '../../auth/utils/auth_guard.dart';
import '../utils/cv_import_handler.dart';
import 'package:clever/l10n/generated/app_localizations.dart';
import '../../../core/theme/clever/clever_colors.dart';
import '../../../core/theme/clever/clever_dimensions.dart';
import '../../../core/theme/clever/clever_typography.dart';

class ImportCVButton extends ConsumerWidget {
  final Function(UserProfile) onImportSuccess;

  const ImportCVButton({super.key, required this.onImportSuccess});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;

    return InkWell(
      onTap: AuthGuard.protected(
        context,
        () => CVImportHandler.showImportDialog(
          context: context,
          ref: ref,
          onImportSuccess: onImportSuccess,
        ),
        featureTitle: l10n.importFromCV,
      ),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: Row(
          children: [
            Expanded(
              child: Text(
                l10n.importFromCV,
                style: CleverTypography.h2.copyWith(
                  color: CleverColors.textPrimary,
                ),
              ),
            ),
            const SizedBox(width: CleverSpacing.space16),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: const BoxDecoration(
                color: CleverColors.surfaceInverse,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.add_rounded,
                size: 24,
                weight: 800,
                color: CleverColors.textOnDark,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
