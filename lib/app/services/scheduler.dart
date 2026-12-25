import 'package:uniceps/core/logging/app_logger.dart';
import 'package:workmanager/workmanager.dart';

class Scheduler {
  static const String syncTaskKey = 'uniceps_background_sync';
  static const String lastSeenTaskKey = 'uniceps_last_seen_task';

  /// Initialize WorkManager (Call this in `main()` after `WidgetsFlutterBinding.ensureInitialized()`)
  static Future<void> initialize(Function callbackDispatcher) async {
    logger.i('initializing Scheduler!');
    await Workmanager().initialize(callbackDispatcher);
  }

  /// Register a periodic background task (Minimum frequency is 15 minutes)
  static Future<void> schedulePeriodicTask() async {
    logger.i('Scheduler schedulePeriodicTask()');
    await Workmanager().registerPeriodicTask(
      syncTaskKey,
      syncTaskKey,
      frequency: const Duration(minutes: String.fromEnvironment('VERSION_SUFFIX') == '' ? 60 : 15),
      existingWorkPolicy: ExistingPeriodicWorkPolicy.keep,
      // existingWorkPolicy: ExistingPeriodicWorkPolicy.replace,
      constraints: Constraints(networkType: NetworkType.connected),
    );
    await Workmanager().registerPeriodicTask(
      lastSeenTaskKey,
      lastSeenTaskKey,
      frequency: const Duration(minutes: String.fromEnvironment('VERSION_SUFFIX') == '' ? 60 : 15),
      existingWorkPolicy: ExistingPeriodicWorkPolicy.keep,
      // existingWorkPolicy: ExistingPeriodicWorkPolicy.replace,
      constraints: Constraints(networkType: NetworkType.connected),
    );
  }

  /// Register a one-off background task
  static Future<void> scheduleOneOffTask() async {
    logger.i('Scheduler syncTaskKey()!');
    await Workmanager().registerOneOffTask(
      syncTaskKey,
      syncTaskKey,
      initialDelay: const Duration(seconds: 1),
      constraints: Constraints(networkType: NetworkType.connected),
    );
    logger.i('Scheduler lastSeenTaskKey()!');
    await Workmanager().registerOneOffTask(
      lastSeenTaskKey,
      lastSeenTaskKey,
      initialDelay: const Duration(seconds: 1),
      constraints: Constraints(networkType: NetworkType.connected),
    );
  }

  /// Cancel all background tasks
  static Future<void> cancelAll() async {
    logger.i('Scheduler cancelAll()!');
    await Workmanager().cancelAll();
  }
}
