import 'dart:async';
import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../router/app_routes.dart';

typedef NotificationDestination = ({
  String location,
  String? uid,
  String? notificationId,
});

class NotificationController {
  static final destination = ValueNotifier<NotificationDestination?>(null);
  static final StreamController<ReceivedNotification> displayStreamController =
      StreamController<ReceivedNotification>.broadcast();

  /// Use this method to detect when a new notification or a schedule is created
  @pragma("vm:entry-point")
  static Future<void> onNotificationCreatedMethod(
    ReceivedNotification receivedNotification,
  ) async {
    debugPrint('Notification created: ${receivedNotification.id}');
  }

  /// Use this method to detect every time that a new notification is displayed
  @pragma("vm:entry-point")
  static Future<void> onNotificationDisplayedMethod(
    ReceivedNotification receivedNotification,
  ) async {
    debugPrint('Notification displayed: ${receivedNotification.id}');
    displayStreamController.add(receivedNotification);
  }

  /// Use this method to detect if the user dismissed a notification
  @pragma("vm:entry-point")
  static Future<void> onDismissActionReceivedMethod(
    ReceivedAction receivedAction,
  ) async {
    debugPrint('Notification dismissed: ${receivedAction.id}');
  }

  /// Use this method to detect when the user taps on a notification or action button
  @pragma("vm:entry-point")
  static Future<void> onActionReceivedMethod(
    ReceivedAction receivedAction,
  ) async {
    debugPrint('Notification action received: ${receivedAction.id}');

    await handleFcmTap(receivedAction.payload ?? const {});
  }

  /// Opens a URL externally (browser or Play Store app)
  static Future<void> _launchUrl(String urlString) async {
    final uri = Uri.tryParse(urlString);
    if (uri == null) return;
    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      }
    } catch (e) {
      debugPrint('Could not launch URL: $urlString — $e');
    }
  }

  /// Call this from onMessageOpenedApp (FCM tap when app was killed/background)
  static Future<void> handleFcmTap(Map<String, dynamic> data) async {
    if (data['type'] == 'application_reminder') {
      final uid = data['uid'];
      final application = data['applicationId'];
      final id = data['id'];
      if (uid is String &&
          uid.isNotEmpty &&
          application is String &&
          RegExp(r'^[\w-]{1,128}$').hasMatch(application)) {
        destination.value = (
          location: AppRoutes.applicationFor(application),
          uid: uid,
          notificationId: id is String ? id : null,
        );
      }
      return;
    }
    if (data['route'] == AppRoutes.drafts) {
      destination.value = (
        location: AppRoutes.drafts,
        uid: null,
        notificationId: null,
      );
      return;
    }
    final url =
        data['url'] ?? data['route'] ?? data['link'] ?? data['target_url'];

    if (url != null && url.toString().isNotEmpty) {
      await _launchUrl(url.toString());
    }
  }
}
