import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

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
  static String get _baseUrl =>
      kIsWeb ? 'http://127.0.0.1:3000/api/auth' : 'http://10.0.2.2:3000/api/auth';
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
        Uri.parse('$_baseUrl/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': email.trim(),
          'password': password,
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
        Uri.parse('$_baseUrl/register'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'name': name.trim(),
          'email': email.trim(),
          'phone': phone.trim(),
          'password': password,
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

  Future<void> saveSession(
    Map<String, dynamic> data,
    String name,
    String email,
  ) async {
    final user = (data['user'] is Map<String, dynamic>)
        ? data['user'] as Map<String, dynamic>
        : <String, dynamic>{};
    final resolvedRole = UserRoles.normalize(user['role']?.toString());

    _session = {
      'token': data['token'],
      'name': (user['name'] ?? name).toString(),
      'email': (user['email'] ?? email).toString(),
      'phone': (user['phone'] ?? '').toString(),
      'role': resolvedRole,
    };
  }

  Map<String, dynamic>? getSession() => _session;

  Future<void> clearSession() async {
    _session = null;
  }
}
