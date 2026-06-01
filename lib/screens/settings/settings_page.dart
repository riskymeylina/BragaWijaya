import 'package:flutter/material.dart';

import '../../services/app_config.dart';
import '../../services/auth_service.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final AuthService _authService = AuthService();
  final TextEditingController _backendUrlController = TextEditingController();
  Map<String, dynamic>? _session;
  bool _isSavingBackendUrl = false;
  String? _backendUrlFeedback;

  @override
  void initState() {
    super.initState();
    _loadSession();
    _backendUrlController.text = AppConfig.serverBaseUrl;
  }

  @override
  void dispose() {
    _backendUrlController.dispose();
    super.dispose();
  }

  Future<void> _loadSession() async {
    final session = await _authService.getSession();
    if (!mounted) return;
    setState(() => _session = session);
  }

  Future<void> _saveBackendUrl() async {
    final backendUrl = _backendUrlController.text.trim();
    if (backendUrl.isEmpty) {
      setState(
        () => _backendUrlFeedback = 'Alamat backend tidak boleh kosong.',
      );
      return;
    }

    setState(() {
      _isSavingBackendUrl = true;
      _backendUrlFeedback = null;
    });

    final isReachable = await AppConfig.testMobileBaseUrl(backendUrl);
    if (!mounted) return;

    if (!isReachable) {
      setState(() {
        _isSavingBackendUrl = false;
        _backendUrlFeedback =
            'Backend tidak bisa dijangkau dari HP. Periksa IP dan port server.';
      });
      return;
    }

    await AppConfig.saveMobileBaseUrl(backendUrl);
    if (!mounted) return;

    setState(() {
      _isSavingBackendUrl = false;
      _backendUrlFeedback = 'Backend tersimpan dan siap dipakai.';
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Alamat backend berhasil disimpan')),
    );
  }

  Future<void> _resetBackendUrl() async {
    await AppConfig.clearMobileBaseUrl();
    if (!mounted) return;
    setState(() {
      _backendUrlController.text = AppConfig.serverBaseUrl;
      _backendUrlFeedback = 'Kembali ke alamat default perangkat.';
    });
  }

  @override
  Widget build(BuildContext context) {
    final name = _session?['name']?.toString() ?? 'Pengguna';
    final email = _session?['email']?.toString() ?? '-';
    final role = _session?['role']?.toString() ?? '-';

    return Scaffold(
      backgroundColor: const Color(0xFFFFF6EC),
      appBar: AppBar(
        title: const Text('Pengaturan'),
        backgroundColor: const Color(0xFFFFF6EC),
        foregroundColor: const Color(0xFF2F2318),
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _SettingsCard(
            title: 'Koneksi Backend',
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Gunakan alamat backend LAN yang bisa dijangkau HP. Contoh: http://192.168.1.10:3000',
                      style: TextStyle(
                        fontSize: 13,
                        color: Color(0xFF6D5540),
                        height: 1.35,
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _backendUrlController,
                      keyboardType: TextInputType.url,
                      decoration: InputDecoration(
                        labelText: 'Alamat backend',
                        prefixIcon: const Icon(Icons.link_rounded),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    if (_backendUrlFeedback != null)
                      Text(
                        _backendUrlFeedback!,
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: Color(0xFF8C4E1F),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: FilledButton(
                            onPressed: _isSavingBackendUrl
                                ? null
                                : _saveBackendUrl,
                            child: _isSavingBackendUrl
                                ? const SizedBox(
                                    height: 18,
                                    width: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Text('Simpan & Uji'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        TextButton(
                          onPressed: _resetBackendUrl,
                          child: const Text('Reset'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _SettingsCard(
            title: 'Akun',
            children: [
              _InfoTile(
                icon: Icons.person_rounded,
                title: name,
                subtitle: role,
              ),
              _InfoTile(
                icon: Icons.email_rounded,
                title: email,
                subtitle: 'Email login',
              ),
            ],
          ),
          const SizedBox(height: 14),
          _SettingsCard(
            title: 'Preferensi',
            children: [
              SwitchListTile(
                value: true,
                onChanged: null,
                title: const Text('Notifikasi aplikasi'),
                subtitle: const Text('Dikelola dari halaman Notifikasi'),
                secondary: const Icon(Icons.notifications_active_rounded),
              ),
              ListTile(
                leading: const Icon(Icons.favorite_rounded),
                title: const Text('Properti favorit'),
                subtitle: const Text('Lihat daftar properti yang disukai'),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => Navigator.pushNamed(
                  context,
                  '/home',
                  arguments: {'selectedIndex': 3},
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _SettingsCard(
            title: 'Akses Cepat',
            children: [
              ListTile(
                leading: const Icon(Icons.notifications_rounded),
                title: const Text('Notifikasi'),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => Navigator.pushNamed(context, '/notifications'),
              ),
              ListTile(
                leading: const Icon(Icons.help_rounded),
                title: const Text('Bantuan'),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => Navigator.pushNamed(context, '/help'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SettingsCard extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _SettingsCard({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE6D4BC)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
            child: Text(
              title,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900),
            ),
          ),
          ...children,
        ],
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _InfoTile({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      subtitle: Text(subtitle),
    );
  }
}
