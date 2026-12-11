import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/providers/notification_provider.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/clever/clever_colors.dart';
import 'tinted_asset_icon.dart';

/// Notification bell with unread badge, pushing the notifications page.
/// [color] picks the glyph tint: vanilla on dark surfaces (home hero,
/// page-header bands), midnight on the vanilla canvas.
class NotificationBellButton extends ConsumerWidget {
  final Color color;

  const NotificationBellButton({super.key, this.color = CleverColors.textOnInverse});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unreadCount = ref.watch(unreadNotificationCountProvider);

    return IconButton(
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints(minWidth: 38, minHeight: 38),
      onPressed: () => context.push(AppRoutes.notifications),
      icon: Stack(
        clipBehavior: Clip.none,
        children: [
          TintedAssetIcon(
            asset: 'assets/images/home/ic_bell.png',
            color: color,
          ),
          if (unreadCount > 0)
            Positioned(
              right: -4,
              top: -4,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
                decoration: BoxDecoration(
                  color: CleverColors.bgDanger,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: CleverColors.textOnInverse,
                    width: 1.5,
                  ),
                ),
                child: Text(
                  unreadCount > 9 ? '9+' : '$unreadCount',
                  style: const TextStyle(
                    color: CleverColors.textOnInverse,
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
