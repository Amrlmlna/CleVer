import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/clever/clever_colors.dart';
import '../../../../core/theme/clever/clever_dimensions.dart';
import '../../../../core/theme/clever/clever_typography.dart';
import '../../../common/widgets/clever/clever_form_toggle.dart';
import '../../providers/cv_generation_provider.dart';
import 'package:clever/l10n/generated/app_localizations.dart';

/// The CV output language: auto / English / Indonesian, as a segmented
/// Clever toggle under the header row.
class JobOutputLanguageSelector extends ConsumerWidget {
  const JobOutputLanguageSelector({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;

    final tailoringOptions = ref.watch(cvCreationProvider).tailoringOptions;
    final value = tailoringOptions.outputLanguage;
    final activeIndex = value == null ? 0 : (value == 'en' ? 1 : 2);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: CleverColors.surfaceSelected,
                borderRadius: BorderRadius.circular(CleverRadius.icon),
              ),
              child: const Icon(
                Icons.language_rounded,
                size: 20,
                color: CleverColors.textPrimary,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.cvOutputLanguage,
                    style: CleverTypography.bodyStrong.copyWith(
                      color: CleverColors.textPrimary,
                    ),
                  ),
                  Text(
                    l10n.cvOutputLanguageDesc,
                    style: CleverTypography.bodySm.copyWith(
                      color: CleverColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        CleverFormToggle(
          segments: [
            CleverToggleSegment(label: l10n.cvOutputLanguageAuto),
            CleverToggleSegment(label: l10n.cvOutputLanguageEnglish),
            CleverToggleSegment(label: l10n.cvOutputLanguageIndonesian),
          ],
          activeIndex: activeIndex,
          onChanged: (index) => _updateLanguage(ref, switch (index) {
            1 => 'en',
            2 => 'id',
            _ => null,
          }),
        ),
      ],
    );
  }

  void _updateLanguage(WidgetRef ref, String? lang) {
    final tailoringOptions = ref.read(cvCreationProvider).tailoringOptions;
    ref
        .read(cvCreationProvider.notifier)
        .setTailoringOptions(
          tailoringOptions.copyWith(outputLanguage: () => lang),
        );
  }
}
