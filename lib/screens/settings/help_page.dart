import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class HelpPage extends StatelessWidget {
  const HelpPage({super.key});

  Future<void> _openEmail(BuildContext context) async {
    final uri = Uri.parse(
      'mailto:admin@pui.local?subject=Bantuan%20Aplikasi%20PUI',
    );
    final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!launched && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tidak dapat membuka aplikasi email.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF6EC),
      appBar: AppBar(
        title: const Text('Bantuan'),
        backgroundColor: const Color(0xFFFFF6EC),
        foregroundColor: const Color(0xFF2F2318),
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _HelpCard(
            icon: Icons.search_rounded,
            title: 'Cari properti',
            body:
                'Gunakan search dan filter untuk menemukan properti berdasarkan nama, lokasi, kategori, ukuran, dan harga.',
          ),
          _HelpCard(
            icon: Icons.home_work_rounded,
            title: 'Detail properti',
            body:
                'Buka kartu properti untuk melihat detail, galeri, konsultasi, survey, atau lanjut ke pembelian.',
          ),
          _HelpCard(
            icon: Icons.receipt_long_rounded,
            title: 'Transaksi',
            body:
                'Pantau status pembelian melalui menu transaksi dan unggah bukti pembayaran saat diminta.',
          ),
          _HelpCard(
            icon: Icons.support_agent_rounded,
            title: 'Butuh bantuan admin?',
            body:
                'Hubungi admin jika data akun, konsultasi, atau transaksi memerlukan pengecekan manual.',
            action: ElevatedButton.icon(
              onPressed: () => _openEmail(context),
              icon: const Icon(Icons.email_rounded),
              label: const Text('Email Admin'),
            ),
          ),
        ],
      ),
    );
  }
}

class _HelpCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String body;
  final Widget? action;

  const _HelpCard({
    required this.icon,
    required this.title,
    required this.body,
    this.action,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE6D4BC)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: const Color(0xFF8E4E16), size: 30),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  body,
                  style: const TextStyle(
                    color: Color(0xFF6D5540),
                    height: 1.35,
                  ),
                ),
                if (action != null) ...[const SizedBox(height: 12), action!],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
