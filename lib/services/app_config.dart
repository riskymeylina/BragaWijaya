import 'package:flutter/foundation.dart';

class AppConfig {
  static const String _webBaseUrl = String.fromEnvironment(
    'PUIMEY_API_BASE_URL_WEB',
    defaultValue: 'http://127.0.0.1:3000',
  );
  static const String _mobileBaseUrl = String.fromEnvironment(
    'PUIMEY_API_BASE_URL_MOBILE',
    defaultValue: 'http://10.0.2.2:3000',
  );

  static String get serverBaseUrl {
    final resolved = kIsWeb ? _webBaseUrl : _mobileBaseUrl;
    if (!kDebugMode && _isLocalFallback(resolved)) {
      throw StateError('API base URL wajib dikonfigurasi untuk build non-debug.');
    }
    return resolved;
  }

  static String get authApiBaseUrl => '$serverBaseUrl/api/auth';

  static bool _isLocalFallback(String value) =>
      value == 'http://127.0.0.1:3000' || value == 'http://10.0.2.2:3000';
}
