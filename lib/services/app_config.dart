import 'package:flutter/foundation.dart';
import 'package:device_info_plus/device_info_plus.dart';

class AppConfig {
  static const String _webBaseUrl = 'http://127.0.0.1:3000';
  static const String _physicalMobileBaseUrl = 'http://192.168.100.205:3000';
  static const String _emulatorMobileBaseUrl = 'http://10.0.2.2:3000';

  static String _mobileBaseUrl = _emulatorMobileBaseUrl;

  static Future<void> initialize() async {
    if (kIsWeb) {
      return;
    }

    final deviceInfo = DeviceInfoPlugin();
    final androidInfo = await deviceInfo.androidInfo;
    _mobileBaseUrl = androidInfo.isPhysicalDevice
        ? _physicalMobileBaseUrl
        : _emulatorMobileBaseUrl;
  }

  static String get serverBaseUrl => kIsWeb ? _webBaseUrl : _mobileBaseUrl;

  static String get authApiBaseUrl => '$serverBaseUrl/api/auth';
}
