import 'package:flutter/foundation.dart';
import 'package:uniceps/core/logging/app_logger.dart';
import 'package:workmanager/workmanager.dart';

class Scheduler {
  static const String syncTaskKey = 'uniceps_background_sync';
  static const String lastSeenTaskKey = 'uniceps_last_seen_task';

  /// Initialize WorkManager (Call this in `main()` after `WidgetsFlutterBinding.ensureInitialized()`)
  static Future<void> initialize(Function callbackDispatcher) async {
    debugPrint('initializing Scheduler!');
    await Workmanager().initialize(
      callbackDispatcher,
      isInDebugMode: kDebugMode, // Set to true to see local notifications when task runs
    );
  }

  /// Register a periodic background task (Minimum frequency is 15 minutes)
  static Future<void> schedulePeriodicTask() async {
    debugPrint('Scheduler schedulePeriodicTask()');
    await Workmanager().registerPeriodicTask(
      'unique_$syncTaskKey',
      syncTaskKey,
      frequency: const Duration(hours: 8),
      existingWorkPolicy: ExistingPeriodicWorkPolicy.keep,
      // existingWorkPolicy: ExistingPeriodicWorkPolicy.replace,
      constraints: Constraints(
        networkType: NetworkType.connected, // Runs only when connected to internet
      ),
    );
    await Workmanager().registerPeriodicTask(
      'unique_$lastSeenTaskKey',
      lastSeenTaskKey,
      frequency: const Duration(hours: 8),
      existingWorkPolicy: ExistingPeriodicWorkPolicy.keep,
      // existingWorkPolicy: ExistingPeriodicWorkPolicy.replace,
      constraints: Constraints(
        networkType: NetworkType.connected, // Runs only when connected to internet
      ),
    );
  }

  /// Register a one-off background task
  static Future<void> scheduleOneOffTask() async {
    logger.i('Scheduler syncTaskKey()!');
    await Workmanager().registerOneOffTask(
      'unique_oneoff_$syncTaskKey',
      syncTaskKey,
      initialDelay: const Duration(seconds: 10),
      constraints: Constraints(networkType: NetworkType.connected),
    );
    logger.i('Scheduler lastSeenTaskKey()!');
    await Workmanager().registerOneOffTask(
      'unique_oneoff_$lastSeenTaskKey',
      lastSeenTaskKey,
      initialDelay: const Duration(seconds: 10),
      constraints: Constraints(networkType: NetworkType.connected),
    );
  }

  /// Cancel all background tasks
  static Future<void> cancelAll() async {
    debugPrint('Scheduler cancelAll()!');
    await Workmanager().cancelAll();
  }
}
