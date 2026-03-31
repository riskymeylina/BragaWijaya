import 'dart:convert';

class UserRoles {
  static const String buyer = 'buyer';
  static const String marketing = 'marketing';
  static const String admin = 'admin';

  static const List<String> all = [buyer, marketing, admin];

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
  static Map<String, dynamic>? _session;

  Future<ApiResponse> loginUser(
    String email,
    String password, {
    String? role,
  }) async {
    await Future.delayed(const Duration(milliseconds: 500));

    if (email.trim().isEmpty || password.isEmpty) {
      return ApiResponse(
        statusCode: 422,
        body: jsonEncode({'message': 'Email dan kata sandi wajib diisi'}),
      );
    }

    final userName = _extractNameFromEmail(email);
    final normalizedRole = UserRoles.normalize(role ?? _inferRoleFromEmail(email));

    return ApiResponse(
      statusCode: 200,
      body: jsonEncode({
        'message': 'Login berhasil',
        'token': 'dummy-token',
        'user': {
          'name': userName,
          'email': email.trim(),
          'role': normalizedRole,
        },
      }),
    );
  }

  Future<ApiResponse> registerUser(
    String name,
    String email,
    String password,
    String role,
  ) async {
    await Future.delayed(const Duration(milliseconds: 600));

    if (name.trim().isEmpty || email.trim().isEmpty || password.isEmpty) {
      return ApiResponse(
        statusCode: 422,
        body: jsonEncode({'message': 'Semua field wajib diisi'}),
      );
    }

    return ApiResponse(
      statusCode: 201,
      body: jsonEncode({
        'message': 'Registrasi berhasil',
        'token': 'dummy-token',
        'user': {
          'name': name.trim(),
          'email': email.trim(),
          'role': UserRoles.normalize(role),
        },
      }),
    );
  }

  Future<void> saveSession(
    Map<String, dynamic> data,
    String name,
    String email,
  ) async {
    final resolvedRole = UserRoles.normalize(
      data['user']?['role']?.toString(),
    );

    _session = {
      'token': data['token'],
      'name': name,
      'email': email,
      'role': resolvedRole,
    };
  }

  Map<String, dynamic>? getSession() => _session;

  Future<void> clearSession() async {
    _session = null;
  }

  String _extractNameFromEmail(String email) {
    final localPart = email.split('@').first.trim();
    if (localPart.isEmpty) return 'Pengguna';

    final normalized = localPart.replaceAll('.', ' ').replaceAll('_', ' ');
    return normalized
        .split(' ')
        .where((part) => part.isNotEmpty)
        .map((part) =>
            '${part[0].toUpperCase()}${part.length > 1 ? part.substring(1) : ''}')
        .join(' ');
  }

  String _inferRoleFromEmail(String email) {
    final lower = email.toLowerCase();
    if (lower.contains('admin')) {
      return UserRoles.admin;
    }
    if (lower.contains('marketing') || lower.contains('pemasaran')) {
      return UserRoles.marketing;
    }
    return UserRoles.buyer;
  }
}
