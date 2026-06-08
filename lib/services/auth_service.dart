import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_config.dart';

enum UserRole { staf, admin, pembeli }

extension UserRoleValue on UserRole {
  String get value => name;

  String get label {
    switch (this) {
      case UserRole.staf:
        return 'Staf Pemasaran';
      case UserRole.admin:
        return 'Administrasi';
      case UserRole.pembeli:
        return 'Calon Pembeli';
    }
  }
}

class UserRoles {
  static const String staf = 'staf';
  static const String admin = 'admin';
  static const String pembeli = 'pembeli';

  static UserRole parse(String? rawRole) {
    switch ((rawRole ?? '').toLowerCase().trim()) {
      case staf:
        return UserRole.staf;
      case admin:
        return UserRole.admin;
      case pembeli:
      default:
        return UserRole.pembeli;
    }
  }

  static String normalize(String? rawRole) => parse(rawRole).value;

  static String label(String role) => parse(role).label;
}

class SessionState {
  static const String verified = 'verified';
  static const String cachedUnverified = 'cached_unverified';
  static const String invalid = 'invalid';
}

class ApiResponse {
  final int statusCode;
  final String body;

  const ApiResponse({required this.statusCode, required this.body});
}

class AuthService {
  static const String _sessionStorageKey = 'auth_session';
  static const String _tokenStorageKey = 'auth_token';
  static const FlutterSecureStorage _secureStorage = FlutterSecureStorage();
  static const Duration _requestTimeout = Duration(seconds: 15);

  static String get _apiBaseUrl => AppConfig.authApiBaseUrl;
  static String get _serverBaseUrl => AppConfig.serverBaseUrl;
  static String get serverBaseUrl => _serverBaseUrl;

  static Map<String, dynamic>? _session;

  Future<ApiResponse> loginUser(String email, String password) async {
    if (email.trim().isEmpty || password.isEmpty) {
      return ApiResponse(
        statusCode: 400,
        body: jsonEncode({'message': 'Email dan kata sandi wajib diisi'}),
      );
    }

    try {
      final response = await http
          .post(
            Uri.parse('$_apiBaseUrl/login'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'email': email.trim(), 'password': password}),
          )
          .timeout(_requestTimeout);

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final data = _decodeJsonObject(response.body);
        await saveSession(data, sessionState: SessionState.verified);
      }

      return ApiResponse(statusCode: response.statusCode, body: response.body);
    } catch (_) {
      return ApiResponse(
        statusCode: 500,
        body: jsonEncode({'message': 'Tidak dapat terhubung ke backend'}),
      );
    }
  }

  Future<ApiResponse> registerUser(
    String name,
    String email,
    String phone,
    String password,
  ) async {
    if (name.trim().isEmpty ||
        email.trim().isEmpty ||
        phone.trim().isEmpty ||
        password.isEmpty) {
      return ApiResponse(
        statusCode: 400,
        body: jsonEncode({'message': 'Semua field wajib diisi'}),
      );
    }

    try {
      final response = await http
          .post(
            Uri.parse('$_apiBaseUrl/register'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'name': name.trim(),
              'email': email.trim(),
              'phone': phone.trim(),
              'password': password,
            }),
          )
          .timeout(_requestTimeout);

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final data = _decodeJsonObject(response.body);
        await saveSession(data, sessionState: SessionState.verified);
      }

      return ApiResponse(statusCode: response.statusCode, body: response.body);
    } catch (_) {
      return ApiResponse(
        statusCode: 500,
        body: jsonEncode({'message': 'Tidak dapat terhubung ke backend'}),
      );
    }
  }

  Future<ApiResponse> forgotPassword(String email) async {
    if (email.trim().isEmpty) {
      return ApiResponse(
        statusCode: 400,
        body: jsonEncode({'message': 'Email wajib diisi'}),
      );
    }

    try {
      final response = await http
          .post(
            Uri.parse('$_apiBaseUrl/forgot-password'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'email': email.trim()}),
          )
          .timeout(_requestTimeout);

      return ApiResponse(statusCode: response.statusCode, body: response.body);
    } catch (_) {
      return ApiResponse(
        statusCode: 500,
        body: jsonEncode({'message': 'Tidak dapat terhubung ke backend'}),
      );
    }
  }

  Future<ApiResponse> verifyResetCode(String email, String code) async {
    if (email.trim().isEmpty || code.trim().isEmpty) {
      return ApiResponse(
        statusCode: 400,
        body: jsonEncode({'message': 'Email dan kode verifikasi wajib diisi'}),
      );
    }

    try {
      final response = await http
          .post(
            Uri.parse('$_apiBaseUrl/verify-reset-code'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'email': email.trim(), 'code': code.trim()}),
          )
          .timeout(_requestTimeout);

      return ApiResponse(statusCode: response.statusCode, body: response.body);
    } catch (_) {
      return ApiResponse(
        statusCode: 500,
        body: jsonEncode({'message': 'Tidak dapat terhubung ke backend'}),
      );
    }
  }

  Future<ApiResponse> resetPassword(
    String email,
    String resetToken,
    String newPassword,
  ) async {
    if (email.trim().isEmpty ||
        resetToken.trim().isEmpty ||
        newPassword.isEmpty) {
      return ApiResponse(
        statusCode: 400,
        body: jsonEncode({'message': 'Data reset password belum lengkap'}),
      );
    }

    try {
      final response = await http
          .post(
            Uri.parse('$_apiBaseUrl/reset-password'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'email': email.trim(),
              'resetToken': resetToken.trim(),
              'newPassword': newPassword,
            }),
          )
          .timeout(_requestTimeout);

      return ApiResponse(statusCode: response.statusCode, body: response.body);
    } catch (_) {
      return ApiResponse(
        statusCode: 500,
        body: jsonEncode({'message': 'Tidak dapat terhubung ke backend'}),
      );
    }
  }

  Future<ApiResponse> uploadProfilePhoto(XFile photo) async {
    if (!hasVerifiedSession) {
      return _verificationRequiredResponse();
    }

    final token = await _readToken();
    if (token.isEmpty) {
      return _unauthorizedResponse();
    }

    try {
      final bytes = await photo.readAsBytes();
      final filename = _resolveUploadFilename(photo);

      final request =
          http.MultipartRequest('POST', Uri.parse('$_apiBaseUrl/profile-photo'))
            ..headers['Authorization'] = 'Bearer $token'
            ..files.add(
              http.MultipartFile.fromBytes(
                'photo',
                bytes,
                filename: filename,
                contentType: _resolveContentType(filename),
              ),
            );

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final data = _decodeJsonObject(response.body);
        await updateSessionUser(
          data['user'],
          sessionState: SessionState.verified,
        );
      }

      return ApiResponse(statusCode: response.statusCode, body: response.body);
    } catch (_) {
      return ApiResponse(
        statusCode: 500,
        body: jsonEncode({'message': 'Gagal mengunggah foto profil'}),
      );
    }
  }

  Future<Map<String, dynamic>?> restoreSession() async {
    if (_session != null) {
      return verifySession();
    }

    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_sessionStorageKey);
    final token = await _readToken();
    if ((raw == null || raw.isEmpty) && token.isEmpty) {
      return null;
    }

    try {
      final decoded = raw == null || raw.isEmpty
          ? <String, dynamic>{}
          : jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) {
        await clearSession();
        return null;
      }

      _session = {
        ...Map<String, dynamic>.from(decoded),
        'token': token,
        'sessionState': token.isEmpty
            ? SessionState.invalid
            : SessionState.cachedUnverified,
      };

      if (token.isEmpty) {
        await clearSession();
        return null;
      }

      return verifySession();
    } catch (_) {
      await clearSession();
      return null;
    }
  }

  Future<Map<String, dynamic>?> verifySession() async {
    String token = (_session?['token'] ?? '').toString();
    if (token.isEmpty) {
      token = await _readToken();
    }

    if (token.isEmpty) {
      await clearSession();
      return null;
    }

    _session = {
      ...?_session,
      'token': token,
      'sessionState':
          (_session?['sessionState'] ?? SessionState.cachedUnverified)
              .toString(),
    };

    try {
      final response = await http
          .get(
            Uri.parse('$_apiBaseUrl/me'),
            headers: {'Authorization': 'Bearer $token'},
          )
          .timeout(_requestTimeout);

      if (response.statusCode == 401 || response.statusCode == 403) {
        await clearSession();
        return null;
      }

      if (response.statusCode < 200 || response.statusCode >= 300) {
        _session = {
          ...?_session,
          'token': token,
          'sessionState': SessionState.cachedUnverified,
        };
        await _persistSession();
        return getSession();
      }

      final data = _decodeJsonObject(response.body);
      await updateSessionUser(
        data['user'],
        sessionState: SessionState.verified,
      );
      return getSession();
    } catch (_) {
      _session = {
        ...?_session,
        'token': token,
        'sessionState': SessionState.cachedUnverified,
      };
      await _persistSession();
      return getSession();
    }
  }

  Future<void> saveSession(
    Map<String, dynamic> data, {
    String? fallbackName,
    String? fallbackEmail,
    String sessionState = SessionState.verified,
  }) async {
    final user = _normalizeUser(data['user']);
    final resolvedRole = UserRoles.normalize(user['role']?.toString());
    final token = (data['token'] ?? '').toString();

    _session = {
      'token': token,
      'id': user['id'],
      'name': (user['name'] ?? fallbackName ?? 'Pengguna').toString(),
      'email': (user['email'] ?? fallbackEmail ?? '').toString(),
      'phone': (user['phone'] ?? '').toString(),
      'role': resolvedRole,
      'profilePhotoPath': _normalizeProfilePhotoPath(
        user['profilePhotoPath']?.toString(),
      ),
      'sessionState': sessionState,
    };

    await _persistSession();
  }

  Future<void> updateSessionUser(
    dynamic rawUser, {
    String? sessionState,
  }) async {
    if (_session == null) {
      return;
    }

    final user = _normalizeUser(rawUser);

    _session = {
      ...?_session,
      'id': user['id'] ?? _session?['id'],
      'name': (user['name'] ?? _session?['name'] ?? 'Pengguna').toString(),
      'email': (user['email'] ?? _session?['email'] ?? '').toString(),
      'phone': (user['phone'] ?? _session?['phone'] ?? '').toString(),
      'role': UserRoles.normalize(
        user['role']?.toString() ?? _session?['role']?.toString(),
      ),
      'profilePhotoPath': _normalizeProfilePhotoPath(
        user['profilePhotoPath']?.toString() ??
            _session?['profilePhotoPath']?.toString(),
      ),
      'sessionState':
          sessionState ??
          _session?['sessionState'] ??
          SessionState.cachedUnverified,
    };

    await _persistSession();
  }

  Map<String, dynamic>? getSession() =>
      _session == null ? null : Map<String, dynamic>.from(_session!);

  bool get hasSession {
    final token = (_session?['token'] ?? '').toString();
    return token.isNotEmpty;
  }

  bool get hasVerifiedSession =>
      (_session?['sessionState'] ?? '').toString() == SessionState.verified;

  bool get hasCachedUnverifiedSession =>
      (_session?['sessionState'] ?? '').toString() ==
      SessionState.cachedUnverified;

  ApiResponse verificationRequiredResponse([
    String message =
        'Perlu tersambung ke server untuk memverifikasi sesi Anda.',
  ]) => ApiResponse(statusCode: 403, body: jsonEncode({'message': message}));

  String? resolveProfilePhotoUrl(String? profilePhotoPath) {
    final normalized = _normalizeProfilePhotoPath(profilePhotoPath);
    if (normalized == null) {
      return null;
    }

    return '$_serverBaseUrl$normalized';
  }

  Future<void> clearSession() async {
    _session = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_sessionStorageKey);
    if (kIsWeb) {
      await prefs.remove(_tokenStorageKey);
    } else {
      await _secureStorage.delete(key: _tokenStorageKey);
    }
  }

  Future<void> _persistSession() async {
    final prefs = await SharedPreferences.getInstance();
    final token = (_session?['token'] ?? '').toString();
    final sessionForPrefs = <String, dynamic>{...?_session}..remove('token');

    if (kIsWeb) {
      if (token.isEmpty) {
        await prefs.remove(_tokenStorageKey);
      } else {
        await prefs.setString(_tokenStorageKey, token);
      }
    } else {
      if (token.isEmpty) {
        await _secureStorage.delete(key: _tokenStorageKey);
      } else {
        await _secureStorage.write(key: _tokenStorageKey, value: token);
      }
    }

    await prefs.setString(_sessionStorageKey, jsonEncode(sessionForPrefs));
  }

  Future<String> _readToken() async {
    if (kIsWeb) {
      final prefs = await SharedPreferences.getInstance();
      return (prefs.getString(_tokenStorageKey) ?? '').trim();
    }
    return (await _secureStorage.read(key: _tokenStorageKey) ?? '').trim();
  }

  Map<String, dynamic> _decodeJsonObject(String body) {
    final decoded = jsonDecode(body);
    if (decoded is Map<String, dynamic>) {
      return decoded;
    }
    return <String, dynamic>{};
  }

  Map<String, dynamic> _normalizeUser(dynamic rawUser) {
    if (rawUser is Map<String, dynamic>) {
      return rawUser;
    }
    if (rawUser is Map) {
      return Map<String, dynamic>.from(rawUser);
    }
    return <String, dynamic>{};
  }

  String _resolveUploadFilename(XFile photo) {
    final name = photo.name.trim();
    if (name.isNotEmpty) {
      return name;
    }

    final path = photo.path.trim();
    if (path.isNotEmpty) {
      final normalized = path.replaceAll('\\', '/');
      final parts = normalized.split('/');
      final last = parts.isNotEmpty ? parts.last.trim() : '';
      if (last.isNotEmpty) {
        return last;
      }
    }

    return 'profile-photo.jpg';
  }

  MediaType _resolveContentType(String filename) {
    final normalized = filename.toLowerCase();

    if (normalized.endsWith('.png')) {
      return MediaType('image', 'png');
    }
    if (normalized.endsWith('.webp')) {
      return MediaType('image', 'webp');
    }

    return MediaType('image', 'jpeg');
  }

  String? _normalizeProfilePhotoPath(String? profilePhotoPath) {
    final value = (profilePhotoPath ?? '').trim();
    return value.isEmpty ? null : value;
  }

  ApiResponse _unauthorizedResponse() => ApiResponse(
    statusCode: 401,
    body: jsonEncode({'message': 'Sesi login tidak ditemukan'}),
  );

  ApiResponse _verificationRequiredResponse() => verificationRequiredResponse();
}
