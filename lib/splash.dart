import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uniceps/app/presentation/blocs/exercise_lib/exercise_lib_cubit.dart';
import 'package:uniceps/app/presentation/blocs/exercise_lib/lib_sync_cubit.dart';
import 'package:uniceps/app/presentation/blocs/exercise_lib/media_downloader_cubit.dart';
import 'package:uniceps/app/presentation/blocs/profile/profile_cubit.dart';
import 'package:uniceps/core/constants/app_routes.dart';
import 'package:uniceps/core/logging/app_logger.dart';
import 'package:uniceps/injection_dependency.dart';
import 'package:uniceps/l10n/app_localizations.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final size = MediaQuery.sizeOf(context);
    final logoDimension = size.width * 0.32;

    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => ExerciseLibCubit(sl())..checkExercises()),
        BlocProvider(create: (context) => MediaDownloaderCubit(sl())),
      ],
      child: MultiBlocListener(
        listeners: [
          BlocListener<ExerciseLibCubit, ExerciseLibState>(
            listener: (context, state) {
              state.maybeWhen(
                statusGood: () {
                  logger.i('ExerciseLibCubit: statusGood');
                  context.read<LibSyncCubit>().syncLibrary();
                  context.read<ProfileCubit>().getProfile();
                },
                needsUpdate: () {
                  logger.i('ExerciseLibCubit: needsUpdate');
                  context.read<MediaDownloaderCubit>().startLibDownload();
                },
                orElse: () => logger.i('ExerciseLibCubit: orElse'),
              );
            },
          ),
          BlocListener<ProfileCubit, ProfileState>(
            listener: (context, state) => state.when(
              initial: () => logger.i('ProfileCubit: initial'),
              loading: () => logger.i('ProfileCubit: loading'),
              error: (_) {
                logger.i('ProfileCubit: notFound');
                return Navigator.pushReplacementNamed(context, AppRoutes.profileInitial);
              },
              loaded: (_) {
                logger.i('ProfileCubit: found');
                return Navigator.pushReplacementNamed(context, AppRoutes.home);
              },
            ),
          ),
        ],
        child: Scaffold(
          body: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Circular Progress Ring wrapping the Logo
                    BlocBuilder<MediaDownloaderCubit, MediaDownloaderState>(
                      builder: (context, state) {
                        if (state.status == MediaDownloaderStatus.success) {
                          context.read<ExerciseLibCubit>().checkExercises();
                        }

                        final double? progressValue = switch (state.status) {
                          MediaDownloaderStatus.initial => null,
                          MediaDownloaderStatus.downloading => state.progress,
                          MediaDownloaderStatus.success => 1.0,
                          MediaDownloaderStatus.failure => 0.0,
                        };

                        return Stack(
                          alignment: Alignment.center,
                          children: [
                            // Circular Progress Ring
                            SizedBox(
                              width: logoDimension + 36,
                              height: logoDimension + 36,
                              child: CircularProgressIndicator(
                                value: progressValue,
                                strokeWidth: 7,
                                backgroundColor: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.4),
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  state.status == MediaDownloaderStatus.failure
                                      ? Colors.redAccent
                                      : theme.colorScheme.primary,
                                ),
                                strokeCap: StrokeCap.round,
                              ),
                            ),

                            // Logo Image
                            SizedBox(
                              width: logoDimension,
                              height: logoDimension,
                              child: Padding(
                                padding: const EdgeInsets.only(left: 12, top: 30, right: 12, bottom: 12),
                                child: Image.asset('images/logo/Logo.png', fit: BoxFit.contain),
                              ),
                            ),
                          ],
                        );
                      },
                    ),

                    const SizedBox(height: 32),

                    // Status Text & Progress Percentage below the Logo
                    BlocBuilder<MediaDownloaderCubit, MediaDownloaderState>(
                      builder: (context, state) {
                        return AnimatedSwitcher(
                          duration: const Duration(milliseconds: 300),
                          child: Column(
                            key: ValueKey(state.status),
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (state.status == MediaDownloaderStatus.downloading) ...[
                                Text(
                                  '${(state.progress * 100).toInt()}%',
                                  style: theme.textTheme.headlineMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: theme.primaryColor,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  l10n.downloadingExercises,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: theme.textTheme.bodyMedium?.color?.withValues(alpha: 0.7),
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ] else if (state.status == MediaDownloaderStatus.failure) ...[
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.wifi_off_rounded, size: 20, color: Colors.redAccent.shade200),
                                    const SizedBox(width: 8),
                                    Text(
                                      l10n.errNoInternet,
                                      style: theme.textTheme.bodyMedium?.copyWith(
                                        color: Colors.redAccent.shade200,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                OutlinedButton.icon(
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: theme.primaryColor,
                                    side: BorderSide(color: theme.primaryColor),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                                  ),
                                  onPressed: () => context.read<MediaDownloaderCubit>().startLibDownload(),
                                  icon: const Icon(Icons.refresh_rounded, size: 18),
                                  label: Text(l10n.retry),
                                ),
                              ] else if (state.status == MediaDownloaderStatus.success) ...[
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.check_circle_rounded, size: 20, color: Colors.green.shade600),
                                    const SizedBox(width: 6),
                                    Text(
                                      l10n.ready,
                                      style: theme.textTheme.titleMedium?.copyWith(
                                        color: Colors.green.shade600,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ] else ...[
                                const SizedBox(height: 12),
                              ],
                            ],
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
