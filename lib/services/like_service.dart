import 'dart:convert';
import 'package:http/http.dart' as http;

import 'auth_service.dart';

class LikeService {
  static String get _apiBaseUrl => '${AuthService.serverBaseUrl}/api/likes';

  /// Get all liked properties for current user
  Future<ApiResponse> getLikedProperties() async {
    final token = _getToken();
    if (token == null) return _unauthorizedResponse();

    try {
      final response = await http.get(
        Uri.parse(_apiBaseUrl),
        headers: _headers(token),
      );
      return ApiResponse(statusCode: response.statusCode, body: response.body);
    } catch (_) {
      return _networkErrorResponse();
    }
  }

  /// Check if property is liked
  Future<ApiResponse> isPropertyLiked(int propertyId) async {
    final token = _getToken();
    if (token == null) return _unauthorizedResponse();

    try {
      final response = await http.get(
        Uri.parse('$_apiBaseUrl/$propertyId'),
        headers: _headers(token),
      );
      return ApiResponse(statusCode: response.statusCode, body: response.body);
    } catch (_) {
      return _networkErrorResponse();
    }
  }

  /// Like a property
  Future<ApiResponse> likeProperty(int propertyId) async {
    final token = _getToken();
    if (token == null) return _unauthorizedResponse();

    try {
      final response = await http.post(
        Uri.parse('$_apiBaseUrl/$propertyId'),
        headers: _headers(token),
      );
      return ApiResponse(statusCode: response.statusCode, body: response.body);
    } catch (_) {
      return _networkErrorResponse();
    }
  }

  /// Unlike a property
  Future<ApiResponse> unlikeProperty(int propertyId) async {
    final token = _getToken();
    if (token == null) return _unauthorizedResponse();

    try {
      final response = await http.delete(
        Uri.parse('$_apiBaseUrl/$propertyId'),
        headers: _headers(token),
      );
      return ApiResponse(statusCode: response.statusCode, body: response.body);
    } catch (_) {
      return _networkErrorResponse();
    }
  }

  String? _getToken() {
    final session = AuthService().getSession();
    final token = (session?['token'] ?? '').toString();
    return token.isEmpty ? null : token;
  }

  Map<String, String> _headers(String token) => {
    'Content-Type': 'application/json',
    'Authorization': 'Bearer $token',
  };

  ApiResponse _networkErrorResponse() => ApiResponse(
    statusCode: 500,
    body: jsonEncode({'message': 'Tidak dapat terhubung ke backend'}),
  );

  ApiResponse _unauthorizedResponse() => ApiResponse(
    statusCode: 401,
    body: jsonEncode({'message': 'Sesi login tidak ditemukan'}),
  );
}
