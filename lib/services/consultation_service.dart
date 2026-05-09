import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/consultation_request_model.dart';
import 'auth_service.dart';

class ConsultationService {
  static String get _apiBaseUrl => '${AuthService.serverBaseUrl}/api/consultations';

  Future<ApiResponse> createConsultationRequest({
    int? propertyId,
    required String topic,
    required String preferredContactMethod,
    required String message,
  }) async {
    final token = _getToken();
    if (token == null) {
      return _unauthorizedResponse();
    }

    try {
      final response = await http.post(
        Uri.parse(_apiBaseUrl),
        headers: _headers(token),
        body: jsonEncode({
          'propertyId': propertyId,
          'topic': topic,
          'preferredContactMethod': preferredContactMethod,
          'message': message,
        }),
      );
      return ApiResponse(statusCode: response.statusCode, body: response.body);
    } catch (_) {
      return _networkErrorResponse();
    }
  }

  Future<ApiResponse> getMyConsultationRequests() async {
    final token = _getToken();
    if (token == null) {
      return _unauthorizedResponse();
    }

    try {
      final response = await http.get(
        Uri.parse('$_apiBaseUrl/my-requests'),
        headers: _headers(token),
      );
      return ApiResponse(statusCode: response.statusCode, body: response.body);
    } catch (_) {
      return _networkErrorResponse();
    }
  }

  Future<ApiResponse> getStaffConsultationRequests({String? status}) async {
    final token = _getToken(requireVerifiedSession: true);
    if (token == null) {
      return _unauthorizedResponse(requireVerifiedSession: true);
    }

    try {
      final uri = Uri.parse('$_apiBaseUrl/requests').replace(
        queryParameters: status == null || status.trim().isEmpty ? null : {'status': status.trim()},
      );
      final response = await http.get(uri, headers: _headers(token));
      return ApiResponse(statusCode: response.statusCode, body: response.body);
    } catch (_) {
      return _networkErrorResponse();
    }
  }

  Future<ApiResponse> getConsultationDetail(int consultationId) async {
    final token = _getToken();
    if (token == null) {
      return _unauthorizedResponse();
    }

    try {
      final response = await http.get(
        Uri.parse('$_apiBaseUrl/$consultationId'),
        headers: _headers(token),
      );
      return ApiResponse(statusCode: response.statusCode, body: response.body);
    } catch (_) {
      return _networkErrorResponse();
    }
  }

  Future<ApiResponse> updateConsultationStatus({
    required int consultationId,
    required String status,
    String? staffNotes,
  }) async {
    final token = _getToken(requireVerifiedSession: true);
    if (token == null) {
      return _unauthorizedResponse(requireVerifiedSession: true);
    }

    try {
      final response = await http.patch(
        Uri.parse('$_apiBaseUrl/$consultationId/status'),
        headers: _headers(token),
        body: jsonEncode({
          'status': status,
          'staffNotes': staffNotes,
        }),
      );
      return ApiResponse(statusCode: response.statusCode, body: response.body);
    } catch (_) {
      return _networkErrorResponse();
    }
  }

  List<ConsultationRequestModel> parseConsultations(String body) {
    final decoded = jsonDecode(body);
    if (decoded is! Map<String, dynamic>) {
      return const [];
    }

    final rawItems = decoded['consultations'];
    if (rawItems is! List) {
      return const [];
    }

    final consultations = <ConsultationRequestModel>[];
    for (final item in rawItems.whereType<Map>()) {
      try {
        consultations.add(ConsultationRequestModel.fromJson(Map<String, dynamic>.from(item)));
      } on FormatException {
        continue;
      }
    }
    return consultations;
  }

  ConsultationRequestModel parseConsultation(String body) {
    try {
      final decoded = jsonDecode(body);
      if (decoded is! Map<String, dynamic> || decoded['consultation'] is! Map) {
        throw const FormatException('Data konsultasi tidak valid');
      }

      return ConsultationRequestModel.fromJson(Map<String, dynamic>.from(decoded['consultation'] as Map));
    } on FormatException {
      rethrow;
    } catch (_) {
      throw const FormatException('Data konsultasi tidak valid');
    }
  }

  String parseMessage(String body) {
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map<String, dynamic> && decoded['message'] != null) {
        return decoded['message'].toString();
      }
    } catch (_) {
      return 'Terjadi kesalahan';
    }

    return 'Terjadi kesalahan';
  }

  String? _getToken({bool requireVerifiedSession = false}) {
    final session = AuthService().getSession();
    final state = (session?['sessionState'] ?? '').toString();
    if (requireVerifiedSession && state != SessionState.verified) {
      return null;
    }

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

  ApiResponse _unauthorizedResponse({bool requireVerifiedSession = false}) {
    final session = AuthService().getSession();
    final state = (session?['sessionState'] ?? '').toString();
    if (requireVerifiedSession && state == SessionState.cachedUnverified) {
      return AuthService().verificationRequiredResponse();
    }

    return ApiResponse(
      statusCode: 401,
      body: jsonEncode({'message': 'Sesi login tidak ditemukan'}),
    );
  }
}
