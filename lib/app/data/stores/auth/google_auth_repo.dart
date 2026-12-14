import 'package:dartz/dartz.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:uniceps/app/data/models/account_models/account_model.dart';
import 'package:uniceps/app/data/services/token/token_service_simple.dart';
import 'package:uniceps/app/data/sources/local/dal_account/account_local_source.dart';
import 'package:uniceps/app/data/sources/remote/dal_auth/auth_contracts.dart';
import 'package:uniceps/app/domain/contracts/auth/i_auth_contracts.dart';
import 'package:uniceps/core/errors/failure.dart';

class GoogleAuthRepo implements IOAuthRepo {
  const GoogleAuthRepo({required this.googleSignIn, required this.tokenService, required this.accountLocalSource});
  final IOAuthSource googleSignIn;

  /// tokenService is typeof [SimpleTokenService] for saving new tokens
  final SimpleTokenService tokenService;

  /// accountLocalSource is typeof [IAccountLocalSource] for saving new account
  final IAccountLocalSource accountLocalSource;

  @override
  Future<Either<AuthFailure, bool>> signIn({bool isLightweight = false}) async {
    try {
      final google = GoogleSignIn.instance;

      final account = isLightweight ? await google.attemptLightweightAuthentication() : await google.authenticate();

      if (account != null) {
        final res = await googleSignIn.signIn(idToken: account.authentication.idToken!, parser: (json) => json);
        await Future.wait([
          tokenService.saveAccessToken(res['token'], DateTime.parse(res['expiresAt'] as String)),
          accountLocalSource.saveUserAccount(
            AccountModel(
              uid: res['id'],
              email: account.email,
              createdAt: DateTime.now(),
              type: .normal,
              provider: .google,
            ),
          ),
        ]);
        // return const Right(true);
      }
      return Right(account != null);
    } on GoogleSignInException {
      return const Right(false);
    } catch (e) {
      return const Left(AuthFailure.unauthorizedFailure());
    }
  }
}
