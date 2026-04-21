import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

class UserRoles {
  static const String buyer = 'buyer';
  static const String marketing = 'marketing';
  static const String admin = 'admin';

  static String normalize(String? rawRole) {
    switch ((rawRole ?? '').toLowerCase().trim()) {
      case marketing:
        return marketing;
      case admin:
        return admin;
      case buyer:
      default:
        return buyer;
    }
  }

  static String label(String role) {
    switch (normalize(role)) {
      case marketing:
        return 'Staf Pemasaran';
      case admin:
        return 'Administrasi';
      case buyer:
      default:
        return 'Calon Pembeli';
    }
  }
}

class ApiResponse {
  final int statusCode;
  final String body;

  const ApiResponse({required this.statusCode, required this.body});
}

class AuthService {
  static const String _sessionStorageKey = 'auth_session';
  static String get _apiBaseUrl =>
      kIsWeb ? 'http://127.0.0.1:3000/api/auth' : 'http://10.0.2.2:3000/api/auth';
  static String get _serverBaseUrl =>
      kIsWeb ? 'http://127.0.0.1:3000' : 'http://10.0.2.2:3000';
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
      final response = await http.post(
        Uri.parse('$_apiBaseUrl/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': email.trim(),
          'password': password,
        }),
      );

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final data = _decodeJsonObject(response.body);
        await saveSession(data);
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
    if (name.trim().isEmpty || email.trim().isEmpty || phone.trim().isEmpty || password.isEmpty) {
      return ApiResponse(
        statusCode: 400,
        body: jsonEncode({'message': 'Semua field wajib diisi'}),
      );
    }

    try {
      final response = await http.post(
        Uri.parse('$_apiBaseUrl/register'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'name': name.trim(),
          'email': email.trim(),
          'phone': phone.trim(),
          'password': password,
        }),
      );

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final data = _decodeJsonObject(response.body);
        await saveSession(data);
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
      final response = await http.post(
        Uri.parse('$_apiBaseUrl/forgot-password'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email.trim()}),
      );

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
      final response = await http.post(
        Uri.parse('$_apiBaseUrl/verify-reset-code'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': email.trim(),
          'code': code.trim(),
        }),
      );

      return ApiResponse(statusCode: response.statusCode, body: response.body);
    } catch (_) {
      return ApiResponse(
        statusCode: 500,
        body: jsonEncode({'message': 'Tidak dapat terhubung ke backend'}),
      );
    }
  }

  Future<ApiResponse> resetPassword(String email, String resetToken, String newPassword) async {
    if (email.trim().isEmpty || resetToken.trim().isEmpty || newPassword.isEmpty) {
      return ApiResponse(
        statusCode: 400,
        body: jsonEncode({'message': 'Data reset password belum lengkap'}),
      );
    }

    try {
      final response = await http.post(
        Uri.parse('$_apiBaseUrl/reset-password'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': email.trim(),
          'resetToken': resetToken.trim(),
          'newPassword': newPassword,
        }),
      );

      return ApiResponse(statusCode: response.statusCode, body: response.body);
    } catch (_) {
      return ApiResponse(
        statusCode: 500,
        body: jsonEncode({'message': 'Tidak dapat terhubung ke backend'}),
      );
    }
  }

  Future<ApiResponse> uploadProfilePhoto(XFile photo) async {
    final session = _session;
    final token = (session?['token'] ?? '').toString();

    if (token.isEmpty) {
      return ApiResponse(
        statusCode: 401,
        body: jsonEncode({'message': 'Sesi login tidak ditemukan'}),
      );
    }

    try {
      final bytes = await photo.readAsBytes();
      final filename = _resolveUploadFilename(photo);

      final request = http.MultipartRequest('POST', Uri.parse('$_apiBaseUrl/profile-photo'))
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
        await updateSessionUser(data['user']);
      }

      return ApiResponse(statusCode: response.statusCode, body: response.body);
    } catch (error) {
      return ApiResponse(
        statusCode: 500,
        body: jsonEncode({
          'message': 'Gagal mengunggah foto profil',
          'detail': error.toString(),
        }),
      );
    }
  }

  Future<Map<String, dynamic>?> restoreSession() async {
    if (_session != null) {
      return verifySession();
    }

    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_sessionStorageKey);
    if (raw == null || raw.isEmpty) {
      return null;
    }

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) {
        await clearSession();
        return null;
      }

      _session = Map<String, dynamic>.from(decoded);
      return verifySession();
    } catch (_) {
      await clearSession();
      return null;
    }
  }

  Future<Map<String, dynamic>?> verifySession() async {
    final token = (_session?['token'] ?? '').toString();
    if (token.isEmpty) {
      await clearSession();
      return null;
    }

    try {
      final response = await http.get(
        Uri.parse('$_apiBaseUrl/me'),
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode < 200 || response.statusCode >= 300) {
        await clearSession();
        return null;
      }

      final data = _decodeJsonObject(response.body);
      await updateSessionUser(data['user']);
      return _session;
    } catch (_) {
      return _session;
    }
  }

  Future<void> saveSession(
    Map<String, dynamic> data, [
    String? fallbackName,
    String? fallbackEmail,
  ]) async {
    final user = _normalizeUser(data['user']);
    final resolvedRole = UserRoles.normalize(user['role']?.toString());

    _session = {
      'token': (data['token'] ?? '').toString(),
      'id': user['id'],
      'name': (user['name'] ?? fallbackName ?? 'Pengguna').toString(),
      'email': (user['email'] ?? fallbackEmail ?? '').toString(),
      'phone': (user['phone'] ?? '').toString(),
      'role': resolvedRole,
      'profilePhotoPath': _normalizeProfilePhotoPath(user['profilePhotoPath']?.toString()),
    };

    await _persistSession();
  }

  Future<void> updateSessionUser(dynamic rawUser) async {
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
      'role': UserRoles.normalize(user['role']?.toString() ?? _session?['role']?.toString()),
      'profilePhotoPath': _normalizeProfilePhotoPath(
        user['profilePhotoPath']?.toString() ?? _session?['profilePhotoPath']?.toString(),
      ),
    };

    await _persistSession();
  }

  Map<String, dynamic>? getSession() => _session == null ? null : Map<String, dynamic>.from(_session!);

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
  }

  Future<void> _persistSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_sessionStorageKey, jsonEncode(_session));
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
}

