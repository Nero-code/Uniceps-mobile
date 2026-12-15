import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:uniceps/app/domain/commands/diet/diet_commands.dart';
import 'package:uniceps/app/presentation/blocs/account/account_cubit.dart';
import 'package:uniceps/app/presentation/blocs/app_config/app_config_cubit.dart';
import 'package:uniceps/app/presentation/blocs/exercise_lib/exercise_lib_cubit.dart';
import 'package:uniceps/app/presentation/blocs/membership/membership_bloc.dart';
import 'package:uniceps/app/presentation/blocs/profile/profile_cubit.dart';
import 'package:uniceps/app/presentation/home/widgets/alert_bar.dart';
import 'package:uniceps/app/presentation/settings/dialogs/content_lang_dialog.dart';
import 'package:uniceps/app/presentation/settings/dialogs/lang_alert_dialog.dart';
import 'package:uniceps/app/presentation/settings/dialogs/logout_alert_dialog.dart';
import 'package:uniceps/app/presentation/settings/widgets/premium_banner.dart';
import 'package:uniceps/app/presentation/settings/widgets/settings_tile.dart';
import 'package:uniceps/app/presentation/settings/widgets/uniceps_premium.dart';
import 'package:uniceps/core/constants/app_routes.dart';
import 'package:uniceps/core/constants/constants.dart';
import 'package:uniceps/core/widgets/account_limit_alert.dart';
import 'package:uniceps/core/widgets/loading_page.dart';
import 'package:uniceps/injection_dependency.dart';
import 'package:uniceps/l10n/app_localizations.dart';
import 'package:url_launcher/url_launcher.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});
  final double shift = 0.25;
  @override
  Widget build(BuildContext context) {
    final locale = AppLocalizations.of(context)!;
    // final screenSize = MediaQuery.sizeOf(context);
    final appLanguage = context.watch<AppConfigCubit>().state.config.appLanguage.languageCode;
    final exerciseLibLang = context.watch<AppConfigCubit>().state.config.exerciseLibLanguage.languageCode;
    final dietLibLanguage = context.watch<AppConfigCubit>().state.config.dietLibLanguage.languageCode;
    return Scaffold(
      appBar: AppBar(
        title: Text(locale.scrTitleSettings),
        actions: [
          BlocBuilder<AccountCubit, AccountState>(
            builder: (context, state) {
              return IconButton(
                color: Colors.red,
                onPressed: state.whenOrNull(
                  hasAccount: (_) =>
                      () => showDialog(context: context, builder: (context) => const LogoutAlertDialog()),
                ),
                icon: const Icon(Icons.logout),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom),
        child: Column(
          children: [
            Builder(
              builder: (context) {
                final accountCubit = context.watch<AccountCubit>();
                final membershipBloc = context.watch<MembershipBloc>();

                return accountCubit.state.map(
                  initial: (_) => const SizedBox(),
                  unauthenticated: (_) => SizedBox(
                    height: 35,
                    child: AlertBar(
                      content: Text(locale.signInAlert, style: const TextStyle(fontSize: 12)),
                      actionText: locale.signin,
                      action: () => Navigator.pushNamed(context, AppRoutes.auth),
                    ),
                  ),
                  hasAccount: (acc) => membershipBloc.state.map(
                    initial: (_) => const SizedBox(),
                    loading: (_) => const SizedBox(),
                    error: (value) => const PremiumBanner(),
                    loaded: (m) => UnicepsPremium(membership: m.m),
                  ),
                );
              },
            ),

            //
            //  S E T T I N G S   T A B L E
            //
            const SizedBox(height: 10),
            SettingsTile(
              icon: Icons.account_circle,
              iconsColor: Colors.deepOrange,
              title: locale.profile,
              onPressed: () {
                final hasAcc = context.read<AccountCubit>().state.maybeWhen(
                  orElse: () => false,
                  hasAccount: (_) => true,
                );
                if (hasAcc) {
                  context.read<ProfileCubit>().getProfile();
                  Navigator.pushNamed(context, AppRoutes.profile);
                  return;
                }
                showDialog(
                  context: context,
                  builder: (context) => AccountLimitAlert(content: locale.signInAlert),
                );
              },
            ),
            SettingsTile(
              icon: Icons.language,
              iconsColor: Colors.blue,
              title: locale.language,
              subtitle: appLanguage,
              onPressed: () => showDialog(context: context, builder: (_) => const LangAlertDialog()),
            ),
            SettingsTile(
              icon: Icons.language,
              iconsColor: Colors.red,
              title: locale.changeExercisesLang,
              subtitle: exerciseLibLang,
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (_) => ContentLangDialog(
                    title: locale.changeExercisesLang,
                    langCode: context.read<AppConfigCubit>().state.config.exerciseLibLanguage.languageCode,
                    onLangChanged: (code) => showDialog(
                      context: context,
                      builder: (context) => BlocProvider(
                        create: (context) => ExerciseLibCubit(sl()),
                        child: Builder(
                          builder: (context) {
                            return AlertDialog(
                              content: FutureBuilder(
                                future: () async {
                                  final res = await context.read<ExerciseLibCubit>().changeLibLanguage(code);
                                  if (res && context.mounted) {
                                    await context.read<AppConfigCubit>().changeExercisesLanguageTo(code);
                                  }
                                  return res;
                                }(),
                                builder: (context, asyncSnapshot) {
                                  if (asyncSnapshot.connectionState == ConnectionState.done) {
                                    if (!asyncSnapshot.data!) return Text(locale.errNoInternet);
                                    Navigator.pop(context);
                                  }
                                  return const SizedBox.square(
                                    dimension: 50,
                                    child: Center(
                                      child: LoadingIndicator(
                                        backgroundColor: Colors.transparent,
                                        elevated: false,
                                        size: Size.square(50),
                                      ),
                                    ),
                                  );
                                },
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
            SettingsTile(
              icon: Icons.language,
              iconsColor: Colors.red,
              title: locale.changeIngredientsLanguage,
              subtitle: dietLibLanguage,
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (_) => ContentLangDialog(
                    title: locale.changeIngredientsLanguage,
                    langCode: dietLibLanguage,
                    onLangChanged: (code) => showDialog(
                      context: context,
                      builder: (context) {
                        return AlertDialog(
                          content: FutureBuilder(
                            future: () async {
                              final either = await sl<DietCommands>().changeIngredientsLanguage(language: code);
                              final res = await either.fold(
                                (l) async {
                                  return false;
                                },
                                (r) async {
                                  await context.read<AppConfigCubit>().changeDietLibLanguageTo(code);
                                  return true;
                                },
                              );

                              if (context.mounted) {
                                ScaffoldMessenger.maybeOf(context)?.showSnackBar(
                                  SnackBar(
                                    content: Text(res ? locale.done : locale.error),
                                    backgroundColor: res ? Colors.green : Colors.red,
                                  ),
                                );
                              }
                              return res;
                            }(),
                            builder: (context, asyncSnapshot) {
                              if (asyncSnapshot.connectionState == ConnectionState.done) {
                                if (!asyncSnapshot.data!) return Text(locale.errNoInternet);
                                Navigator.pop(context);
                              }
                              return const SizedBox.square(
                                dimension: 50,
                                child: Center(
                                  child: LoadingIndicator(
                                    backgroundColor: Colors.transparent,
                                    elevated: false,
                                    size: Size.square(50),
                                  ),
                                ),
                              );
                            },
                          ),
                        );
                      },
                    ),
                  ),
                );
              },
            ),

            SettingsTile(
              icon: Icons.notifications,
              iconsColor: Colors.amber,
              title: locale.notificationSettings,
              onPressed: () => showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  icon: const Icon(Icons.notifications, size: 50),
                  title: Text(locale.notifications),
                  content: Column(
                    mainAxisSize: .min,
                    children: [
                      Row(
                        spacing: 5,
                        children: [
                          Switch(
                            value: context.read<AppConfigCubit>().state.config.workoutReminderEnabled,
                            onChanged: (value) {
                              context.read<AppConfigCubit>().changeWorkoutNotificationState(value);
                            },
                          ),
                          Text(locale.workoutNotifications),
                        ],
                      ),
                      Row(
                        spacing: 5,
                        children: [
                          Switch(
                            value: context.read<AppConfigCubit>().state.config.measurementReminderEnabled,
                            onChanged: (value) {
                              context.read<AppConfigCubit>().changeMeasurementNotificationState(value);
                            },
                          ),
                          Text(locale.measurementNotifications),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 32),

            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                mainAxisAlignment: .spaceEvenly,
                children: [
                  InkWell(
                    borderRadius: .circular(15),
                    onTap: () => launchUrl(Uri.parse('https://t.me/uniceps_bot')),
                    child: const SizedBox.square(
                      dimension: 40,
                      child: Center(child: FaIcon(FontAwesomeIcons.telegram, color: Colors.cyan)),
                    ),
                  ),
                  InkWell(
                    borderRadius: .circular(15),
                    onTap: () => launchUrl(Uri.parse('https://www.facebook.com/share/1CURTHmiHq/')),
                    child: const SizedBox.square(
                      dimension: 40,
                      child: Center(child: FaIcon(FontAwesomeIcons.facebookF, color: Colors.blue)),
                    ),
                  ),
                  InkWell(
                    borderRadius: .circular(15),
                    onTap: () => launchUrl(Uri.parse('https://whatsapp.com/channel/0029VbBysZDEFeXt1sVdKN3y')),
                    child: const SizedBox.square(
                      dimension: 40,
                      child: Center(child: FaIcon(FontAwesomeIcons.whatsapp, color: Colors.green)),
                    ),
                  ),
                  InkWell(
                    borderRadius: .circular(15),
                    onTap: () => launchUrl(Uri.parse('https://www.instagram.com/uniceps.app')),
                    child: const SizedBox.square(
                      dimension: 40,
                      child: Center(child: FaIcon(FontAwesomeIcons.instagram, color: Colors.pink)),
                    ),
                  ),
                  InkWell(
                    borderRadius: .circular(15),
                    onTap: () => launchUrl(Uri.parse('https://uniceps.trio-verse.com')),
                    child: const SizedBox.square(
                      dimension: 40,
                      child: Center(child: FaIcon(FontAwesomeIcons.earthEurope, color: Colors.blueGrey)),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            Text(
              APP_VERSION,
              style: TextStyle(fontSize: 12, fontWeight: .bold, color: Colors.grey.shade700),
            ),
          ],
        ),
      ),
    );
  }
}
