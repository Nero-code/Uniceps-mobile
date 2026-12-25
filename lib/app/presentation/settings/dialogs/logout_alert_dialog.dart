import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uniceps/app/presentation/blocs/account/account_cubit.dart';
import 'package:uniceps/app/presentation/blocs/membership/membership_bloc.dart';
import 'package:uniceps/l10n/app_localizations.dart';

class LogoutAlertDialog extends StatefulWidget {
  const LogoutAlertDialog({super.key});

  @override
  State<LogoutAlertDialog> createState() => _LogoutAlertDialogState();
}

class _LogoutAlertDialogState extends State<LogoutAlertDialog> {
  bool loading = false;
  @override
  Widget build(BuildContext context) {
    final locale = AppLocalizations.of(context)!;
    return AlertDialog(
      title: Text(locale.logoutAlert),
      content: loading
          ? const SizedBox.square(dimension: 50, child: Center(child: CircularProgressIndicator()))
          : Text(locale.logoutAlertContents),
      actions: !loading
          ? [
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                child: Text(locale.cancel),
              ),
              TextButton(
                onPressed: () async {
                  setState(() {
                    loading = true;
                  });
                  final success = await context.read<AccountCubit>().logout();

                  if (context.mounted) {
                    if (success) {
                      context.read<MembershipBloc>().add(const MembershipEvent.getCurrentPlan());
                      Navigator.pop(context);
                    } else {
                      ScaffoldMessenger.maybeOf(
                        context,
                      )?.showSnackBar(SnackBar(content: Text(locale.errNoInternet), backgroundColor: Colors.red));
                    }
                    Navigator.pop(context);
                  }
                },
                child: Text(locale.ok, style: const TextStyle(color: Colors.red)),
              ),
            ]
          : null,
    ).build(context);
  }
}
