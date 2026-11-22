import 'package:flutter/material.dart';
import 'package:clever/l10n/generated/app_localizations.dart';
import '../../../../core/theme/clever/clever_colors.dart';
import '../../../../core/theme/clever/clever_dimensions.dart';
import '../../../../core/theme/clever/clever_typography.dart';
import 'job_tailoring_bottom_sheet.dart';

/// The tile that opens the tailoring options sheet — same card language
/// as the review rows (surfaceSelected, radius 20, icon + title + hint).
class JobTailoringOptionsSection extends StatelessWidget {
  const JobTailoringOptionsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => JobTailoringBottomSheet.show(context),
        borderRadius: BorderRadius.circular(CleverRadius.field),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          decoration: BoxDecoration(
            color: CleverColors.surfaceSelected,
            borderRadius: BorderRadius.circular(CleverRadius.field),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.tune_rounded,
                size: 24,
                color: CleverColors.textPrimary,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.aiTailoringOptions,
                      style: CleverTypography.bodyStrong.copyWith(
                        color: CleverColors.textPrimary,
                      ),
                    ),
                    Text(
                      l10n.aiTailoringOptionsDesc,
                      style: CleverTypography.bodySm.copyWith(
                        color: CleverColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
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
