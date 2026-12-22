import 'dart:async';

import 'package:clever/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_micro_interactions/flutter_micro_interactions.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/services/analytics_service.dart';
import '../../../core/services/feedback_service.dart';
import '../../../core/theme/clever/clever_colors.dart';
import '../../../core/theme/clever/clever_typography.dart';
import '../../../domain/entities/job_application.dart';
import '../../../domain/entities/user_profile.dart';
import '../../auth/utils/auth_guard.dart';
import '../../drafts/providers/workspace_provider.dart';
import '../../profile/providers/profile_provider.dart';
import '../../profile/providers/profile_sync_provider.dart';
import '../../profile/utils/cv_import_handler.dart';

/// Adaptive middle card on Home v3:
/// - Active users: Living Job-Hunt Pulse (upcoming reminder or latest folder).
/// - New users (no folders): Slim "impor cv" utility strip with folder sticker.
class HomePulseOrImportCard extends ConsumerWidget {
  const HomePulseOrImportCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final workspace = ref.watch(workspaceProvider);

    if (workspace.folders.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: TapFeedback.scale(
          child: GestureDetector(
            onTap: AuthGuard.protected(
              context,
              () {
                CleverFeedback.tap();
                CVImportHandler.showImportDialog(
                  context: context,
                  ref: ref,
                  surface: 'home',
                  onImportSuccess: (UserProfile importedProfile) async {
                    await ref
                        .read(masterProfileProvider.notifier)
                        .mergeProfile(importedProfile);
                    unawaited(
                      ref
                          .read(profileSyncProvider)
                          .syncProfileNow()
                          .catchError((_) {}),
                    );
                    if (context.mounted) {
                      context.go(AppRoutes.profile);
                    }
                  },
                );
              },
              featureTitle: l10n.importFromCV,
            ),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: CleverColors.surfaceRaised,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: CleverColors.borderSubtle),
              ),
              child: Row(
                children: [
                  Image.asset(
                    'assets/images/home/folder.png',
                    width: 42,
                    height: 42,
                    cacheWidth: 128,
                    fit: BoxFit.contain,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.homeImportStripTitle,
                          style: CleverTypography.bodyStrong.copyWith(
                            color: CleverColors.textPrimary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          l10n.homeImportStripSub,
                          style: CleverTypography.caption.copyWith(
                            color: CleverColors.textSecondary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Icon(
                    Icons.chevron_right_rounded,
                    color: CleverColors.textSecondary,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    // Active user: prioritize upcoming reminder, else latest active folder.
    JobApplication? reminderApp;
    WorkspaceFolder? reminderFolder;
    for (final folder in workspace.folders) {
      for (final app in folder.applications) {
        if (app.reminderAt != null &&
            app.status == JobApplicationStatus.pending) {
          if (reminderApp == null ||
              app.reminderAt!.isBefore(reminderApp.reminderAt!)) {
            reminderApp = app;
            reminderFolder = folder;
          }
        }
      }
    }

    final targetFolder = reminderFolder ?? workspace.folders.first;
    final roleLabel = targetFolder.title.isEmpty
        ? l10n.untitled
        : targetFolder.title;
    final headline = reminderApp != null
        ? l10n.homePulseFollowUp(roleLabel)
        : l10n.homePulseLatestFolder(roleLabel);
    final subtext = reminderApp != null
        ? l10n.homePulseReminderActive
        : [
            if (targetFolder.company?.trim().isNotEmpty == true)
              targetFolder.company!,
            '${targetFolder.pdfs.length} PDF',
            if (targetFolder.coverLetters.isNotEmpty)
              l10n.coverLetterCountChip(targetFolder.coverLetters.length),
          ].join(' · ');

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: TapFeedback.scale(
        child: GestureDetector(
          onTap: () {
            CleverFeedback.tap();
            AnalyticsService().trackEvent(
              'home_pulse_card_tapped',
              properties: {'has_reminder': reminderApp != null},
            );
            context.push(AppRoutes.folderFor(targetFolder.key));
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: CleverColors.surfaceRaised,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: CleverColors.borderSubtle),
            ),
            child: Row(
              children: [
                Image.asset(
                  'assets/images/home/sticker-clock.png',
                  width: 44,
                  height: 44,
                  cacheWidth: 132,
                  fit: BoxFit.contain,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.homePulseLabel,
                        style: CleverTypography.micro.copyWith(
                          color: CleverColors.textAccent,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        headline,
                        style: CleverTypography.bodyStrong.copyWith(
                          color: CleverColors.textPrimary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtext,
                        style: CleverTypography.caption.copyWith(
                          color: CleverColors.textSecondary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: CleverColors.surfaceSelected,
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Text(
                    l10n.homePulseOpen,
                    style: CleverTypography.micro.copyWith(
                      color: CleverColors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
