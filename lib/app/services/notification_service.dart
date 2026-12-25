import 'dart:io';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  // NotificationService({required AppConfigsService configsService}) : _configsService = configsService;
  // final AppConfigsService _configsService;

  static final FlutterLocalNotificationsPlugin _notificationsPlugin = FlutterLocalNotificationsPlugin();

  var _uniqueNotificationCounter = 0; // 0 - 999 for normal Notifications
  Future<void> handleForegroundNotification(RemoteMessage message) async {
    // final locale = await AppLocalizations.delegate.load(_configsService.configs.appLanguage);
    showNotification(
      id: ++_uniqueNotificationCounter,
      title: message.notification?.title ?? '',
      body: message.notification?.body ?? '',
      onlyAlertOnce: false,
    );
  }

  static Future<void> init({bool requestPermissionOnInit = false}) async {
    const AndroidInitializationSettings androidInit = AndroidInitializationSettings('ic_stat');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );

    const initSettings = InitializationSettings(android: androidInit, iOS: iosSettings);
    await _notificationsPlugin.initialize(initSettings);

    if (requestPermissionOnInit) {
      await requestPermission();
    }
  }

  static Future<void> showNotification({
    required int id,
    required String title,
    required String body,
    bool onlyAlertOnce = false,
    bool ongoing = false,
    bool autoCancel = true,
    bool usesChronometer = false,
    String? payload,
    int? when,
  }) async {
    final androidDetails = AndroidNotificationDetails(
      'default_channel',
      'Default Notifications',
      styleInformation: BigTextStyleInformation(body),
      importance: Importance.max,
      priority: Priority.high,
      onlyAlertOnce: onlyAlertOnce,
      ongoing: ongoing, // 👈 makes it non-dismissible
      autoCancel: autoCancel, // 👈 prevents swipe dismissal
      usesChronometer: usesChronometer,
      when: when,
    );

    await _notificationsPlugin.show(id, title, body, NotificationDetails(android: androidDetails), payload: payload);
  }

  static Future<void> scheduleNotification(
    int id,
    String? title,
    String? body,
    tz.TZDateTime scheduledDate,
    NotificationDetails notificationDetails, {
    AndroidScheduleMode androidScheduleMode = .inexact,
    String? payload,
    DateTimeComponents? matchDateTimeComponents,
  }) async {
    _notificationsPlugin.zonedSchedule(
      id,
      title,
      body,
      scheduledDate,
      notificationDetails,
      androidScheduleMode: .inexact,
      payload: payload,
      matchDateTimeComponents: matchDateTimeComponents,
    );
  }

  static Future<bool> requestPermission() async {
    if (Platform.isAndroid) {
      final androidImpl = _notificationsPlugin
          .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
      final granted = await androidImpl?.requestNotificationsPermission();
      return granted ?? false;
    }

    if (Platform.isIOS) {
      final settings = await FirebaseMessaging.instance.requestPermission(
        alert: true,
        announcement: false,
        badge: true,
        carPlay: false,
        criticalAlert: false,
        provisional: false,
        sound: true,
      );

      return settings.authorizationStatus == AuthorizationStatus.authorized ||
          settings.authorizationStatus == AuthorizationStatus.provisional;
    }

    return false;
  }

  static Future<bool> isPermissionGranted() async {
    if (Platform.isAndroid) {
      final androidImpl = _notificationsPlugin
          .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
      return await androidImpl?.areNotificationsEnabled() ?? false;
    }

    if (Platform.isIOS) {
      final settings = await FirebaseMessaging.instance.getNotificationSettings();
      return settings.authorizationStatus == AuthorizationStatus.authorized ||
          settings.authorizationStatus == AuthorizationStatus.provisional;
    }

    return false;
  }

  static Future<void> close(int id) async {
    await _notificationsPlugin.cancel(id);
  }

  static Future<void> closeAll() async {
    await _notificationsPlugin.cancelAll();
  }

  static Future<List<PendingNotificationRequest>> pendingNotificationRequests() =>
      _notificationsPlugin.pendingNotificationRequests();

  static Future<void> zonedSchedule(
    int id,
    String title,
    String body,
    tz.TZDateTime scheduledDate,
    NotificationDetails details, {
    AndroidScheduleMode mode = .inexact,
  }) async => _notificationsPlugin.zonedSchedule(id, title, body, scheduledDate, details, androidScheduleMode: mode);
}
