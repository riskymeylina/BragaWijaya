import 'dart:convert';

import 'package:flutter/material.dart';

import '../../services/auth_service.dart';
import 'utils/auth_feedback.dart';
import 'widgets/auth_field_label.dart';
import 'widgets/auth_footer_link.dart';
import 'widgets/auth_page_scaffold.dart';
import 'widgets/auth_primary_button.dart';
import 'widgets/auth_text_field.dart';
import 'widgets/login_social_button.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final AuthService _authService = AuthService();
  final _emailController = TextEditingController();
  final _passController = TextEditingController();

  bool _isLoading = false;
  bool _isPasswordVisible = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (_emailController.text.isEmpty || _passController.text.isEmpty) {
      showAuthSnackBar(context, 'Email dan Password wajib diisi', isError: true);
      return;
    }

    setState(() => _isLoading = true);

    try {
      final response = await _authService.loginUser(
        _emailController.text.trim(),
        _passController.text,
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        final userName = data['user']?['name'] ?? 'Pengguna';

        if (!mounted) return;
        showAuthSnackBar(context, 'Selamat Datang, $userName!');
        Navigator.pushReplacementNamed(context, '/home');
      } else {
        if (!mounted) return;
        showAuthSnackBar(
          context,
          data['message'] ?? 'Email atau Password salah',
          isError: true,
        );
      }
    } catch (e) {
      if (!mounted) return;
      showAuthSnackBar(
        context,
        'Koneksi gagal. Pastikan backend Express berjalan',
        isError: true,
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _socialLogin(String provider) async {
    setState(() => _isLoading = true);
    try {
      final socialEmail = provider == 'Google'
          ? 'google.user@properti.com'
          : 'facebook.user@properti.com';
      final socialName = provider == 'Google' ? 'Pengguna Google' : 'Pengguna Facebook';

      await _authService.saveSession(
        {
          'token': 'social-token-${provider.toLowerCase()}',
          'user': {
            'name': socialName,
            'email': socialEmail,
            'role': UserRoles.buyer,
          },
        },
        socialName,
        socialEmail,
      );

      if (!mounted) return;
      showAuthSnackBar(context, 'Berhasil masuk dengan $provider');
      Navigator.pushReplacementNamed(context, '/home');
    } catch (_) {
      if (!mounted) return;
      showAuthSnackBar(context, 'Login dengan $provider gagal', isError: true);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthPageScaffold(
      headerImagePath: 'assets/images/3.jpg',
      title: 'Masuk ke Akun Penjualan Properti',
      subtitle: 'Selamat datang kembali! Kelola penjualan properti Anda dengan mudah.',
      footer: AuthFooterLink(
        prefixText: 'Belum punya akun? ',
        actionText: 'Daftar sekarang',
        onTap: () => Navigator.pushNamed(context, '/register'),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AuthFieldLabel(text: 'Alamat Email', isRequired: true),
          const SizedBox(height: 10),
          AuthTextField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            borderRadius: 30,
            contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          ),
          const SizedBox(height: 20),
          const AuthFieldLabel(text: 'Kata Sandi', isRequired: true),
          const SizedBox(height: 10),
          AuthTextField(
            controller: _passController,
            isPassword: true,
            isPasswordVisible: _isPasswordVisible,
            onTogglePasswordVisibility: () {
              setState(() => _isPasswordVisible = !_isPasswordVisible);
            },
            borderRadius: 30,
            contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () => Navigator.pushNamed(context, '/forgot'),
              child: const Text(
                'Lupa Kata Sandi?',
                style: TextStyle(
                  color: Colors.black87,
                  fontSize: 14,
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          AuthPrimaryButton(
            label: 'Masuk',
            onPressed: _login,
            isLoading: _isLoading,
          ),
          const SizedBox(height: 30),
          Row(
            children: [
              Expanded(child: Divider(color: Colors.grey[300], thickness: 1)),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  'Atau lanjut dengan',
                  style: TextStyle(color: Colors.grey[600], fontSize: 14),
                ),
              ),
              Expanded(child: Divider(color: Colors.grey[300], thickness: 1)),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              LoginSocialButton(
                icon: Icons.g_mobiledata,
                label: 'Google',
                onTap: () => _socialLogin('Google'),
              ),
              const SizedBox(width: 12),
              LoginSocialButton(
                icon: Icons.facebook,
                label: 'Facebook',
                onTap: () => _socialLogin('Facebook'),
              ),
            ],
          ),
          SizedBox(height: MediaQuery.of(context).padding.bottom + 20),
        ],
      ),
    );
  }
}
