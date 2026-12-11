import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:uniceps/app/domain/commands/auth_usecases/auth_usecases.dart';
import 'package:uniceps/core/errors/failure.dart';

part 'auth_bloc.freezed.dart';
part 'auth_event.dart';
part 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthUsecases _usecases;

  AuthBloc(this._usecases) : super(const _Initial()) {
    on<_RequestEmailAuth>((event, emit) async {
      emit(const .loading());

      final res = await _usecases.verifyCredential(credential: event.email);

      res.fold((l) => emit(.error(l)), (r) => emit(const .codeSent()));
    });
    on<_VerifyCode>((event, emit) async {
      emit(const .loading());

      final res = await _usecases.validateOTP(credential: event.email, otp: event.code);

      res.fold((l) => emit(.error(l)), (r) => emit(const .authenticated()));
    });
    on<_RequestGoogleAuth>((event, emit) async {
      emit(const .loading());

      final either = await _usecases.signInWithGoogle();

      either.fold((l) => emit(.error(l)), (r) => emit(r ? const .authenticated() : const .initial()));
    });
  }
}
