import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uniceps/app/presentation/blocs/app_config/app_config_cubit.dart';
import 'package:uniceps/core/helpers/version.dart';
import 'package:uniceps/l10n/app_localizations.dart';
import 'package:url_launcher/url_launcher.dart';

const lightBg = Color(0xFFF6F8FA);
const cardSurface = Colors.white;
const primaryDark = Color(0xFF1E293B);
const primaryTeal = Color(0xFF0EA5E9);
const accentMint = Color(0xFF10B981);
const textSubtle = Color(0xFF64748B);
const borderLight = Color(0xFFE2E8F0);

class UpdateAppDialog extends StatelessWidget {
  const UpdateAppDialog({super.key, required this.version});
  final Version version;

  @override
  Widget build(BuildContext context) {
    final locale = AppLocalizations.of(context)!;
    final lang = context.read<AppConfigCubit>().state.config.appLanguage.languageCode;
    return AlertDialog(
      scrollable: true,
      icon: Icon(
        version.isUpdateUrgent ? Icons.nearby_error : Icons.verified,
        color: version.isUpdateUrgent ? Colors.red : primaryTeal,
        size: 50,
      ),
      title: Text('${locale.newVersion}\n${version.toString()}'),
      content: Text(lang == 'ar' ? version.changeLogAr : version.changeLogEn),
      actions: [
        if (!version.isUpdateUrgent) TextButton(onPressed: () => Navigator.pop(context), child: Text(locale.cancel)),
        ElevatedButton(
          style: version.isUpdateUrgent
              ? ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white)
              : ElevatedButton.styleFrom(backgroundColor: primaryTeal, foregroundColor: Colors.white),
          onPressed: () {
            launchUrl(
              Uri.parse("https://play.google.com/store/apps/details?id=com.trioverse.uniceps"),
              mode: LaunchMode.externalApplication,
            );
            if (!version.isUpdateUrgent) {
              Navigator.pop(context);
            }
          },
          child: Text(locale.update),
        ),
      ],
    );
  }
}
