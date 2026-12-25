import 'dart:convert';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:logger/logger.dart';
import 'package:uniceps/core/constants/api_routes.dart';
import 'package:uniceps/core/errors/exceptions.dart';

class SimpleTokenService {
  static const _accessTokenKey = 'access_token';
  static const _expirationDate = 'access_token_expiration_date';

  final FlutterSecureStorage _storage;
  final http.Client _client;
  final Logger _logger;
  const SimpleTokenService({required FlutterSecureStorage storage, required http.Client client, required Logger logger})
    : _storage = storage,
      _client = client,
      _logger = logger;

  Future<void> saveAccessToken(String accessToken, DateTime expireDate) async {
    await _storage.write(key: _accessTokenKey, value: accessToken);
    await _storage.write(key: _expirationDate, value: expireDate.toIso8601String());
  }

  Future<String?> getAccessToken() async {
    _logger.t('Getting Access Token');
    if (await isTokenValid()) {
      return await _storage.read(key: _accessTokenKey);
    }
    throw InvalidTokenException();
  }

  Future<bool> isTokenValid() async {
    final token = await _storage.read(key: _accessTokenKey);
    final expirationDateString = await _storage.read(key: _expirationDate);
    _logger.t('token: ${token?.length},\nexpirationDate: $expirationDateString)');
    if (token == null || token.isEmpty || expirationDateString == null || expirationDateString.isEmpty) {
      _logger.i('Token not found!');
      return false;
    }
    final expirationDate = DateTime.parse(expirationDateString);
    if (expirationDate.difference(DateTime.now()).inDays < 0) {
      _logger.i('Found token but it has expired');
      await deleteAccessToken();
      return false;
    }
    if (expirationDate.difference(DateTime.now()).inDays < 6) {
      refreshToken(token);
    }
    return true;
  }

  Future<void> refreshToken(String oldToken) async {
    final notify = await FirebaseMessaging.instance.getToken();
    final info = await DeviceInfoPlugin().androidInfo;
    final res = await _client.get(
      Uri.https(ApiRoutes.domain, ApiRoutes.refreshToken, {'notify': notify ?? '', 'deviceId': info.id}),
      headers: {
        'Authorization': "Bearer $oldToken",
        'content-type': 'application/json;charset=utf-8',
        'accept': 'application/json',
      },
    );
    _logger.d("Token: ${res.statusCode} : ${res.body}");
    if (res.statusCode == 200 || res.statusCode == 201) {
      final token = jsonDecode(res.body)['token'] as String;
      final expireDate = jsonDecode(res.body)['expiresAt'] as String;
      await _storage.write(key: _accessTokenKey, value: token);
      await _storage.write(key: _expirationDate, value: expireDate);
      _logger.t('Token Refreshed Successfully! : ${res.statusCode}');
    }
  }

  Future<void> validateToken() async {
    _logger.i('Validating Token...');
    final token = await _storage.read(key: _accessTokenKey);
    final expirationDateString = await _storage.read(key: _expirationDate);
    _logger.t('token: ${token?.length},\nexpirationDate: $expirationDateString)');
    if (token == null || token.isEmpty || expirationDateString == null || expirationDateString.isEmpty) {
      _logger.i('Token not found!');
      return;
    }
    final expirationDate = DateTime.parse(expirationDateString);
    if (expirationDate.difference(DateTime.now()).inDays < 0) {
      _logger.i('Token Expired!');
      return; // Expired
    }
    await _client.get(
      Uri.https(ApiRoutes.domain, ApiRoutes.validateToken),
      headers: {'Authorization': 'Bearer $token'},
    );
  }

  Future<void> deleteAccessToken() async {
    await _storage.delete(key: _accessTokenKey);
    await _storage.delete(key: _expirationDate);
  }
}
