import 'dart:convert';

import 'package:flutter/material.dart';

import '../../services/auth_service.dart';

class VerifyCodeScreen extends StatefulWidget {
  const VerifyCodeScreen({super.key});

  @override
  State<VerifyCodeScreen> createState() => _VerifyCodeScreenState();
}

class _VerifyCodeScreenState extends State<VerifyCodeScreen> {
  final AuthService _authService = AuthService();
  final List<TextEditingController> _digitControllers = List.generate(
    6,
    (_) => TextEditingController(),
  );
  final List<FocusNode> _digitFocusNodes = List.generate(
    6,
    (_) => FocusNode(),
  );

  static const Color creamColor = Color(0xFFFDD096);
  static const double primaryButtonHeight = 56;

  bool _isLoading = false;
  bool _isResending = false;

  @override
  void dispose() {
    for (final controller in _digitControllers) {
      controller.dispose();
    }
    for (final focusNode in _digitFocusNodes) {
      focusNode.dispose();
    }
    super.dispose();
  }

  String _codeValue() {
    return _digitControllers.map((controller) => controller.text).join();
  }

  void _onDigitChanged(String value, int index) {
    if (value.length > 1) {
      final digits = value.replaceAll(RegExp(r'\D'), '');
      for (var i = 0; i < _digitControllers.length; i++) {
        _digitControllers[i].text = i < digits.length ? digits[i] : '';
      }
      final targetIndex = digits.length >= _digitControllers.length
          ? _digitControllers.length - 1
          : digits.length;
      _digitFocusNodes[targetIndex].requestFocus();
      return;
    }

    if (value.isNotEmpty && index < _digitFocusNodes.length - 1) {
      _digitFocusNodes[index + 1].requestFocus();
    }
  }

  String _resolveEmail() {
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is Map && args['email'] is String) {
      return (args['email'] as String).trim();
    }
    return '';
  }

  Future<void> _verifyCode() async {
    final email = _resolveEmail();
    final code = _codeValue().trim();

    if (email.isEmpty) {
      _showSnackBar('Email reset password tidak ditemukan');
      return;
    }

    if (code.length != 6) {
      _showSnackBar('Kode verifikasi harus 6 digit');
      return;
    }

    setState(() => _isLoading = true);

    try {
      final response = await _authService.verifyResetCode(email, code);
      final data = jsonDecode(response.body);
      final message = (data['message'] ?? 'Verifikasi gagal').toString();

      if (!mounted) return;

      if (response.statusCode >= 200 && response.statusCode < 300) {
        Navigator.pushReplacementNamed(
          context,
          '/reset-password',
          arguments: {
            'email': email,
            'resetToken': (data['resetToken'] ?? '').toString(),
          },
        );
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

  Future<void> _resendCode() async {
    final email = _resolveEmail();
    if (email.isEmpty) {
      _showSnackBar('Email reset password tidak ditemukan');
      return;
    }

    setState(() => _isResending = true);

    try {
      final response = await _authService.forgotPassword(email);
      final data = jsonDecode(response.body);
      if (!mounted) return;
      _showSnackBar((data['message'] ?? 'Kode verifikasi telah dikirim ulang').toString());
    } catch (_) {
      if (!mounted) return;
      _showSnackBar('Tidak dapat terhubung ke backend');
    } finally {
      if (mounted) {
        setState(() => _isResending = false);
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
    final height = MediaQuery.of(context).size.height;
    final email = _resolveEmail();

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Stack(
          children: [
            SizedBox(
              height: height * 0.46,
              width: double.infinity,
              child: Image.asset(
                'assets/images/2.jpg',
                fit: BoxFit.cover,
              ),
            ),
            Container(
              margin: EdgeInsets.only(top: height * 0.42),
              width: double.infinity,
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 32, 24, 16),
                child: Column(
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        child: Column(
                          children: [
                            const Text(
                              'Masukkan Kode',
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                fontFamily: 'TomatoGrotesk',
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              email.isEmpty
                                  ? 'Masukkan kode verifikasi yang dikirim ke email Anda'
                                  : 'Kode verifikasi telah dikirim ke $email',
                              style: const TextStyle(
                                color: Colors.black54,
                                fontFamily: 'TomatoGrotesk',
                                fontSize: 14,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 40),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: List.generate(
                                6,
                                (index) => SizedBox(
                                  width: 46,
                                  child: TextField(
                                    controller: _digitControllers[index],
                                    focusNode: _digitFocusNodes[index],
                                    keyboardType: TextInputType.number,
                                    textAlign: TextAlign.center,
                                    textInputAction: index == 5
                                        ? TextInputAction.done
                                        : TextInputAction.next,
                                    style: const TextStyle(
                                      fontSize: 24,
                                      fontWeight: FontWeight.bold,
                                      fontFamily: 'TomatoGrotesk',
                                    ),
                                    decoration: InputDecoration(
                                      filled: true,
                                      fillColor: Colors.grey.shade100,
                                      contentPadding: const EdgeInsets.symmetric(vertical: 16),
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                        borderSide: BorderSide.none,
                                      ),
                                      enabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                        borderSide: BorderSide(color: Colors.grey.shade300),
                                      ),
                                      focusedBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                        borderSide: const BorderSide(color: creamColor, width: 1.5),
                                      ),
                                    ),
                                    maxLength: 1,
                                    buildCounter: (
                                      context, {
                                      required currentLength,
                                      required isFocused,
                                      required maxLength,
                                    }) => null,
                                    onChanged: (value) => _onDigitChanged(value, index),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 20),
                            TextButton(
                              onPressed: _isResending ? null : _resendCode,
                              child: Text(
                                _isResending ? 'Mengirim ulang...' : 'Belum menerima kode? Kirim ulang',
                                style: const TextStyle(
                                  color: Colors.black,
                                  fontFamily: 'TomatoGrotesk',
                                  fontSize: 14,
                                ),
                              ),
                            ),
                            const SizedBox(height: 25),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(
                      width: double.infinity,
                      height: primaryButtonHeight,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _verifyCode,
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
                                'Verifikasi dan Lanjutkan',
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
                  ],
                ),
              ),
            ),
            Positioned(
              top: 10,
              left: 10,
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.3),
                  shape: BoxShape.circle,
                ),
                child: IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.white, size: 20),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
