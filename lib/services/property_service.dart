import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../models/property_model.dart';
import 'auth_service.dart';

class PropertyService {
  static String get _apiBaseUrl =>
      kIsWeb ? 'http://127.0.0.1:3000/api/properties' : 'http://10.0.2.2:3000/api/properties';

  Future<ApiResponse> getProperties({bool featuredOnly = false}) async {
    try {
      final uri = Uri.parse(_apiBaseUrl).replace(
        queryParameters: featuredOnly ? {'featured': 'true'} : null,
      );
      final response = await http.get(uri);
      return ApiResponse(statusCode: response.statusCode, body: response.body);
    } catch (_) {
      return ApiResponse(
        statusCode: 500,
        body: jsonEncode({'message': 'Tidak dapat terhubung ke backend'}),
      );
    }
  }

  Future<ApiResponse> getPropertyDetail(int id) async {
    try {
      final response = await http.get(Uri.parse('$_apiBaseUrl/$id'));
      return ApiResponse(statusCode: response.statusCode, body: response.body);
    } catch (_) {
      return ApiResponse(
        statusCode: 500,
        body: jsonEncode({'message': 'Tidak dapat terhubung ke backend'}),
      );
    }
  }

  List<PropertyModel> parseProperties(String body) {
    final decoded = jsonDecode(body);
    if (decoded is! Map<String, dynamic>) {
      return const [];
    }

    final rawItems = decoded['properties'];
    if (rawItems is! List) {
      return const [];
    }

    return rawItems
        .whereType<Map>()
        .map((item) => PropertyModel.fromJson(Map<String, dynamic>.from(item)))
        .toList();
  }

  PropertyModel parsePropertyDetail(String body) {
    final decoded = jsonDecode(body);
    if (decoded is! Map<String, dynamic> || decoded['property'] is! Map) {
      throw const FormatException('Data properti tidak valid');
    }

    return PropertyModel.fromJson(Map<String, dynamic>.from(decoded['property'] as Map));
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

  String formatPrice(int price) {
    if (price >= 1000000000) {
      final value = price / 1000000000;
      return 'Rp ${value.toStringAsFixed(value.truncateToDouble() == value ? 0 : 1)} M';
    }

    if (price >= 1000000) {
      final value = price / 1000000;
      return 'Rp ${value.toStringAsFixed(value.truncateToDouble() == value ? 0 : 1)} jt';
    }

    return 'Rp $price';
  }
}
