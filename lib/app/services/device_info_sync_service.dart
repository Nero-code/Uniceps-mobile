import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uniceps/app/data/services/internet_client/client_helper.dart';
import 'package:uniceps/app/services/network_info.dart';
import 'package:uniceps/core/constants/api_routes.dart';
import 'package:uniceps/core/constants/constants.dart';
import 'package:uniceps/core/logging/app_logger.dart';

class DeviceInfoSyncService {
  static const syncFlag = '_syncFlag';
  static const syncFlagAnonymous = '_syncFlagAnonymous';
  final SharedPreferences _preferences;
  final NetworkInfo _checker;
  final ClientHelper _client;

  const DeviceInfoSyncService({
    required SharedPreferences preferences,
    required NetworkInfo checker,
    required ClientHelper client,
  }) : _preferences = preferences,
       _checker = checker,
       _client = client;

  Future<void> checkStatusThenSync() async {
    final lastSync = _preferences.getString(syncFlag);
    if (lastSync == APP_VERSION) {
      return;
    }

    const platform = 'Android';
    final androidInfo = await DeviceInfoPlugin().androidInfo;

    // ----------------
    // Retry Mechanism
    int maxAttempts = 5;
    int attempt = 1;
    int delay = 0;
    while (!await _checker.hasConnection) {
      if (attempt >= maxAttempts) return;
      logger.t('no internet retrying attempt: $attempt');
      delay += attempt * 2;
      await Future.delayed(Duration(seconds: delay));
      attempt++;
    }
    // ----------------

    try {
      logger.i('Syncing device info');
      await _client.postHandler(ApiRoutes.domain, ApiRoutes.deviceInfo, {
        "deviceToken": androidInfo.device,
        "deviceId": androidInfo.id,
        "platform": platform,
        "appVersion": APP_VERSION,
        "deviceModel": androidInfo.model,
        "osVersion": "${androidInfo.version.sdkInt}",
      });
      await _preferences.setString(syncFlag, APP_VERSION);
      logger.t('Sync device Done!');
    } catch (e) {
      logger.e('Error while syncing device info!', error: e);
      return;
    }
  }

  Future<void> tryAnonymouseDeviceSync() async {
    final lastSync = _preferences.getString(syncFlagAnonymous);
    if (lastSync == APP_VERSION) return;
    try {
      final androidInfo = await DeviceInfoPlugin().androidInfo;
      // final iosInfo = await DeviceInfoPlugin().iosInfo;
      final notifyToken = await FirebaseMessaging.instance.getToken();
      final Map<String, String> deviceData;
      if (Platform.isAndroid) {
        deviceData = {
          "deviceToken": androidInfo.device,
          "deviceId": androidInfo.id,
          "platform": 'Android',
          "appVersion": APP_VERSION,
          "deviceModel": androidInfo.model,
          "osVersion": "${androidInfo.version.sdkInt}",
        };
      } else {
        deviceData = {};
      }
      logger.i('Syncing device info');
      await _client.postHandler(ApiRoutes.domain, ApiRoutes.deviceInfo, {
        ...deviceData,
        'notifyToken': notifyToken,
      }, needsHeader: false);
      await _preferences.setString(syncFlagAnonymous, APP_VERSION);
      logger.t('Sync device Done!');
    } catch (e) {
      logger.e('Error while syncing device info!', error: e);
      return;
    }
  }
}
