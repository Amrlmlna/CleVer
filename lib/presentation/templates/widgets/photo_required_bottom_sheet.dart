import 'package:clever/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/theme/clever/clever_colors.dart';
import '../../../core/theme/clever/clever_dimensions.dart';
import '../../../core/theme/clever/clever_typography.dart';
import '../../common/widgets/clever/clever_button.dart';
import '../../common/widgets/clever/clever_sheet.dart';

class PhotoRequiredBottomSheet extends StatelessWidget {
  const PhotoRequiredBottomSheet({super.key});

  static Future<String?> show(BuildContext context) {
    return showModalBottomSheet<String>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: CleverColors.scrim,
      builder: (context) => const PhotoRequiredBottomSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return CleverSheet(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          CleverSpacing.space24,
          CleverSpacing.space16,
          CleverSpacing.space24,
          MediaQuery.paddingOf(context).bottom + CleverSpacing.space24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CleverSheetHeader(),
            const SizedBox(height: 20),
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: CleverColors.surfaceField,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(
                Icons.camera_alt_outlined,
                color: CleverColors.textPrimary,
                size: 28,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              l10n.templateRequiresPhoto,
              style: CleverTypography.h3.copyWith(
                color: CleverColors.textPrimary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              l10n.templateRequiresPhotoDesc,
              style: CleverTypography.bodySm.copyWith(
                color: CleverColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            CleverButton(
              label: l10n.uploadPhoto,
              onTap: () => Navigator.pop(context, 'upload'),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: TextButton(
                onPressed: () => Navigator.pop(context, 'switch'),
                style: TextButton.styleFrom(
                  backgroundColor: CleverColors.surfaceSelected,
                  foregroundColor: CleverColors.textPrimary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(CleverRadius.button),
                  ),
                ),
                child: Text(
                  l10n.useStyleWithoutPhoto,
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: CleverColors.textPrimary,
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
