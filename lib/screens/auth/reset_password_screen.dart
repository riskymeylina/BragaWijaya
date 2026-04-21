import 'dart:convert';

import 'package:flutter/material.dart';

import '../../services/auth_service.dart';

class ResetPasswordScreen extends StatefulWidget {
  const ResetPasswordScreen({super.key});

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final AuthService _authService = AuthService();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();

  static const Color creamColor = Color(0xFFFDD096);
  static const double primaryButtonHeight = 56;

  bool _isLoading = false;
  bool _isPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Map<String, String> _resolveArgs() {
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is Map) {
      return {
        'email': (args['email'] ?? '').toString(),
        'resetToken': (args['resetToken'] ?? '').toString(),
      };
    }

    return {
      'email': '',
      'resetToken': '',
    };
  }

  Future<void> _submitResetPassword() async {
    final args = _resolveArgs();
    final email = args['email']!.trim();
    final resetToken = args['resetToken']!.trim();
    final password = _passwordController.text;
    final confirmPassword = _confirmController.text;

    if (email.isEmpty || resetToken.isEmpty) {
      _showSnackBar('Sesi reset password tidak valid');
      return;
    }

    if (password.length < 8) {
      _showSnackBar('Kata sandi baru minimal 8 karakter');
      return;
    }

    if (password != confirmPassword) {
      _showSnackBar('Konfirmasi kata sandi tidak sama');
      return;
    }

    setState(() => _isLoading = true);

    try {
      final response = await _authService.resetPassword(email, resetToken, password);
      final data = jsonDecode(response.body);
      final message = (data['message'] ?? 'Reset password gagal').toString();

      if (!mounted) return;

      if (response.statusCode >= 200 && response.statusCode < 300) {
        _showSnackBar(message);
        Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
      } else {
        _showSnackBar(message);
      }
    } catch (_) {
      if (!mounted) return;
      _showSnackBar('Tidak dapat terhubung ke backend');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      body: Stack(
        children: [
          SizedBox(
            height: screenHeight * 0.4,
            width: double.infinity,
            child: Image.asset(
              'assets/images/2.jpg',
              fit: BoxFit.cover,
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: SafeArea(
              top: false,
              child: Container(
                height: screenHeight * 0.62,
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
                ),
                padding: const EdgeInsets.fromLTRB(24, 32, 24, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Masukkan Kata Sandi Baru',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'TomatoGrotesk',
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Kata sandi baru harus berbeda dari kata sandi yang pernah digunakan sebelumnya.',
                      style: TextStyle(
                        color: Colors.black54,
                        fontFamily: 'TomatoGrotesk',
                      ),
                    ),
                    const SizedBox(height: 24),
                    _buildLabel('Kata Sandi'),
                    _buildTextField(
                      _passwordController,
                      isPassword: true,
                      isPasswordVisible: _isPasswordVisible,
                      onTogglePasswordVisibility: () {
                        setState(() => _isPasswordVisible = !_isPasswordVisible);
                      },
                    ),
                    const SizedBox(height: 16),
                    _buildLabel('Konfirmasi Kata Sandi'),
                    _buildTextField(
                      _confirmController,
                      isPassword: true,
                      isPasswordVisible: _isConfirmPasswordVisible,
                      onTogglePasswordVisibility: () {
                        setState(
                          () => _isConfirmPasswordVisible =
                              !_isConfirmPasswordVisible,
                        );
                      },
                    ),
                    const Spacer(),
                    SizedBox(
                      width: double.infinity,
                      height: primaryButtonHeight,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _submitResetPassword,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: creamColor,
                          foregroundColor: Colors.black,
                          shape: const StadiumBorder(),
                          elevation: 0,
                        ),
                        child: _isLoading
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  color: Colors.black,
                                  strokeWidth: 2,
                                ),
                              )
                            : const Text(
                                'Lanjutkan',
                                style: TextStyle(
                                  fontFamily: 'TomatoGrotesk',
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Center(
                      child: RichText(
                        text: TextSpan(
                          style: const TextStyle(
                            fontFamily: 'TomatoGrotesk',
                            fontSize: 15,
                          ),
                          children: [
                            const TextSpan(
                              text: 'Kembali ke ',
                              style: TextStyle(color: Colors.black87),
                            ),
                            WidgetSpan(
                              alignment: PlaceholderAlignment.middle,
                              child: GestureDetector(
                                onTap: () => Navigator.popUntil(
                                  context,
                                  ModalRoute.withName('/login'),
                                ),
                                child: const Text(
                                  'Masuk',
                                  style: TextStyle(
                                    color: creamColor,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 0.3),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            top: 40,
            left: 16,
            child: IconButton(
              icon: const Icon(
                Icons.arrow_back_ios_new_rounded,
                color: Colors.white,
              ),
              onPressed: () => Navigator.pop(context),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLabel(String text) {
    return RichText(
      text: TextSpan(
        text: '$text ',
        style: const TextStyle(
          fontFamily: 'TomatoGrotesk',
          fontSize: 16,
          color: Colors.black,
          fontWeight: FontWeight.w500,
        ),
        children: const [
          TextSpan(
            text: '*',
            style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField(
    TextEditingController controller, {
    bool isPassword = false,
    bool isPasswordVisible = false,
    VoidCallback? onTogglePasswordVisibility,
  }) {
    return TextField(
      controller: controller,
      obscureText: isPassword ? !isPasswordVisible : false,
      decoration: InputDecoration(
        filled: true,
        fillColor: Colors.grey.shade100,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        suffixIcon: isPassword
            ? Padding(
                padding: const EdgeInsets.only(right: 10),
                child: IconButton(
                  onPressed: onTogglePasswordVisibility,
                  icon: Icon(
                    isPasswordVisible ? Icons.visibility_off : Icons.visibility,
                    color: Colors.grey[600],
                  ),
                ),
              )
            : null,
      ),
    );
  }
}
