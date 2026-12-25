import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:uniceps/app/data/sources/local/dal_measurements/measurements_local_source.dart';
import 'package:uniceps/app/data/sources/local/dal_practice/t_session_local_source.dart';
import 'package:uniceps/app/services/app_configs_service.dart';
import 'package:uniceps/app/services/notification_service.dart';
import 'package:uniceps/core/logging/app_logger.dart';

abstract class LocalReminderService {
  Future<void> initialize();
  Future<bool> requestPermission();
  Future<bool> isPermissionGranted();

  // Workout session lifecycle hooks
  Future<void> onWorkoutStarted(DateTime startedAt);
  Future<void> onWorkoutCompleted({required DateTime startedAt, required DateTime completedAt});

  // Monthly measurement lifecycle hook
  Future<void> onMeasurementsLogged(DateTime loggedAt);

  // Independent feature toggles and state reconciliation
  Future<void> setWorkoutRemindersEnabled(bool enabled);
  Future<void> setMeasurementRemindersEnabled(bool enabled);
  Future<void> syncAllReminders();
}

class FlutterLocalReminderService implements LocalReminderService {
  final ITSessionLocalSourceContract _sessionSource;
  final IMeasurementsLocalSource _measurementSource;
  final AppConfigsService _configsService;
  // final SharedPreferences _prefs;

  // Isolated notification IDs: avoids collisions with active workout (ongoing) or FCM alerts.
  static const int _workoutBaseId = 1000; // 2001 (Mon) .. 2007 (Sun)
  static const int _measurementId = 1032;

  static const String _workoutChannelId = 'uniceps_workout_reminders';
  static const String _workoutChannelName = 'Workout Reminders';

  static const String _measurementChannelId = 'uniceps_measurement_reminders';
  static const String _measurementChannelName = 'Monthly Measurement Reminder';

  // static const String _keyWorkoutEnabled = 'uniceps_workout_reminder_enabled';
  // static const String _keyMeasurementEnabled = 'uniceps_measurement_reminder_enabled';
  // static const String _keyLastMeasurementIso = 'uniceps_last_measurement_iso';

  const FlutterLocalReminderService({
    required ITSessionLocalSourceContract sessionSource,

    required AppConfigsService configsService,
    required SharedPreferences prefs,
    required IMeasurementsLocalSource measurementSource,
  }) : _measurementSource = measurementSource,
       _sessionSource = sessionSource,
       _configsService = configsService
  // _prefs = prefs
  ;

  int _workoutId(int weekday) => _workoutBaseId + weekday;

  @override
  Future<void> initialize() async {
    tz.initializeTimeZones();
    final timezoneInfo = await FlutterTimezone.getLocalTimezone();
    tz.setLocalLocation(tz.getLocation(timezoneInfo.identifier));

    await syncAllReminders();
  }

  @override
  Future<bool> requestPermission() => NotificationService.requestPermission();

  @override
  Future<bool> isPermissionGranted() => NotificationService.isPermissionGranted();

  // ===========================================================================
  // Workout Reminders (Backed by ITSessionLocalSourceContract)
  // ===========================================================================

  @override
  Future<void> onWorkoutStarted(DateTime startedAt) async {
    // Cancel only today's scheduled workout reminder so other days stay intact.
    await NotificationService.close(_workoutId(startedAt.weekday));
  }

  @override
  Future<void> onWorkoutCompleted({required DateTime startedAt, required DateTime completedAt}) async {
    if (!_isWorkoutEnabled()) return;
    if (!await isPermissionGranted()) return;

    // Read sessions from ITSessionLocalSourceContract to pick the latest session for this weekday.
    final latestForWeekday = await _latestSessionStartForWeekday(startedAt.weekday);
    final anchorStart = latestForWeekday ?? startedAt;

    final nextDate = _nextWorkoutReminderDate(anchorStart);
    logger.d('notification nextDate: $nextDate');
    await _upsertReminder(
      id: _workoutId(anchorStart.weekday),
      title: _configsService.configs.appLanguage.languageCode == 'en'
          ? 'Workout starting soon'
          : 'التمرين على وشك البدء',
      body: _configsService.configs.appLanguage.languageCode == 'en'
          ? 'Your usual workout starts in 30 minutes.'
          : 'يبدأ تمرينك المعتاد خلال 30 دقيقة.',
      scheduledDate: nextDate,
      channelId: _workoutChannelId,
      channelName: _workoutChannelName,
    );
  }

  Future<DateTime?> _latestSessionStartForWeekday(int weekday) async {
    final sessions = await _sessionSource.getAllSessions();

    // Adjust field names below (e.g., startedAt / startTime / date) to match TSessionModel.
    final matching = sessions.where((s) => s.createdAt.weekday == weekday).toList();
    if (matching.isEmpty) return null;

    matching.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return matching.first.createdAt;
  }

  tz.TZDateTime _nextWorkoutReminderDate(DateTime sessionStart) {
    final now = tz.TZDateTime.now(tz.local);
    final reminderTime = sessionStart.subtract(const Duration(hours: 1));

    // 1. Create a candidate date for TODAY at the target hour & minute
    var candidate = tz.TZDateTime(tz.local, now.year, now.month, now.day, reminderTime.hour, reminderTime.minute);

    // 2. Calculate days until target weekday (0..6)
    int daysUntil = (sessionStart.weekday - candidate.weekday + 7) % 7;

    // 3. If today is the target day but the reminder time has already passed today, schedule for next week (+7 days)
    if (daysUntil == 0 && !candidate.isAfter(now)) {
      daysUntil = 7;
    }
    logger.d(
      '_nextWorkoutReminderDate: ${tz.TZDateTime(
        tz.local,
        candidate.year,
        candidate.month,
        candidate.day + daysUntil,
        // candidate.day, // Testing
        reminderTime.hour,
        reminderTime.minute,
      ).toIso8601String()}',
    );

    // 4. Return the exact target date
    return tz.TZDateTime(
      tz.local,
      candidate.year,
      candidate.month,
      candidate.day + daysUntil,
      // candidate.day, // Testing
      reminderTime.hour,
      reminderTime.minute,
    );
  }

  // ===========================================================================
  // Monthly Measurement Reminders
  // ===========================================================================

  @override
  Future<void> onMeasurementsLogged(DateTime loggedAt) async {
    // await _prefs.setString(_keyLastMeasurementIso, loggedAt.toIso8601String());

    await NotificationService.close(_measurementId);

    if (!_isMeasurementEnabled()) return;
    if (!await isPermissionGranted()) return;

    final nextDate = _nextMeasurementReminderDate(loggedAt);
    await _upsertReminder(
      id: _measurementId,
      title: _configsService.configs.appLanguage.languageCode == 'en'
          ? 'Monthly body measurements'
          : 'القياسات الجسدية الشهرية',
      body: _configsService.configs.appLanguage.languageCode == 'en'
          ? 'Month-end is approaching—log your body measurements.'
          : 'نهاية الشهر تقترب — قم بتسجيل قياسات جسمك.',
      scheduledDate: nextDate,
      channelId: _measurementChannelId,
      channelName: _measurementChannelName,
    );
  }

  tz.TZDateTime _nextMeasurementReminderDate(DateTime? lastLoggedAt) {
    final now = tz.TZDateTime.now(tz.local);
    var year = now.year;
    var month = now.month;

    final loggedThisMonth = lastLoggedAt != null && lastLoggedAt.year == now.year && lastLoggedAt.month == now.month;

    if (loggedThisMonth) {
      month += 1;
      if (month > 12) {
        month = 1;
        year += 1;
      }
    }

    var candidate = _penultimateDayAt6PM(year, month);
    if (!candidate.isAfter(now)) {
      month += 1;
      if (month > 12) {
        month = 1;
        year += 1;
      }
      candidate = _penultimateDayAt6PM(year, month);
    }

    return candidate;
  }

  tz.TZDateTime _penultimateDayAt6PM(int year, int month) {
    // Normalize year and month properly
    final firstOfNextMonth = (month == 12) ? DateTime(year + 1, 1, 1) : DateTime(year, month + 1, 1);
    final lastDayOfMonth = firstOfNextMonth.subtract(const Duration(days: 1)).day;
    final targetDay = lastDayOfMonth - 1;
    return tz.TZDateTime(tz.local, year, month, targetDay, 18, 0);
  }

  // ===========================================================================
  // Toggles, Deduplication & Reconciliation
  // ===========================================================================

  // bool _isWorkoutEnabled() => _prefs.getBool(_keyWorkoutEnabled) ?? true;
  // bool _isMeasurementEnabled() => _prefs.getBool(_keyMeasurementEnabled) ?? true;
  bool _isWorkoutEnabled() => _configsService.configs.workoutReminderEnabled;
  bool _isMeasurementEnabled() => _configsService.configs.measurementReminderEnabled;

  @override
  Future<void> setWorkoutRemindersEnabled(bool enabled) async {
    // await _prefs.setBool(_keyWorkoutEnabled, enabled);

    if (!enabled) {
      // Cancel only workout reminder IDs (2001..2007); never call cancelAll().
      for (int weekday = 1; weekday <= 7; weekday++) {
        await NotificationService.close(_workoutId(weekday));
      }
      return;
    }

    await _syncWorkoutReminders();
  }

  @override
  Future<void> setMeasurementRemindersEnabled(bool enabled) async {
    // await _prefs.setBool(_keyMeasurementEnabled, enabled);

    if (!enabled) {
      await NotificationService.close(_measurementId);
      return;
    }

    await _syncMeasurementReminder();
  }

  @override
  Future<void> syncAllReminders() async {
    if (!await isPermissionGranted()) return;
    await _syncWorkoutReminders();
    await _syncMeasurementReminder();
  }

  Future<void> _syncWorkoutReminders() async {
    if (!_isWorkoutEnabled()) return;

    final sessions = await _sessionSource.getAllSessions();
    final Map<int, DateTime> latestByWeekday = {};

    // Adjust `s.startedAt` to match your TSessionModel start-time field.
    for (final s in sessions) {
      final existing = latestByWeekday[s.createdAt.weekday];
      if (existing == null || s.createdAt.isAfter(existing)) {
        latestByWeekday[s.createdAt.weekday] = s.createdAt;
      }
    }

    for (final entry in latestByWeekday.entries) {
      final nextDate = _nextWorkoutReminderDate(entry.value);
      logger.d('_syncWorkoutReminders: $nextDate');
      await _upsertReminder(
        id: _workoutId(entry.key),
        title: _configsService.configs.appLanguage.languageCode == 'en'
            ? 'Workout starting soon'
            : 'التمرين على وشك البدء',
        body: _configsService.configs.appLanguage.languageCode == 'en'
            ? 'Your usual workout starts in 30 minutes.'
            : 'يبدأ تمرينك المعتاد خلال 30 دقيقة.',
        scheduledDate: nextDate,
        channelId: _workoutChannelId,
        channelName: _workoutChannelName,
      );
    }
  }

  Future<void> _syncMeasurementReminder() async {
    if (!_isMeasurementEnabled()) return;

    // final rawIso = _prefs.getString(_keyLastMeasurementIso);

    final lastLogged = await _measurementSource
        .getMeasurements()
        .then((list) => list.map((e) => e.checkDate).toList())
        .then((dates) => (dates..sort()).lastOrNull);
    final nextDate = _nextMeasurementReminderDate(lastLogged);
    logger.d('_syncMeasurementReminder: $nextDate');
    await _upsertReminder(
      id: _measurementId,
      title: _configsService.configs.appLanguage.languageCode == 'en'
          ? 'Monthly body measurements'
          : 'القياسات الجسدية الشهرية',
      body: _configsService.configs.appLanguage.languageCode == 'en'
          ? 'Month-end is approaching—log your body measurements.'
          : 'نهاية الشهر تقترب — قم بتسجيل قياسات جسمك.',
      scheduledDate: nextDate,
      channelId: _measurementChannelId,
      channelName: _measurementChannelName,
    );
  }

  /// Replaces any existing pending reminder with the same ID to prevent duplicates or collisions.
  Future<void> _upsertReminder({
    required int id,
    required String title,
    required String body,
    required tz.TZDateTime scheduledDate,
    required String channelId,
    required String channelName,
    String? subText,
    Color? color,
    bool useBigNotification = false,
  }) async {
    final pending = await NotificationService.pendingNotificationRequests();
    if (pending.any((item) => item.id == id)) {
      await NotificationService.close(id);
    }

    final details = NotificationDetails(
      android: AndroidNotificationDetails(
        channelId,
        channelName,
        icon: 'ic_stat',
        importance: Importance.max,
        priority: Priority.max,
        largeIcon: const DrawableResourceAndroidBitmap('@mipmap/ic_stat'), // Brand Logo on right side
        color: color, // Vibrant Amber Brand Accent Color

        category: AndroidNotificationCategory.reminder,
        visibility: NotificationVisibility.public,

        // Subtext Header (Shows next to App Name in System Drawer)
        subText: subText,

        // Sound & Haptics
        enableVibration: true,
        vibrationPattern: Int64List.fromList([0, 400, 200, 400]),
        // vibrationPattern: vibrationPattern,
        styleInformation: useBigNotification
            ? BigTextStyleInformation(
                body,
                contentTitle: title,
                summaryText: 'Uniceps Fitness',
                htmlFormatContentTitle: true,
                htmlFormatBigText: true,
              )
            : null,
      ),
      iOS: const DarwinNotificationDetails(),
    );

    await NotificationService.zonedSchedule(id, title, body, scheduledDate, details);
  }
}
