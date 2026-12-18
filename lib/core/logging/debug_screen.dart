// ignore_for_file: avoid_print

import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:intl/intl.dart';
import 'package:timezone/timezone.dart';
import 'package:uniceps/app/data/services/media_helper.dart';
import 'package:uniceps/app/data/services/token/token_service_simple.dart';
import 'package:uniceps/app/data/sources/remote/dal_routine/exercises_remote_source.dart';
import 'package:uniceps/app/domain/classes/account_entities/membership.dart';
import 'package:uniceps/app/presentation/home/dialogs/membership_congrats_dialog.dart';
import 'package:uniceps/app/presentation/home/dialogs/update_app_dialog.dart';
import 'package:uniceps/app/presentation/routine/widgets/progress_widget.dart';
import 'package:uniceps/app/services/device_info_sync_service.dart';
import 'package:uniceps/app/services/exercise_lib_sync_service.dart';
import 'package:uniceps/app/services/notification_service.dart';
import 'package:uniceps/app/services/reminders_service.dart';
import 'package:uniceps/app/services/scheduler.dart';
import 'package:uniceps/core/helpers/version.dart';
import 'package:uniceps/core/logging/app_logger.dart';
import 'package:uniceps/injection_dependency.dart';

class DebugScreen extends StatefulWidget {
  const DebugScreen({super.key});

  @override
  State<DebugScreen> createState() => _DebugScreenState();
}

class _DebugScreenState extends State<DebugScreen> {
  final mediaHelper = sl<MediaHelper>();
  final exerciseRemoteS = sl<IExercisesRemoteSourceContract>();
  final exerciseSync = sl<ExerciseLibSyncService>();

  @override
  Widget build(BuildContext context) {
    final screen = MediaQuery.sizeOf(context);
    final theme = Theme.of(context);
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: .center,
          spacing: 15,
          children: [
            SizedBox(height: 50, width: screen.width),
            ElevatedButton(
              onPressed: () async {
                final keys = await mediaHelper.getImageKeys();
                final image = await mediaHelper.getImage(keys.first);
                logger.t(
                  'does image exist? ${image != null}'
                  '\n'
                  'image size = ${image != null ? NumberFormat.decimalPattern().format(image.lengthInBytes) : 0}'
                  '\n'
                  'image name: ${keys.first}'
                  '',
                );
              },
              child: const Text('check exercise images'),
            ),
            ElevatedButton(
              onPressed: () async {
                final keys = await mediaHelper.getImageKeys();
                final image = await exerciseRemoteS.getExerciseImage(keys.first);
                logger.t(
                  'image name: ${keys.first}'
                  '\n'
                  'image size = ${NumberFormat.decimalPattern().format(image.lengthInBytes)}'
                  '',
                );
              },
              child: const Text('get exercise images'),
            ),
            ElevatedButton(
              onPressed: () async {
                print('==============================');
                print(DateFormat.jms().format(DateTime.now()));
                print('==============================');
                // exerciseSync.resyncExercises();
                showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    content: StreamBuilder(
                      stream: exerciseSync.resyncExercises(),
                      builder: (context, snapshot) {
                        if (snapshot.hasData) {
                          return snapshot.data!.fold(
                            (l) => ProgressWidget(percent: 0, title: Text("$l")),
                            (r) => ProgressWidget(percent: r, title: const Text('')),
                          );
                        }
                        return const SizedBox(width: 50, height: 50, child: CircularProgressIndicator());
                      },
                    ),
                  ),
                );
                print('==============================');
                print(DateFormat.jms().format(DateTime.now()));
                print('==============================');
              },
              child: const Text('reSync Exercises'),
            ),
            ElevatedButton(
              onPressed: () async {
                // Scheduler.schedulePeriodicTask();
                Scheduler.scheduleOneOffTask();
                final tokenService = sl<SimpleTokenService>();
                await tokenService.validateToken();
                logger.t("token validated!!!");
              },
              child: const Text('schedulePeriodicTask'),
            ),
            ElevatedButton(
              onPressed: () async {
                final googleSignIn = GoogleSignIn.instance;
                // final account = await googleSignIn.attemptLightweightAuthentication();
                // if (account != null) {
                //   final client = sl<ClientHelper>();
                //   final res = await client.postHandler(ApiRoutes.domain, ApiRoutes.googleSignIn, {
                //     "idToken": account.authentication.idToken,
                //   });
                //   print(res);
                // }

                try {
                  await googleSignIn.authenticate();
                } catch (e) {
                  return;
                }
              },
              child: const Text('signin with google'),
            ),
            ElevatedButton(
              onPressed: () async {
                final googleSignIn = GoogleSignIn.instance;
                await googleSignIn.signOut();
              },
              child: const Text('logout from google'),
            ),
            ElevatedButton(
              onPressed: () async {
                showDialog(
                  context: context,
                  builder: (context) => MembershipCongratsDialog(
                    membership: Membership(
                      planName: 'planName',
                      planId: 'planId',
                      price: 1,
                      startDate: DateTime.now().subtract(const Duration(days: 5)),
                      endDate: DateTime.now(),
                      isNotified: false,
                      isActive: true,
                      isGift: false,
                    ),
                  ),
                );
              },
              child: const Text('show congrats dialog'),
            ),
            ElevatedButton(
              onPressed: () async {
                final reminderService = sl<LocalReminderService>();
                await reminderService.initialize();
                final date = TZDateTime.now(local).add(const Duration(seconds: 1));
                print('-----------------------');
                print('scheduleDate: $date');
                print('');
                print('-----------------------');
                final details = NotificationDetails(
                  android: AndroidNotificationDetails(
                    'workout',
                    'workout_channel',
                    icon: 'ic_stat',
                    importance: Importance.max,
                    priority: Priority.max,
                    largeIcon: const DrawableResourceAndroidBitmap('@mipmap/ic_stat'), // Brand Logo on right side
                    color: theme.colorScheme.primary, // Vibrant Amber Brand Accent Color

                    category: AndroidNotificationCategory.reminder,
                    visibility: NotificationVisibility.public,

                    // Subtext Header (Shows next to App Name in System Drawer)
                    subText: 'Workout Starting Soon ⏱️',

                    // Sound & Haptics
                    enableVibration: true,
                    // vibrationPattern: vibrationPattern,

                    // Expandable Rich Style
                    styleInformation: const BigTextStyleInformation(
                      'body',
                      contentTitle: 'title',
                      summaryText: 'Uniceps Fitness',
                      htmlFormatContentTitle: true,
                      htmlFormatBigText: true,
                    ),

                    // styleInformation: BigPictureStyleInformation(
                    //   FilePathAndroidBitmap('@mipmap/ic_launcher'), // Full banner image
                    //   largeIcon: DrawableResourceAndroidBitmap('@mipmap/ic_launcher'), // Avatar when expanded
                    //   contentTitle: 'title',
                    //   summaryText: 'body',
                    //   htmlFormatContentTitle: true,
                    //   htmlFormatSummaryText: true,
                    // ),

                    // Direct Action Buttons (Outside the App on Android)
                    // actions: <AndroidNotificationAction>[
                    //   AndroidNotificationAction(
                    //     'start_workout',
                    //     '🏋️‍♂️ Start Now',
                    //     showsUserInterface: true, // Opens the app
                    //   ),
                    //   AndroidNotificationAction(
                    //     'snooze_15',
                    //     '⏰ Snooze 15m',
                    //     showsUserInterface: false, // Runs in background
                    //   ),
                    // ],
                  ),
                  iOS: const DarwinNotificationDetails(
                    presentAlert: true,
                    presentBadge: true,
                    presentSound: true,
                    subtitle: 'Workout Starting Soon ⏱️',
                    interruptionLevel: InterruptionLevel.timeSensitive, // Bypasses Focus modes if permitted
                  ),
                );
                NotificationService.scheduleNotification(
                  5,
                  'testing notification',
                  'This notification has:\n id: 0\n,',
                  // null,
                  // null,
                  date,
                  details,
                );
              },
              child: const Text('test reminders'),
            ),
            ElevatedButton(
              onPressed: () async {
                final reminderService = sl<LocalReminderService>();
                await reminderService.initialize();
                final date = TZDateTime.now(local).add(const Duration(seconds: 1));
                print('-----------------------');
                print('scheduleDate: $date');
                print('');
                print('-----------------------');
                reminderService.onWorkoutCompleted(
                  startedAt: DateTime.now().subtract(const Duration(days: 14)),
                  completedAt: DateTime.now().subtract(const Duration(days: 14)),
                );
                print(
                  (await NotificationService.pendingNotificationRequests())
                      .map((n) => 'id: ${n.id} title: ${n.title}\n')
                      .toList(),
                );
              },
              child: const Text('test onWorkoutCompleted'),
            ),
            ElevatedButton(
              onPressed: () async {
                NotificationService.closeAll();
              },
              child: const Text('test closeAll notifications'),
            ),
            ElevatedButton(
              onPressed: () async {
                sl<DeviceInfoSyncService>().tryAnonymouseDeviceSync();
              },
              child: const Text('test anonymouse device sync'),
            ),
            ElevatedButton(
              onPressed: () async {
                showDialog(
                  context: context,
                  builder: (context) => const UpdateAppDialog(
                    version: Version(
                      major: 1,
                      minor: 1,
                      patch: 1,
                      build: 1,
                      changeLogEn: 'changeLogEn',
                      changeLogAr:
                          'changeLogArchangeLogArchangeLogArchangeLogArchangeLogArchangeLogArchangeLogArchangeLogAr'
                          'changeLogArchangeLogArchangeLogArchangeLogArchangeLogArchangeLogArchangeLogArchangeLogAr'
                          'changeLogArchangeLogArchangeLogArchangeLogArchangeLogArchangeLogArchangeLogArchangeLogAr'
                          'changeLogArchangeLogArchangeLogArchangeLogArchangeLogArchangeLogArchangeLogArchangeLogAr'
                          'changeLogArchangeLogArchangeLogArchangeLogArchangeLogArchangeLogArchangeLogArchangeLogAr'
                          'changeLogArchangeLogArchangeLogArchangeLogArchangeLogArchangeLogArchangeLogArchangeLogAr'
                          'changeLogArchangeLogArchangeLogArchangeLogArchangeLogArchangeLogArchangeLogArchangeLogAr'
                          'changeLogArchangeLogArchangeLogArchangeLogArchangeLogArchangeLogArchangeLogArchangeLogAr'
                          'changeLogArchangeLogArchangeLogArchangeLogArchangeLogArchangeLogArchangeLogArchangeLogAr'
                          'changeLogArchangeLogArchangeLogArchangeLogArchangeLogArchangeLogArchangeLogArchangeLogAr'
                          'changeLogArchangeLogArchangeLogArchangeLogArchangeLogArchangeLogArchangeLogArchangeLogAr'
                          'changeLogArchangeLogArchangeLogArchangeLogArchangeLogArchangeLogArchangeLogArchangeLogAr'
                          'changeLogArchangeLogArchangeLogArchangeLogArchangeLogArchangeLogArchangeLogArchangeLogAr'
                          'changeLogArchangeLogArchangeLogArchangeLogArchangeLogArchangeLogArchangeLogArchangeLogAr'
                          'changeLogArchangeLogArchangeLogArchangeLogArchangeLogArchangeLogArchangeLogArchangeLogAr'
                          'changeLogArchangeLogArchangeLogArchangeLogArchangeLogArchangeLogArchangeLogArchangeLogAr',
                    ),
                  ),
                );
              },
              child: const Text('test update version dialog'),
            ),
          ],
        ),
      ),
    );
  }
}
