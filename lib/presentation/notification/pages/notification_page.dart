import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_micro_interactions/flutter_micro_interactions.dart';
import 'package:clever/l10n/generated/app_localizations.dart';

import '../../../core/providers/notification_provider.dart';
import '../../../domain/entities/notification_entity.dart';
import '../../../core/theme/clever/clever_colors.dart';
import '../../../core/theme/clever/clever_dimensions.dart';
import '../../../core/theme/clever/clever_typography.dart';
import '../../../core/utils/relative_time_formatter.dart';
import '../../common/widgets/clever_page_header.dart';
import '../../common/widgets/tinted_asset_icon.dart';

/// Notifications page (Figma 738:1215): band header, semua/belum dibaca
/// chips, unread/read cards, "baca semua". Data stays the existing local
/// FCM history (SharedPreferences) — pushes keep arriving as today.
class NotificationPage extends ConsumerStatefulWidget {
  const NotificationPage({super.key});

  @override
  ConsumerState<NotificationPage> createState() => _NotificationPageState();
}

class _NotificationPageState extends ConsumerState<NotificationPage> {
  bool _showUnreadOnly = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final notifications = ref.watch(notificationProvider);
    final filtered = _showUnreadOnly
        ? notifications.where((n) => !n.isRead).toList()
        : notifications;
    final unreadCount =
        notifications.where((n) => !n.isRead).length;

    return Scaffold(
      backgroundColor: CleverColors.bgCanvas,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CleverPageHeader(title: l10n.notifications),
            const SizedBox(height: CleverSpacing.space24),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 27),
              child: Row(
                children: [
                  _Chip(
                    label: l10n.notifChipAll,
                    selected: !_showUnreadOnly,
                    onTap: () => setState(() => _showUnreadOnly = false),
                  ),
                  const SizedBox(width: 14),
                  _Chip(
                    label: l10n.notifChipUnread,
                    selected: _showUnreadOnly,
                    onTap: () => setState(() => _showUnreadOnly = true),
                  ),
                ],
              ),
            ),
            if (unreadCount > 0 && !_showUnreadOnly)
              Padding(
                padding: const EdgeInsets.only(
                  top: CleverSpacing.space24,
                  right: 27,
                ),
                child: Align(
                  alignment: Alignment.centerRight,
                  child: TapFeedback.scale(
                    child: GestureDetector(
                      onTap: () => ref
                          .read(notificationProvider.notifier)
                          .markAllAsRead(),
                      child: Text(
                        l10n.notifMarkAllRead,
                        style: CleverTypography.bodyStrong.copyWith(
                          color: CleverColors.textPrimary,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            const SizedBox(height: CleverSpacing.space24),
            if (filtered.isEmpty)
              const _EmptyState()
            else
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 27),
                child: Column(
                  children: [
                    for (final notification in filtered)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: _NotificationCard(notification: notification),
                      ),
                  ],
                ),
              ),
            const SizedBox(height: 120),
          ],
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _Chip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return TapFeedback.scale(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.only(
            left: 23,
            right: 24,
            top: 9,
            bottom: 8,
          ),
          decoration: BoxDecoration(
            color: selected
                ? CleverColors.surfaceInverse
                : CleverColors.surfaceSelected,
            borderRadius: BorderRadius.circular(CleverRadius.chip),
          ),
          child: Text(
            label,
            style: CleverTypography.h4.copyWith(
              color: selected
                  ? CleverColors.textOnInverse
                  : CleverColors.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}

class _NotificationCard extends ConsumerWidget {
  final NotificationEntity notification;

  const _NotificationCard({required this.notification});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final isRead = notification.isRead;

    return Opacity(
      opacity: isRead ? 0.6 : 1,
      child: TapFeedback.scale(
        child: GestureDetector(
          onTap: () => ref
              .read(notificationProvider.notifier)
              .markAsRead(notification.id),
          child: Container(
            padding: const EdgeInsets.only(
              left: 27,
              right: 14,
              top: 20,
              bottom: 20,
            ),
            decoration: BoxDecoration(
              color: CleverColors.surfaceSelected,
              borderRadius: BorderRadius.circular(CleverRadius.card),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TintedAssetIcon(
                  asset: isRead
                      ? 'assets/images/home/ic_bell_plain.png'
                      : 'assets/images/home/ic_bell_ringing.png',
                  color: CleverColors.textPrimary,
                ),
                const SizedBox(width: 23),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        (notification.title == null ||
                                notification.title!.isEmpty)
                            ? l10n.notificationNew
                            : notification.title!,
                        style: CleverTypography.bodyStrong.copyWith(
                          color: CleverColors.textPrimary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 9),
                      if (notification.body.isNotEmpty)
                        Opacity(
                          opacity: 0.8,
                          child: Text(
                            notification.body,
                            style: CleverTypography.label.copyWith(
                              color: CleverColors.textPrimary,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Opacity(
                  opacity: 0.62,
                  child: Text(
                    formatRelativeTime(notification.timestamp, l10n),
                    style: CleverTypography.label.copyWith(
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

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 27),
      child: Column(
        children: [
          Image.asset(
            'assets/images/home/empty_notifications.png',
            width: 190,
            fit: BoxFit.contain,
          ),
          const SizedBox(height: 16),
          Text(
            l10n.notifEmptyTitle,
            style: CleverTypography.h4.copyWith(
              color: CleverColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            l10n.notifEmptySubtitle,
            style: CleverTypography.label.copyWith(
              color: CleverColors.textPrimary,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
