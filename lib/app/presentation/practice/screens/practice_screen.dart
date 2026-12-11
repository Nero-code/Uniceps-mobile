import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uniceps/app/domain/classes/practice_entities/t_session.dart';
import 'package:uniceps/app/presentation/home/blocs/current_routine/current_routine_cubit.dart';
import 'package:uniceps/app/presentation/home/blocs/session/session_bloc.dart';
import 'package:uniceps/app/presentation/home/blocs/stopwatch/stopwatch_cubit.dart';
import 'package:uniceps/app/presentation/practice/blocs/practice/practice_cubit.dart';
import 'package:uniceps/app/presentation/practice/dialogs/confirmation_dialog.dart';
import 'package:uniceps/app/presentation/practice/dialogs/rest_timer_dialog.dart';
import 'package:uniceps/app/presentation/practice/dialogs/session_results_dialog.dart';
import 'package:uniceps/app/presentation/practice/widgets/practice_body.dart';
import 'package:uniceps/app/presentation/practice/widgets/practice_header.dart';
import 'package:uniceps/app/services/notification_service.dart';
import 'package:uniceps/core/widgets/loading_page.dart';
import 'package:uniceps/injection_dependency.dart' as di;
import 'package:uniceps/l10n/app_localizations.dart';

class PracticeScreen extends StatefulWidget {
  const PracticeScreen({super.key, required this.dayName, required this.startDate});
  final String dayName;
  final DateTime startDate;
  @override
  State<PracticeScreen> createState() => _PracticeScreenState();
}

class _PracticeScreenState extends State<PracticeScreen> with WidgetsBindingObserver {
  int? expandedId, totalProgress, totalSets;
  int defaultTotalSets = 0;
  TSession? currentSession;
  double oldTotalWeights = 0.0;
  @override
  initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    super.dispose();
    WidgetsBinding.instance.removeObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final locale = AppLocalizations.of(context)!;
    if (state == AppLifecycleState.paused) {
      final createdAt = context.read<SessionBloc>().state.whenOrNull(loaded: (session) => session.createdAt);
      context.read<StopwatchCubit>().resetStopwatch();
      NotificationService.showNotification(
        id: 0,
        title: widget.dayName,
        body: locale.practiceNotificationBody,
        onlyAlertOnce: true,
        usesChronometer: true,
        when: createdAt?.millisecondsSinceEpoch,
      );
    }
    if (state == AppLifecycleState.resumed) {
      /// NotificationService.closeAll();
      context.read<StopwatchCubit>().startStopWatch(DateTime.now().difference(widget.startDate));
    }
  }

  String formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, "0");
    String hours = twoDigits(duration.inHours);
    String minutes = twoDigits(duration.inMinutes.remainder(60));
    String seconds = twoDigits(duration.inSeconds.remainder(60));

    return "$hours:$minutes:$seconds";
  }

  @override
  Widget build(BuildContext context) {
    final locale = AppLocalizations.of(context)!;
    final screenSize = MediaQuery.sizeOf(context);
    return PopScope(
      canPop: true,
      onPopInvokedWithResult: (didPop, result) {
        if (kDebugMode) {
          print("didPop:  $didPop");
          print("result:  $result");
          print("mounted: ${context.mounted}");
        }
        if (context.mounted) {
          context.read<StopwatchCubit>().resetStopwatch();
          context.read<CurrentRoutineCubit>().getCurrentRoutine();
        }
      },
      child: BlocConsumer<SessionBloc, SessionState>(
        // --------------------------------------------------------
        // Closing-Session State
        // When: (previous, current) => current is NoActiveSessionState,
        listenWhen: (previous, current) => current.maybeWhen(orElse: () => false, noActiveSession: (_, _) => true),
        listener: (context, state) {
          NotificationService.closeAll();
          // showDialog(context: context, builder: (context) => const SessionCompleteDialog());
          final session = state.whenOrNull(noActiveSession: (s, f) => s);
          if (session == null) {
            Navigator.pop(context);
            return;
          }
          showDialog(
            context: context,
            useSafeArea: false,

            builder: (context) => SessionResultsDialog(
              session: session,
              progress: (totalProgress != null && totalProgress != 0) ? (session.logs.length / totalProgress!) : 0,
              oldTotalWeights: oldTotalWeights,
              defaultTotalSets: defaultTotalSets,
            ),
          );
        },
        // --------------------------------------------------------
        buildWhen: (previous, current) => current.maybeWhen(orElse: () => false, loaded: (session) => true),
        builder: (context, sessionState) {
          return sessionState.map(
            initial: (_) => const SizedBox(),
            loading: (_) => const Material(child: LoadingIndicator()),
            noActiveSession: (_) => const SizedBox(),
            error: (state) => Material(child: Center(child: Text(state.failure.getErrorMessage()))),
            loaded: (sessionState) => BlocProvider(
              create: (context) => PracticeCubit(commands: di.sl())..getPracticeDay(sessionState.session.dayId),
              child: Scaffold(
                appBar: AppBar(
                  backgroundColor: Theme.of(context).colorScheme.surface,
                  centerTitle: true,

                  shadowColor: Colors.black,
                  bottom: PreferredSize(
                    preferredSize: Size(screenSize.width, 30),
                    child: BlocBuilder<StopwatchCubit, StopwatchState>(
                      builder: (context, state) => Text(
                        state.time,
                        style: TextStyle(
                          fontWeight: FontWeight.w300,
                          // color: Colors.grey.shade700,
                          color: Theme.of(context).colorScheme.primary,
                          fontSize: 30,
                        ),
                      ),
                    ),
                  ),

                  title: BlocSelector<PracticeCubit, PracticeState, String>(
                    selector: (state) => (state is PracticeLoadedState) ? state.day.name : "",
                    builder: (context, dayName) => Text(dayName, style: TextStyle(color: Colors.grey.shade700)),
                  ),
                  actions: [
                    IconButton(
                      onPressed: () {
                        showDialog(context: context, builder: (context) => const RestTimerDialog());
                      },
                      icon: const Icon(Icons.timer_outlined),
                    ),
                  ],
                ),
                body: SafeArea(
                  top: false,
                  child: Stack(
                    children: [
                      const SizedBox.expand(),
                      BlocBuilder<PracticeCubit, PracticeState>(
                        buildWhen: (previous, current) => current is PracticeLoadedState,
                        builder: (context, state) {
                          if (state is PracticeLoadedState) {
                            if (state.day.exercises.isNotEmpty && totalProgress == null) {
                              totalProgress = state.day.exercises.map((e) => e.sets.length).reduce((a, b) => a + b);
                              defaultTotalSets = state.day.exercises
                                  .expand((e) => e.sets.map((s) => s.reps))
                                  .fold(0, (sum, reps) => sum + reps);
                              oldTotalWeights = state.day.exercises
                                  .expand((e) => e.sets.map((s) => s.weight ?? 0.0))
                                  .fold(0.0, (sum, weight) => sum + weight);
                            }

                            return SingleChildScrollView(
                              padding: const EdgeInsets.only(bottom: 100),
                              child: ExpansionPanelList(
                                animationDuration: const Duration(milliseconds: 500),
                                expandedHeaderPadding: EdgeInsets.zero,
                                expansionCallback: _expansionCallback,
                                children: state.day.exercises
                                    .map(
                                      (i) => ExpansionPanel(
                                        backgroundColor: const Color.fromARGB(255, 250, 250, 250),
                                        isExpanded: expandedId == i.index,
                                        canTapOnHeader: true,
                                        headerBuilder: (_, _) => PracticeHeader(item: i),
                                        body: PracticeBody(
                                          sessionId: sessionState.session.id!,
                                          exId: i.exercise.apiId,
                                          exIndex: i.index,
                                          sets: i.sets,
                                          totalProgress: totalProgress ?? 0,
                                          description: i.description,
                                          logs: sessionState.session.logs
                                              .where((log) => log.exerciseId == i.exercise.apiId)
                                              .toList(),
                                        ),
                                      ),
                                    )
                                    .toList(),
                              ),
                            );
                          } else if (state is PracticeErrorState) {
                            return Center(child: Text(state.failure.getErrorMessage()));
                          }
                          return const LoadingIndicator();
                        },
                      ),
                      Positioned(
                        bottom: 0.0,
                        width: screenSize.width,
                        child: Container(
                          height: 60,
                          padding: const EdgeInsets.only(bottom: 5.0, left: 5.0, right: 5.0),
                          color: Colors.white,
                          child: Row(
                            spacing: 5,
                            children: [
                              Expanded(
                                child: Container(
                                  height: 54,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(16),
                                    gradient: LinearGradient(
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                      colors: [
                                        Theme.of(context).colorScheme.secondary,
                                        Theme.of(context).colorScheme.primary.withValues(alpha: 0.8),
                                      ],
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.3),
                                        blurRadius: 8,
                                        offset: const Offset(0, 4),
                                      ),
                                    ],
                                  ),
                                  child: Material(
                                    color: Colors.transparent,
                                    child: InkWell(
                                      borderRadius: BorderRadius.circular(16),
                                      onTap: () {
                                        final fullSession = sessionState.session.logs.length == totalProgress;
                                        _finishSession(sessionState.session, fullSession);
                                      },
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          const Icon(Icons.bolt, size: 25, color: Colors.white),
                                          Text(
                                            locale.finish,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.normal,
                                              fontSize: 16,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              Container(
                                height: 54,
                                width: 54,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(16),
                                  color: Colors.red.withValues(alpha: .8),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Theme.of(context).colorScheme.error.withValues(alpha: 0.3),
                                      blurRadius: 8,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: Material(
                                  color: Colors.transparent,
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(16),
                                    onTap: () => _cancelSession(sessionState.session),
                                    child: const Icon(Icons.close, size: 25, color: Colors.white),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  void _finishSession(TSession session, bool fullSession) {
    final l10n = AppLocalizations.of(context)!;
    showDialog<bool>(
      context: context,
      builder: (_) {
        return MultiBlocProvider(
          providers: [
            BlocProvider.value(value: context.read<SessionBloc>()),
            BlocProvider.value(value: context.read<StopwatchCubit>()),
            BlocProvider.value(value: context.read<CurrentRoutineCubit>()),
          ],
          child: ConfirmationDialog(
            title: l10n.finish,
            content: l10n.finishAlertContent,
            color: Theme.of(context).colorScheme.secondary,
            icon: Icons.electric_bolt,
            onConfirm: () {
              context.read<SessionBloc>().add(SessionEvent.stopSession(session, fullSession));
              context.read<StopwatchCubit>().resetStopwatch();
              context.read<CurrentRoutineCubit>().getCurrentRoutine();
            },
          ),
        );
      },
    );
  }

  void _cancelSession(TSession session) {
    final l10n = AppLocalizations.of(context)!;
    showDialog<bool>(
      context: context,
      builder: (_) {
        return MultiBlocProvider(
          providers: [
            BlocProvider.value(value: context.read<SessionBloc>()),
            BlocProvider.value(value: context.read<StopwatchCubit>()),
            BlocProvider.value(value: context.read<CurrentRoutineCubit>()),
          ],
          child: ConfirmationDialog(
            title: l10n.cancel,
            content: l10n.cancelSessionAlertContent,
            color: Colors.red,
            icon: Icons.close,
            onConfirm: () {
              context.read<SessionBloc>().add(SessionEvent.cancelSession(session));
              context.read<StopwatchCubit>().resetStopwatch();
              context.read<CurrentRoutineCubit>().getCurrentRoutine();
            },
          ),
        );
      },
    );
  }

  void _expansionCallback(int panelIndex, bool isExpanded) {
    isExpanded ? expandedId = panelIndex : expandedId = null;
    setState(() {});
  }
}
