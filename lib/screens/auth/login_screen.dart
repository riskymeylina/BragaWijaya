// lib/screens/login_screen.dart
import 'package:flutter/material.dart';
import 'dart:convert';
import '../../services/auth_service.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final AuthService _authService = AuthService();
  final _emailController = TextEditingController();
  final _passController = TextEditingController();
  String _selectedRole = UserRoles.buyer;

  bool _isLoading = false;
  static const Color creamColor = Color(0xFFFDD096);
  static const double primaryButtonHeight = 56;

  @override
  void dispose() {
    _emailController.dispose();
    _passController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (_emailController.text.isEmpty || _passController.text.isEmpty) {
      _showSnackBar('Email dan Password wajib diisi');
      return;
    }

    setState(() => _isLoading = true);

    try {
      final response = await _authService.loginUser(
        _emailController.text.trim(),
        _passController.text,
        role: _selectedRole,
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        String userName = data['user']?['name'] ?? 'Pengguna';
        await _authService.saveSession(data, userName, _emailController.text);

        if (!mounted) return;
        _showSnackBar('Selamat Datang, $userName!');
        Navigator.pushReplacementNamed(context, '/home');
      } else {
        if (!mounted) return;
        _showSnackBar(data['message'] ?? 'Email atau Password salah');
      }
    } catch (e) {
      if (!mounted) return;
      _showSnackBar('Koneksi gagal. Pastikan server Laravel berjalan');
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
      _showSnackBar('Berhasil masuk dengan $provider');
      Navigator.pushReplacementNamed(context, '/home');
    } catch (_) {
      if (!mounted) return;
      _showSnackBar('Login dengan $provider gagal');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView( // SELURUH HALAMAN BISA DI-SCROLL
          physics: const BouncingScrollPhysics(),
          child: Stack(
            children: [
              // Header Image
              SizedBox(
                height: height * 0.42,
                width: double.infinity,
                child: Image.asset(
                  'assets/images/3.jpg',
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(color: Colors.grey[200]),
                ),
              ),

              // Kotak Putih dengan lengkung ke dalam (curved inward)
              Column(
                children: [
                  SizedBox(height: height * 0.38), // Overlap dengan gambar
                  ClipRRect(
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(40)),
                    child: Container(
                      width: double.infinity,
                      color: Colors.white,
                      padding: const EdgeInsets.fromLTRB(24, 40, 24, 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Masuk ke Akun Penjualan Properti',
                            style: TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'TomatoGrotesk',
                              color: Colors.black87,
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Selamat datang kembali! Kelola penjualan properti Anda dengan mudah.',
                            style: TextStyle(
                              color: Colors.black54,
                              fontSize: 15,
                              fontFamily: 'TomatoGrotesk',
                            ),
                          ),
                          const SizedBox(height: 32),

                          _buildLabel('Alamat Email', isRequired: true),
                          const SizedBox(height: 10),
                          _buildTextField(_emailController, hint: ''),
                          const SizedBox(height: 20),

                          _buildLabel('Peran Pengguna', isRequired: true),
                          const SizedBox(height: 10),
                          _buildRoleSelector(),
                          const SizedBox(height: 20),

                          _buildLabel('Kata Sandi', isRequired: true),
                          const SizedBox(height: 10),
                          _buildTextField(_passController, hint: '', isPassword: true),

                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton(
                              onPressed: () => Navigator.pushNamed(context, '/forgot'),
                              child: const Text(
                                'Lupa Kata Sandi?',
                                style: TextStyle(
                                  color: Colors.black87,
                                  fontFamily: 'TomatoGrotesk',
                                  fontSize: 14,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),

                          SizedBox(
                            width: double.infinity,
                            height: primaryButtonHeight,
                            child: ElevatedButton(
                              onPressed: _isLoading ? null : _login,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: creamColor,
                                foregroundColor: Colors.black,
                                elevation: 0,
                                shape: const StadiumBorder(),
                              ),
                              child: _isLoading
                                  ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.black, strokeWidth: 2))
                                  : const Text('Masuk', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black, fontFamily: 'TomatoGrotesk')),
                            ),
                          ),
                          const SizedBox(height: 30),

                          Row(
                            children: [
                              Expanded(child: Divider(color: Colors.grey[300], thickness: 1)),
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 16),
                                child: Text('Atau lanjut dengan', style: TextStyle(color: Colors.grey[600], fontSize: 14, fontFamily: 'TomatoGrotesk')),
                              ),
                              Expanded(child: Divider(color: Colors.grey[300], thickness: 1)),
                            ],
                          ),
                          const SizedBox(height: 24),

                          _socialButton(
                            icon: Image.asset('assets/images/google.png', height: 20, width: 20, errorBuilder: (_, __, ___) => const Icon(Icons.g_mobiledata, size: 20)),
                            text: 'Masuk dengan Google',
                            onTap: _isLoading ? null : () => _socialLogin('Google'),
                          ),
                          const SizedBox(height: 16),
                          _socialButton(
                            icon: Image.asset('assets/images/facebook.png', height: 20, width: 20, errorBuilder: (_, __, ___) => const Icon(Icons.facebook, size: 20, color: Colors.blue)),
                            text: 'Masuk dengan Facebook',
                            onTap: _isLoading ? null : () => _socialLogin('Facebook'),
                          ),
                          const SizedBox(height: 30),

                          Center(
                            child: TextButton(
                              onPressed: () => Navigator.pushNamed(context, '/register'),
                              child: RichText(
                                text: const TextSpan(
                                  style: TextStyle(color: Colors.black87, fontSize: 15, fontFamily: 'TomatoGrotesk'),
                                  children: [
                                    TextSpan(text: 'Belum punya akun? '),
                                    TextSpan(text: 'Daftar sekarang', style: TextStyle(color: creamColor, fontWeight: FontWeight.bold, decoration: TextDecoration.underline)),
                                  ],
                                ),
                              ),
                            ),
                          ),

                          SizedBox(height: MediaQuery.of(context).padding.bottom + 40), // Extra space bawah
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String text, {bool isRequired = false}) {
    return RichText(
      text: TextSpan(
        style: const TextStyle(fontFamily: 'TomatoGrotesk', fontSize: 14, color: Colors.black87),
        children: [
          TextSpan(text: text),
          if (isRequired) const TextSpan(text: ' *', style: TextStyle(color: Colors.red)),
        ],
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, {required String hint, bool isPassword = false}) {
    return TextField(
      controller: controller,
      obscureText: isPassword,
      keyboardType: isPassword ? TextInputType.visiblePassword : TextInputType.emailAddress,
      style: const TextStyle(fontFamily: 'TomatoGrotesk'),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: Colors.grey[400], fontFamily: 'TomatoGrotesk'),
        filled: true,
        fillColor: Colors.grey.shade50,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide.none),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide(color: Colors.grey.shade300)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: const BorderSide(color: creamColor, width: 2)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      ),
    );
  }

  Widget _buildRoleSelector() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 2),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: _selectedRole,
          isExpanded: true,
          icon: const Icon(Icons.keyboard_arrow_down_rounded),
          style: const TextStyle(
            fontFamily: 'TomatoGrotesk',
            fontSize: 15,
            color: Colors.black87,
            fontWeight: FontWeight.w600,
          ),
          items: UserRoles.all
              .map(
                (role) => DropdownMenuItem<String>(
                  value: role,
                  child: Text(UserRoles.label(role)),
                ),
              )
              .toList(),
          onChanged: _isLoading
              ? null
              : (value) {
                  if (value == null) return;
                  setState(() => _selectedRole = value);
                },
        ),
      ),
    );
  }

  Widget _socialButton({required Widget icon, required String text, VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        height: 56,
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: Colors.grey.shade300),
          borderRadius: BorderRadius.circular(30),
        ),
        child: Center(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              icon,
              const SizedBox(width: 16),
              Text(text, style: const TextStyle(fontFamily: 'TomatoGrotesk', fontSize: 16, fontWeight: FontWeight.w500, color: Colors.black87)),
            ],
          ),
        ),
      ),
    );
  }
}











