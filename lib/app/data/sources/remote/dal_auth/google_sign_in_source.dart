import 'dart:convert';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:http/http.dart' as http;
import 'package:uniceps/app/data/sources/remote/dal_auth/auth_contracts.dart';
import 'package:uniceps/core/constants/api_routes.dart';
import 'package:uniceps/core/constants/constants.dart';
import 'package:uniceps/core/errors/exceptions.dart';
import 'package:uniceps/core/logging/app_logger.dart';

class GoogleSignInSource implements IOAuthSource {
  const GoogleSignInSource({required this.client});
  final http.Client client;

  @override
  Future<T> signIn<T>({required String idToken, required T Function(Map<String, dynamic> json) parser}) async {
    logger.d("START FUNC: googleSignIn()");
    const platform = 'Android';
    final androidInfo = await DeviceInfoPlugin().androidInfo;
    final notifyToken = await FirebaseMessaging.instance.getToken();
    final res = await client.post(
      Uri.https(ApiRoutes.domain, ApiRoutes.googleSignIn),
      headers: {'Content-Type': 'application/json; charset=UTF-8'},
      body: jsonEncode({
        "idToken": idToken,
        "notifyToken": notifyToken,
        "deviceToken": androidInfo.device,
        "deviceId": androidInfo.id,
        "platform": platform,
        "appVersion": APP_VERSION,
        "deviceModel": androidInfo.model,
        "osVersion": "${androidInfo.version.sdkInt}",
      }),
    );
    logger.d("VerifyCode --> res.statusCode : ${res.statusCode}");

    if (res.statusCode == 200 || res.statusCode == 201) {
      logger.d("VerifyOtp -> jsonDecode(res.body): ${jsonDecode(res.body)}");
      return parser(jsonDecode(res.body) as Map<String, dynamic>);
    }

    logger.d("END FUNC: googleSignIn(): RES: ${res.statusCode}");
    throw ServerException();
  }
}
