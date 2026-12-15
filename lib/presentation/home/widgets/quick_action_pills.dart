import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_micro_interactions/flutter_micro_interactions.dart';
import 'package:clever/l10n/generated/app_localizations.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/clever/clever_colors.dart';
import '../../../core/theme/clever/clever_dimensions.dart';
import '../../../core/theme/clever/clever_typography.dart';
import '../../auth/utils/auth_guard.dart';
import '../../common/widgets/tinted_asset_icon.dart';
import '../../profile/providers/profile_provider.dart';
import '../../profile/providers/profile_sync_provider.dart';
import '../../profile/utils/cv_import_handler.dart';
import '../../../domain/entities/user_profile.dart';

/// The two primary pills straddling the hero/cream boundary: buat cv and
/// import cv (Figma 704:1219). Brush textures render at 10% opacity — the
/// exported PNGs are full-opacity, the group opacity lives in code.
class QuickActionPills extends ConsumerWidget {
  const QuickActionPills({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        children: [
          Expanded(
            flex: 195,
            child: TapFeedback.scale(
              child: _QuickActionPill(
                label: l10n.createCV,
                iconAsset: 'assets/images/home/ic_add_pill.png',
                textures: const ['assets/images/home/brush_create_cv.png'],
                onTap: AuthGuard.protected(
                  context,
                  () => context.push(AppRoutes.createJobInput),
                  featureTitle: l10n.authWallCreateCV,
                  featureDescription: l10n.authWallCreateCVDesc,
                ),
              ),
            ),
          ),
          const SizedBox(width: 5),
          Expanded(
            flex: 152,
            child: TapFeedback.scale(
              child: _QuickActionPill(
                label: l10n.importCV,
                iconAsset: 'assets/images/home/ic_arrow_down_right.png',
                textures: const [
                  'assets/images/home/brush_import_main.png',
                  'assets/images/home/brush_import_tail.png',
                ],
                onTap: AuthGuard.protected(
                  context,
                  () {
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
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickActionPill extends StatelessWidget {
  final String label;
  final String iconAsset;
  final List<String> textures;
  final VoidCallback onTap;

  const _QuickActionPill({
    required this.label,
    required this.iconAsset,
    required this.textures,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(CleverRadius.card),
        child: Container(
          height: 53,
          color: CleverColors.surfaceInverse,
          child: Stack(
            fit: StackFit.expand,
            children: [
              for (final texture in textures)
                Positioned(
                  right: -8,
                  top: 0,
                  bottom: 0,
                  child: Image.asset(
                    texture,
                    cacheHeight: 160,
                    fit: BoxFit.contain,
                    opacity: const AlwaysStoppedAnimation<double>(0.1),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Text(
                        label,
                        style: CleverTypography.h4.copyWith(
                          color: CleverColors.textOnInverse,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    TintedAssetIcon(
                      asset: iconAsset,
                      color: CleverColors.textOnInverse,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
