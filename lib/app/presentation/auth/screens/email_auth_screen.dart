import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:uniceps/app/presentation/auth/bloc/auth_bloc.dart';
import 'package:uniceps/app/presentation/blocs/account/account_cubit.dart';
import 'package:uniceps/app/presentation/blocs/membership/membership_bloc.dart';
import 'package:uniceps/app/presentation/blocs/profile/profile_cubit.dart';
import 'package:uniceps/injection_dependency.dart' as di;
import 'package:uniceps/l10n/app_localizations.dart';

import '../../../../core/errors/failure.dart';

class EmailAuthScreen extends StatefulWidget {
  const EmailAuthScreen({super.key});

  @override
  State<EmailAuthScreen> createState() => _EmailAuthScreenState();
}

class _EmailAuthScreenState extends State<EmailAuthScreen> {
  final emailController = TextEditingController();
  final codeController = TextEditingController();
  final double radius = 16.0;

  @override
  void dispose() {
    emailController.dispose();
    codeController.dispose();
    super.dispose();
  }

  void _unfocus(PointerDownEvent event) => FocusManager.instance.primaryFocus?.unfocus();

  @override
  Widget build(BuildContext context) {
    final locale = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return BlocProvider(
      create: (context) => AuthBloc(di.sl()),
      child: Scaffold(
        appBar: AppBar(
          centerTitle: true,
          title: Text(locale.signin),
          elevation: 0.0,
          backgroundColor: theme.colorScheme.surface,
        ),
        body: BlocConsumer<AuthBloc, AuthState>(
          listener: (context, state) => state.whenOrNull(
            authenticated: () {
              context.read<AccountCubit>().getUserAccount();
              context.read<MembershipBloc>().add(const MembershipEvent.getCurrentPlan());
              context.read<ProfileCubit>().syncProfile();
              Navigator.pop(context);
              return null;
            },
          ),
          builder: (context, state) {
            final isCodeSent = state.maybeWhen(
              codeSent: () => true,
              error: (f) => f.maybeWhen(invalidCodeFailure: () => true, orElse: () => false),
              orElse: () => false,
            );

            final isLoading = state.maybeWhen(loading: () => true, orElse: () => false);

            final isEmailEditable = state.maybeWhen(
              initial: () => true,
              error: (f) => f.maybeWhen(aOffline: () => true, invalidEmailFailure: () => true, orElse: () => false),
              orElse: () => false,
            );

            return Directionality(
              textDirection: TextDirection.ltr,
              child: SafeArea(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: 12),

                      // Header Hero Icon
                      Center(
                        child: Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: theme.primaryColor.withValues(alpha: 0.1),
                          ),
                          child: Icon(
                            isCodeSent ? Icons.mark_email_read_rounded : Icons.lock_person_rounded,
                            size: 40,
                            color: theme.primaryColor,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      Text(
                        isCodeSent ? locale.checkYourEmail : locale.welcomeBack,
                        style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        isCodeSent ? locale.codeSentSubtitle : locale.signinSubtitle,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.textTheme.bodyMedium?.color?.withValues(alpha: 0.7),
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 28),

                      // Code-Sent Info Notice Box
                      if (isCodeSent)
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          margin: const EdgeInsets.only(bottom: 20),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: Colors.teal.shade50,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.teal.shade200),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.info_outline_rounded, color: Colors.teal.shade800, size: 22),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text.rich(
                                  TextSpan(
                                    children: [
                                      TextSpan(text: locale.codeSentNoticePrefix),
                                      TextSpan(
                                        text: emailController.text.trim(),
                                        style: const TextStyle(fontWeight: FontWeight.bold),
                                      ),
                                      TextSpan(text: locale.codeSentNoticeSuffix),
                                    ],
                                  ),
                                  style: TextStyle(fontSize: 13, color: Colors.teal.shade900, height: 1.35),
                                ),
                              ),
                            ],
                          ),
                        ),

                      // Email Field
                      TextFormField(
                        controller: emailController,
                        textDirection: TextDirection.ltr,
                        enabled: isEmailEditable,
                        keyboardType: TextInputType.emailAddress,
                        autofillHints: const [AutofillHints.email],
                        decoration: InputDecoration(
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(radius)),
                          hintText: 'john.doe@gmail.com',
                          labelText: locale.email,
                          prefixIcon: const Icon(Icons.email_outlined),
                          suffixIcon: isCodeSent
                              ? TextButton(
                                  onPressed: () {
                                    codeController.clear();
                                    context.read<AuthBloc>().add(const AuthEvent.requestEmailAuth(''));
                                  },
                                  child: Text(locale.change),
                                )
                              : null,
                        ),
                        onTapOutside: _unfocus,
                      ),
                      const SizedBox(height: 16),

                      // Verification Code Field (Shown or Enabled when code is sent)
                      TextField(
                        controller: codeController,
                        textDirection: TextDirection.ltr,
                        enabled: isCodeSent,
                        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                        autofillHints: const [AutofillHints.oneTimeCode],
                        keyboardType: TextInputType.number,
                        maxLength: 6,
                        decoration: InputDecoration(
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(radius)),
                          labelText: locale.code,
                          hintText: '123456',
                          prefixIcon: const Icon(Icons.pin_outlined),
                          counterText: '',
                        ),
                        onTapOutside: _unfocus,
                      ),
                      const SizedBox(height: 24),

                      // Primary Auth Button
                      SizedBox(
                        height: 52,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.teal.shade700,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(radius)),
                            elevation: 1,
                          ),
                          onPressed: isLoading
                              ? null
                              : () {
                                  final email = emailController.text.trim().toLowerCase();
                                  final code = codeController.text.trim();

                                  if (!isCodeSent) {
                                    if (email.isNotEmpty) {
                                      context.read<AuthBloc>().add(AuthEvent.requestEmailAuth(email));
                                    }
                                  } else {
                                    if (code.isNotEmpty) {
                                      context.read<AuthBloc>().add(AuthEvent.verifyCode(email, code));
                                    }
                                  }
                                },
                          child: isLoading
                              ? const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white),
                                )
                              : Text(
                                  isCodeSent ? locale.verifyCode : locale.signin,
                                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                                ),
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Divider Or
                      Row(
                        children: [
                          const Expanded(child: Divider()),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            child: Text(
                              locale.or,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.textTheme.bodySmall?.color?.withValues(alpha: 0.6),
                              ),
                            ),
                          ),
                          const Expanded(child: Divider()),
                        ],
                      ),
                      const SizedBox(height: 20),

                      // Sign in with Google Button
                      SizedBox(
                        height: 52,
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red.shade400,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(radius)),
                            elevation: 1,
                          ),
                          onPressed: isLoading
                              ? null
                              : () {
                                  context.read<AuthBloc>().add(const AuthEvent.requestGoogleAuth());
                                },
                          icon: const FaIcon(FontAwesomeIcons.google, size: 18),
                          label: Text(
                            locale.signInWithGoogle,
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
