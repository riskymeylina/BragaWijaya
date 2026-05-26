import 'package:flutter/foundation.dart';

class AppConfig {
  static const String _webBaseUrl = 'http://127.0.0.1:3000';
  static const String _mobileBaseUrl = 'http://192.168.100.205:3000';

  static String get serverBaseUrl => kIsWeb ? _webBaseUrl : _mobileBaseUrl;

  static String get authApiBaseUrl => '$serverBaseUrl/api/auth';
}
