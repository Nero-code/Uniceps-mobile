import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:uniceps/app/data/services/sync/sync_orchestrator.dart';
import 'package:uniceps/app/data/services/token/token_service_simple.dart';
import 'package:uniceps/app/presentation/auth/screens/email_auth_screen.dart';
import 'package:uniceps/app/presentation/blocs/account/account_cubit.dart';
import 'package:uniceps/app/presentation/blocs/app_config/app_config_cubit.dart';
import 'package:uniceps/app/presentation/blocs/exercise_lib/lib_sync_cubit.dart';
import 'package:uniceps/app/presentation/blocs/membership/membership_bloc.dart';
import 'package:uniceps/app/presentation/blocs/profile/profile_cubit.dart';
import 'package:uniceps/app/presentation/blocs/update/update_cubit.dart';
import 'package:uniceps/app/presentation/diet_logger/blocs/diet_logger/diet_logger_bloc.dart';
import 'package:uniceps/app/presentation/diet_logger/screens/diet_logger_screen.dart';
import 'package:uniceps/app/presentation/diet_logger/screens/ingredients_screen.dart';
import 'package:uniceps/app/presentation/home/blocs/current_routine/current_routine_cubit.dart';
import 'package:uniceps/app/presentation/home/blocs/daily_quote/daily_quote_cubit.dart';
import 'package:uniceps/app/presentation/home/blocs/session/session_bloc.dart';
import 'package:uniceps/app/presentation/home/screens/cap_about_screen.dart';
import 'package:uniceps/app/presentation/home/screens/home_screen.dart';
import 'package:uniceps/app/presentation/measurement/screens/measurement_screen.dart';
import 'package:uniceps/app/presentation/performance/screens/analytics_screen.dart';
import 'package:uniceps/app/presentation/profile/screens/profile_screen.dart';
import 'package:uniceps/app/presentation/profile_initial/screens/profile_initial_screen.dart';
import 'package:uniceps/app/presentation/routine/screens/routines_heat_screen.dart';
import 'package:uniceps/app/presentation/settings/screens/about_screen.dart';
import 'package:uniceps/app/presentation/settings/screens/settings_screen.dart';
import 'package:uniceps/app/services/file_handler_service.dart';
import 'package:uniceps/app/services/notification_service.dart';
import 'package:uniceps/app/services/scheduler.dart';
import 'package:uniceps/core/Themes/light_theme.dart';
import 'package:uniceps/core/logging/app_logger.dart';
import 'package:uniceps/firebase_options.dart';
import 'package:uniceps/injection_dependency.dart' as di;
import 'package:uniceps/l10n/app_localizations.dart';
import 'package:uniceps/splash.dart';
import 'package:workmanager/workmanager.dart';

import 'core/constants/app_routes.dart';

/// Top-level callback dispatcher for WorkManager.
/// Must be outside any class or static, and marked with @pragma('vm:entry-point').
@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    try {
      debugPrint('Scheduler: Started background task: $task');
      // 1. Initialize Flutter bindings & Hive in this background isolate
      WidgetsFlutterBinding.ensureInitialized();
      await Hive.initFlutter();

      // 2. Initialize Dependency Injection (GetIt) if not already initialized
      await di.init();

      debugPrint('Scheduler: Before SyncAll()');

      switch (task) {
        // Perform your background task here
        case Scheduler.syncTaskKey:
          // 3. Resolve your UseCase/Service from GetIt
          logger.i('Scheduler: Executing background sync task...');
          final syncOrchestrator = di.sl<SyncOrchestrator>();
          await syncOrchestrator.syncAll();
          debugPrint('Executing background sync task...');

          break;
        case Scheduler.lastSeenTaskKey:
          logger.i('Scheduler: lastSeenTaskKey background task: $task');

          final tokenService = di.sl<SimpleTokenService>();
          await tokenService.validateToken();
          debugPrint('lastSeenTaskKey DONE!');
          break;
        default:
          debugPrint('Scheduler: Unknown background task: $task');
          break;
      }
      return Future.value(true);
    } catch (e) {
      debugPrint('Scheduler: Error executing background task: $e');
      return Future.value(false);
    }
  });
}

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  logger.i("${message.toMap()}");
  // 1. Always initialize Firebase first in background isolates
  await Firebase.initializeApp();

  // 2. Initialize your local notifications plugin
  await NotificationService.init();

  // 3. Extract custom data or fallback to notification title/body
  final data = message.data;
  final title = data['title'] ?? message.notification?.title ?? 'Background Notification';
  final body = data['body'] ?? message.notification?.body ?? 'You have a new message';

  // 4. Customize and show the notification using your expanded property set
  await NotificationService.showNotification(
    id: message.hashCode,
    title: title,
    body: body,
    ongoing: false, // Set to true if you want it sticky
    autoCancel: true,
    payload: data['route'], // Pass custom deep-link data
  );
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  await di.init();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  final googleSignIn = GoogleSignIn.instance;
  await googleSignIn.initialize(serverClientId: const String.fromEnvironment('GOOGLE_WEB_CLIENT_ID'));

  print('---------------------------------------------');
  print(String.fromEnvironment('GOOGLE_WEB_CLIENT_ID'));
  print('---------------------------------------------');

  await Scheduler.initialize(callbackDispatcher);
  await Scheduler.schedulePeriodicTask();
  // await Scheduler.scheduleOneOffTask();

  final notificationService = NotificationService(configsService: di.sl());
  await NotificationService.init();

  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
  FirebaseMessaging.onMessage.listen(notificationService.handleForegroundNotification);

  FileHandlerService().init();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) =>
              AccountCubit(accountUsecases: di.sl(), syncOrchestrator: di.sl(), authUsecases: di.sl())
                ..getUserAccount(),
          lazy: false,
        ),
        BlocProvider(create: (context) => ProfileCubit(di.sl())..getProfile(), lazy: false),
        BlocProvider(create: (context) => MembershipBloc(di.sl())..add(const .getCurrentPlan()), lazy: false),

        BlocProvider(create: (context) => CurrentRoutineCubit(commands: di.sl())..getCurrentRoutine(), lazy: false),
        BlocProvider(create: (context) => SessionBloc(commands: di.sl())..add(const .getLastActiveSession())),

        BlocProvider(create: (context) => AppConfigCubit(appConfigsService: di.sl())..loadConfigs(), lazy: false),
        BlocProvider(create: (context) => DailyQuoteCubit(di.sl())..getQuote()),
        BlocProvider(create: (context) => LibSyncCubit(di.sl())),

        BlocProvider(create: (context) => UpdateCubit(service: di.sl())..checkAppUpdate()),
        BlocProvider(create: (context) => DietLoggerBloc(commands: di.sl())..add(const .started())),
      ],
      child: BlocBuilder<AppConfigCubit, AppConfigState>(
        builder: (context, state) {
          return MaterialApp(
            navigatorKey: FileHandlerService().navigatorKey,
            debugShowCheckedModeBanner: false,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: state.config.appLanguage,
            restorationScopeId: "root",
            title: 'Uniceps',
            theme: lightTheme,
            initialRoute: AppRoutes.splash,
            routes: {
              //  MAIN
              AppRoutes.splash: (_) => const SplashScreen(),
              AppRoutes.profileInitial: (_) => const ProfileInitialScreen(),
              AppRoutes.profile: (_) => const ProfileScreen(),
              AppRoutes.home: (_) => const HomeScreen(),

              // ROUTINE
              AppRoutes.routineManager: (_) => const RoutinesHeatScreen(),

              //  AUTH
              AppRoutes.auth: (_) => const EmailAuthScreen(),

              // SETTINGS
              AppRoutes.settings: (_) => const SettingsScreen(),
              AppRoutes.measurements: (_) => const MeasurementScreen(),
              AppRoutes.performance: (_) => const AnalyticsScreen(),
              // AppRoutes.plans: (_) => const PlansScreen(),

              // DIET
              AppRoutes.dietLogger: (_) => const DietLoggerScreen(),
              AppRoutes.diet: (_) => const IngredientsScreen(),

              //  AUX
              AppRoutes.about: (_) => const AboutScreen(),
              AppRoutes.capAbout: (_) => const CapAboutScreen(),
            },
          );
        },
      ),
    );
  }
}
