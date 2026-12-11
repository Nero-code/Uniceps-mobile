import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:intl/intl.dart';
import 'package:uniceps/app/data/services/media_helper.dart';
import 'package:uniceps/app/data/sources/remote/dal_routine/exercises_remote_source.dart';
import 'package:uniceps/app/domain/classes/account_entities/membership.dart';
import 'package:uniceps/app/presentation/home/dialogs/membership_congrats_dialog.dart';
import 'package:uniceps/app/presentation/routine/widgets/progress_widget.dart';
import 'package:uniceps/app/services/exercise_lib_sync_service.dart';
import 'package:uniceps/app/services/scheduler.dart';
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
                            (l) => ProgressWidget(percent: 0, title: Text("${l}")),
                            (r) => ProgressWidget(percent: r, title: Text('')),
                          );
                        }
                        return Container(width: 50, height: 50, child: CircularProgressIndicator());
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
              onPressed: () {
                Scheduler.scheduleOneOffTask();
              },
              child: Text('Schedule'),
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
                } catch (e) {}
              },
              child: Text('signin with google'),
            ),
            ElevatedButton(
              onPressed: () async {
                final googleSignIn = GoogleSignIn.instance;
                await googleSignIn.signOut();
              },
              child: Text('logout from google'),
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
                      startDate: DateTime.now().subtract(Duration(days: 5)),
                      endDate: DateTime.now(),
                      isNotified: false,
                      isActive: true,
                      isGift: false,
                    ),
                  ),
                );
              },
              child: Text('show congrats dialog'),
            ),
          ],
        ),
      ),
    );
  }
}
