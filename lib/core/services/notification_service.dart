import 'dart:async';
import 'dart:io' show Platform;
import 'dart:math';
import 'package:flutter/foundation.dart' show kDebugMode, visibleForTesting;
import 'package:flutter/material.dart';
import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../data/datasources/remote_library_datasource.dart';
import 'notification_controller.dart';

typedef NotificationChannelConfig = ({
  String cvChannelName,
  String cvChannelDesc,
  String generalChannelName,
  String generalChannelDesc,
});

class NotificationService {
  static StreamSubscription<User?>? _authSub;
  static bool _isInitialized = false;
  static NotificationChannelConfig? _pendingChannelLocalization;

  @visibleForTesting
  static void resetForTesting() {
    _isInitialized = false;
    _pendingChannelLocalization = null;
  }

  @visibleForTesting
  static NotificationChannelConfig resolveChannelConfig({
    String? cvChannelName,
    String? cvChannelDesc,
    String? generalChannelName,
    String? generalChannelDesc,
  }) {
    final pending = _pendingChannelLocalization;
    return (
      cvChannelName: cvChannelName ?? pending?.cvChannelName ?? 'CV Generation',
      cvChannelDesc:
          cvChannelDesc ??
          pending?.cvChannelDesc ??
          'Notifications for CV generation updates',
      generalChannelName:
          generalChannelName ?? pending?.generalChannelName ?? 'General Alerts',
      generalChannelDesc:
          generalChannelDesc ??
          pending?.generalChannelDesc ??
          'General app notifications',
    );
  }

  static Future<void> syncFcmToken() async {
    try {
      final token = await FirebaseMessaging.instance.getToken();
      await _saveFcmToken(token);
    } catch (e) {
      debugPrint('Failed to sync FCM token: $e');
    }
  }

  static Future<void> init({
    String? cvChannelName,
    String? cvChannelDesc,
    String? generalChannelName,
    String? generalChannelDesc,
  }) async {
    final pendingAtStart = _pendingChannelLocalization;
    final config = resolveChannelConfig(
      cvChannelName: cvChannelName,
      cvChannelDesc: cvChannelDesc,
      generalChannelName: generalChannelName,
      generalChannelDesc: generalChannelDesc,
    );

    await AwesomeNotifications()
        .initialize('resource://drawable/notification_icon', [
          NotificationChannel(
            channelKey: 'cv_generation',
            channelName: config.cvChannelName,
            channelDescription: config.cvChannelDesc,
            defaultColor: const Color(0xFF282B4A),
            importance: NotificationImportance.High,
            channelShowBadge: true,
            onlyAlertOnce: true,
            playSound: true,
            criticalAlerts: true,
          ),
          NotificationChannel(
            channelKey: 'general_alerts',
            channelName: config.generalChannelName,
            channelDescription: config.generalChannelDesc,
            defaultColor: const Color(0xFF282B4A),
            importance: NotificationImportance.Default,
            channelShowBadge: true,
            playSound: true,
          ),
          NotificationChannel(
            channelKey: 'application_reminders',
            channelName: 'Pengingat lamaran',
            channelDescription: 'Pengingat tindak lanjut lamaran',
            defaultColor: const Color(0xFF282B4A),
            importance: NotificationImportance.Default,
            onlyAlertOnce: true,
            playSound: true,
          ),
        ], debug: kDebugMode);
    _isInitialized = true;

    final latest = _pendingChannelLocalization;
    if (latest != null && latest != pendingAtStart) {
      await _applyChannelLocalization(latest);
    }

    await AwesomeNotifications().setListeners(
      onActionReceivedMethod: NotificationController.onActionReceivedMethod,
      onNotificationCreatedMethod:
          NotificationController.onNotificationCreatedMethod,
      onNotificationDisplayedMethod:
          NotificationController.onNotificationDisplayedMethod,
      onDismissActionReceivedMethod:
          NotificationController.onDismissActionReceivedMethod,
    );
    final initialAction = await AwesomeNotifications()
        .getInitialNotificationAction(removeFromActionEvents: true);
    if (initialAction != null)
      await NotificationController.onActionReceivedMethod(initialAction);

    await _initFirebaseMessaging();
  }

  static Future<void> updateChannelLocalization({
    required String cvChannelName,
    required String cvChannelDesc,
    required String generalChannelName,
    required String generalChannelDesc,
  }) async {
    final config = (
      cvChannelName: cvChannelName,
      cvChannelDesc: cvChannelDesc,
      generalChannelName: generalChannelName,
      generalChannelDesc: generalChannelDesc,
    );
    _pendingChannelLocalization = config;
    if (!_isInitialized) return;
    await _applyChannelLocalization(config);
  }

  static Future<void> _applyChannelLocalization(
    NotificationChannelConfig config,
  ) async {
    await AwesomeNotifications().setChannel(
      NotificationChannel(
        channelKey: 'cv_generation',
        channelName: config.cvChannelName,
        channelDescription: config.cvChannelDesc,
        defaultColor: const Color(0xFF282B4A),
        importance: NotificationImportance.High,
        channelShowBadge: true,
        onlyAlertOnce: true,
        playSound: true,
        criticalAlerts: true,
      ),
    );
    await AwesomeNotifications().setChannel(
      NotificationChannel(
        channelKey: 'general_alerts',
        channelName: config.generalChannelName,
        channelDescription: config.generalChannelDesc,
        defaultColor: const Color(0xFF282B4A),
        importance: NotificationImportance.Default,
        channelShowBadge: true,
        playSound: true,
      ),
    );
  }

  static Future<void> _initFirebaseMessaging() async {
    FirebaseMessaging messaging = FirebaseMessaging.instance;

    // Save token to Firestore so Firebase Console campaigns reach this device
    await syncFcmToken();

    // Listen for token refresh (tokens can rotate periodically)
    messaging.onTokenRefresh.listen((token) async {
      await _saveFcmToken(token);
      await _restoreReminderDevice();
    });

    // Sync token as soon as a user signs in (covers brand-new first session)
    await _authSub?.cancel();
    _authSub = FirebaseAuth.instance.authStateChanges().listen((user) {
      if (user != null) {
        unawaited(syncFcmToken());
        unawaited(_restoreReminderDevice());
      }
    });

    // Check if the app was opened via a notification when it was terminated
    RemoteMessage? initialMessage = await messaging.getInitialMessage();
    if (initialMessage != null) {
      NotificationController.handleFcmTap(initialMessage.data);
    }

    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      debugPrint('Got a message whilst in the foreground!');

      String? title = message.notification?.title ?? message.data['title'];
      String? body = message.notification?.body ?? message.data['body'];

      if (title != null || body != null) {
        showSimpleNotification(
          title: title ?? '',
          body: body ?? '',
          payload: message.data,
          channelKey: message.data['type'] == 'application_reminder'
              ? 'application_reminders'
              : 'general_alerts',
        );
      }
    });

    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      debugPrint('A new onMessageOpenedApp event was published!');
      NotificationController.handleFcmTap(message.data);
    });
  }

  static String _reminderOptIn(String uid) =>
      'application_reminder_opt_in_$uid';

  static Future<void> _restoreReminderDevice() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    final prefs = await SharedPreferences.getInstance();
    final locale = prefs.getString(_reminderOptIn(uid));
    if (locale != null && FirebaseAuth.instance.currentUser?.uid == uid) {
      await syncApplicationReminderDevice(locale);
    }
  }

  static Future<void> syncApplicationReminderDevice(
    String locale, {
    bool askPermission = false,
  }) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    try {
      if (askPermission &&
          !await AwesomeNotifications().isNotificationAllowed()) {
        await AwesomeNotifications().requestPermissionToSendNotifications();
      }
      if (!await AwesomeNotifications().isNotificationAllowed()) return;
      final token = await FirebaseMessaging.instance.getToken();
      if (token == null || FirebaseAuth.instance.currentUser?.uid != uid)
        return;
      await RemoteLibraryDataSource().updateReminderDevice(
        token,
        locale: locale == 'en' ? 'en' : 'id',
      );
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_reminderOptIn(uid), locale);
    } catch (_) {
      // The durable reminder still appears in the in-app inbox.
      debugPrint('Application reminder device registration failed');
    }
  }

  static Future<void> unregisterApplicationReminderDevice() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      if (!prefs.containsKey(_reminderOptIn(uid))) return;
      final token = await FirebaseMessaging.instance.getToken();
      if (token != null)
        await RemoteLibraryDataSource().updateReminderDevice(
          token,
          locale: 'id',
          remove: true,
        );
    } catch (_) {
      try {
        await FirebaseMessaging.instance.deleteToken();
      } catch (_) {
        debugPrint('Application reminder device removal failed');
      }
    }
  }

  /// Saves the FCM token via the backend (Stage 0 — replaces the direct
  /// Firestore write). The backend merges it into users/{uid}, so the Firebase
  /// Console can still send targeted or broadcast notifications.
  static Future<void> _saveFcmToken(String? token) async {
    if (token == null) return;
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    try {
      await RemoteLibraryDataSource().updateFcmToken(
        token: token,
        platform: Platform.operatingSystem,
      );
      debugPrint('FCM token saved for user $uid');
    } catch (e) {
      debugPrint('Failed to save FCM token: $e');
    }
  }

  @pragma('vm:entry-point')
  static Future<void> firebaseMessagingBackgroundHandler(
    RemoteMessage message,
  ) async {
    debugPrint("Handling a background message: ${message.messageId}");

    // Background/terminated: we must show the notification manually
    // AwesomeNotifications needs initialization first
    await AwesomeNotifications()
        .initialize('resource://drawable/notification_icon', [
          NotificationChannel(
            channelKey: 'general_alerts',
            channelName: 'General Alerts',
            channelDescription: 'General app notifications',
            defaultColor: const Color(0xFF282B4A),
            importance: NotificationImportance.High,
            channelShowBadge: true,
            playSound: true,
          ),
        ]);

    final String? title = message.notification?.title ?? message.data['title'];
    final String? body = message.notification?.body ?? message.data['body'];

    if (title != null || body != null) {
      await AwesomeNotifications().createNotification(
        content: NotificationContent(
          id: Random().nextInt(2147483647),
          channelKey: 'general_alerts',
          title: title,
          body: body,
          payload: message.data.map(
            (key, value) => MapEntry(key, value.toString()),
          ),
          notificationLayout: NotificationLayout.Default,
        ),
      );
    }
  }

  static Future<void> showSimpleNotification({
    String? title,
    required String body,
    Map<String, dynamic>? payload,
    String channelKey = 'general_alerts',
  }) async {
    await AwesomeNotifications().createNotification(
      content: NotificationContent(
        id: Random().nextInt(2147483647),
        channelKey: channelKey,
        title: title,
        body: body,
        payload: payload?.map((key, value) => MapEntry(key, value.toString())),
        notificationLayout: NotificationLayout.Default,
      ),
    );
  }

  static Future<void> showProgressNotification({
    required int id,
    required String title,
    required String body,
    required int progress,
  }) async {
    await AwesomeNotifications().createNotification(
      content: NotificationContent(
        id: id,
        channelKey: 'cv_generation',
        title: title,
        body: body,
        notificationLayout: NotificationLayout.ProgressBar,
        progress: progress.toDouble(),
        locked: true,
      ),
    );
  }

  static Future<void> requestPermissions() async {
    bool isAllowed = await AwesomeNotifications().isNotificationAllowed();
    if (!isAllowed) {
      await AwesomeNotifications().requestPermissionToSendNotifications();
    }
  }
}
