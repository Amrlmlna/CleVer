import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../domain/entities/user_profile.dart';
import '../../../core/theme/clever/clever_colors.dart';
import '../../common/widgets/notification_bell_button.dart';
import '../../common/widgets/profile_avatar.dart';
import '../providers/profile_provider.dart';
import '../providers/profile_sync_provider.dart';
import 'package:clever/l10n/generated/app_localizations.dart';
import '../widgets/import_cv_button.dart';
import '../models/profile_section_data.dart';
import '../widgets/profile_stacked_sections.dart';
import '../../../core/utils/custom_snackbar.dart';

class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  Future<void> _handleImportSuccess(
    BuildContext context,
    WidgetRef ref,
    UserProfile importedProfile,
  ) async {
    await ref
        .read(masterProfileProvider.notifier)
        .mergeProfile(importedProfile);
    unawaited(
      ref.read(profileSyncProvider).syncProfileNow().catchError((_) {}),
    );

    if (!context.mounted) return;
    CustomSnackBar.showSuccess(
      context,
      AppLocalizations.of(context)!.importSuccessMessage(
        importedProfile.experience.length,
        importedProfile.education.length,
        importedProfile.skills.length,
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final profileState = ref.watch(profileControllerProvider);
    final currentProfile = profileState.currentProfile;

    final sections = ProfileSectionData.allSections(l10n);

    return Scaffold(
      backgroundColor: CleverColors.bgCanvas,
      body: SafeArea(
        bottom: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              physics: const ClampingScrollPhysics(),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: IntrinsicHeight(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // TopNav replacement: bell + avatar (the old shell bar
                      // is retired; Profile Settings owns account actions).
                      const Padding(
                        padding: EdgeInsets.fromLTRB(24, 8, 24, 0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            NotificationBellButton(
                              color: CleverColors.textPrimary,
                            ),
                            ProfileAvatar(),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24.0),
                        child: ImportCVButton(
                          onImportSuccess: (importedProfile) =>
                              _handleImportSuccess(
                                context,
                                ref,
                                importedProfile,
                              ),
                        ),
                      ),
                      const SizedBox(height: 28),
                      Expanded(
                        child: ProfileStackedSections(
                          sections: sections,
                          experienceCount: currentProfile.experience.length,
                          experienceLabel: l10n.experience,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
