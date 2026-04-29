import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

const Color _consultationCream = Color(0xFFFDD096);
const Color _consultationBrown = Color(0xFF8B4F1F);
const Color _consultationDeepBrown = Color(0xFF5E3210);
const Color _consultationInk = Color(0xFF2E2A26);
const Color _consultationSurface = Color(0xFFFFFBF6);

class ConsultationPage extends StatelessWidget {
  const ConsultationPage({super.key});

  void _startWhatsAppConsultation(BuildContext context) {
    _launch('https://wa.me/6281234567890');
  }

  Future<void> _launch(String uriString) async {
    final uri = Uri.parse(uriString);
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  void _openBuyerSurveyRequests(BuildContext context) {
    Navigator.pushNamed(context, '/buyer-survey-requests');
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).padding.bottom;

    return Scaffold(
      backgroundColor: _consultationSurface,
      body: Stack(
        children: [
          const _BackgroundDecor(),
          SafeArea(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _TopBar(
                      onBack: () => Navigator.pop(context),
                      onNotifications: () => Navigator.pushNamed(context, '/notifications'),
                    ),
                    const SizedBox(height: 14),
                    _HeroCard(
                      onPrimaryTap: () => _launch('https://wa.me/6281234567890'),
                      onSecondaryTap: () => _launch('mailto:konsultasi@penjualanproperti.id?subject=Konsultasi%20Properti'),
                    ),
                    const SizedBox(height: 14),
                    _SectionCard(
                      title: 'Topik untuk Calon Pembeli',
                      subtitle: 'Pilih topik yang ingin dibahas. Untuk penjualan properti, tim pemasaran akan menanganinya di jalur lain.',
                      child: Column(
                        children: [
                          Wrap(
                            spacing: 10,
                            runSpacing: 10,
                            children: [
                              _ConsultationTopicChip(
                                label: 'Beli rumah pertama',
                                onTap: () => _launch('https://wa.me/6281234567890'),
                              ),
                              _ConsultationTopicChip(
                                label: 'Cari rumah sesuai budget',
                                onTap: () => _launch('https://wa.me/6281234567890'),
                              ),
                              _ConsultationTopicChip(
                                label: 'Survey lokasi',
                                onTap: () => _openBuyerSurveyRequests(context),
                              ),
                              _ConsultationTopicChip(
                                label: 'Cek legal & dokumen',
                                onTap: () => _launch('https://wa.me/6281234567890'),
                              ),
                              _ConsultationTopicChip(
                                label: 'Simulasi KPR',
                                onTap: () => _launch('https://wa.me/6281234567890'),
                              ),
                              _ConsultationTopicChip(
                                label: 'Lokasi strategis',
                                onTap: () => _launch('https://wa.me/6281234567890'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    _SectionCard(
                      title: 'Alur Konsultasi',
                      subtitle: 'Mulai dari topik lalu lanjut ke chat atau jadwal survei.',
                      child: Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: const [
                          _TopicChip(label: 'Chat cepat via WhatsApp'),
                          _TopicChip(label: 'Lihat jadwal survei'),
                          _TopicChip(label: 'Tanya legal & dokumen'),
                          _TopicChip(label: 'Simulasi KPR'),
                          _TopicChip(label: 'Rekomendasi lokasi'),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    _SectionCard(
                      title: 'Alur Konsultasi',
                      subtitle: 'Ringkas, terarah, dan tidak bertele-tele.',
                      child: Column(
                        children: const [
                          _ProcessStep(
                            number: '01',
                            title: 'Pilih topik',
                            description: 'Klik topik yang paling sesuai dengan kebutuhan Anda.',
                          ),
                          SizedBox(height: 12),
                          _ProcessStep(
                            number: '02',
                            title: 'Lanjut ke jalur tepat',
                            description: 'Topik survei akan dibawa ke halaman jadwal survei, topik lain ke chat.',
                          ),
                          SizedBox(height: 12),
                          _ProcessStep(
                            number: '03',
                            title: 'Dapat tindak lanjut',
                            description: 'Tim menyiapkan rekomendasi, jadwal, atau langkah berikutnya.',
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    _SectionCard(
                      title: 'Siap Mulai?',
                      subtitle: 'Tekan tombol di bawah untuk membuka kanal konsultasi tercepat.',
                      child: Column(
                        children: [
                          SizedBox(
                            width: double.infinity,
                            height: 56,
                            child: ElevatedButton(
                              onPressed: () => _launch('https://wa.me/6281234567890'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: _consultationCream,
                                foregroundColor: Colors.black,
                                elevation: 0,
                                shape: const StadiumBorder(),
                                shadowColor: Colors.transparent,
                              ),
                              child: const Text(
                                'Mulai Konsultasi',
                                style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'Halaman ini dibuat khusus agar terasa premium tanpa mengubah tampilan halaman lain.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.black.withValues(alpha: 0.55),
                              fontSize: 12.5,
                              height: 1.45,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: bottomInset + 18),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BackgroundDecor extends StatelessWidget {
  const _BackgroundDecor();

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: IgnorePointer(
        child: Stack(
          children: [
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFFFFF8EF), Color(0xFFFFFCFA), Color(0xFFF8F2EA)],
                ),
              ),
            ),
            Positioned(
              top: -70,
              right: -30,
              child: _GlowOrb(size: 190, color: Color(0xFFFFE1B3)),
            ),
            Positioned(
              top: 120,
              left: -48,
              child: _GlowOrb(size: 140, color: Color(0xFFF3D0A2)),
            ),
            Positioned(
              bottom: 150,
              right: -24,
              child: _GlowOrb(size: 120, color: Color(0xFFF7E6CF)),
            ),
          ],
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.onBack, required this.onNotifications});

  final VoidCallback onBack;
  final VoidCallback onNotifications;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _RoundIconButton(
          icon: Icons.arrow_back_rounded,
          backgroundColor: Colors.white.withValues(alpha: 0.92),
          iconColor: _consultationBrown,
          onTap: onBack,
        ),
        const SizedBox(width: 12),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Konsultasi Properti',
                style: TextStyle(
                  fontFamily: 'TomatoGrotesk',
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: _consultationInk,
                ),
              ),
              SizedBox(height: 4),
              Text(
                'Ruang diskusi yang lebih rapi, nyaman, dan cepat.',
                style: TextStyle(
                  fontSize: 13,
                  color: Color(0xFF6E6257),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        _RoundIconButton(
          icon: Icons.notifications_none_rounded,
          backgroundColor: const Color(0xFF8B4F1F),
          iconColor: Colors.white,
          onTap: onNotifications,
        ),
      ],
    );
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({required this.onPrimaryTap, required this.onSecondaryTap});

  final VoidCallback onPrimaryTap;
  final VoidCallback onSecondaryTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(32),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF5B2F11), Color(0xFF8B4F1F), Color(0xFFC07C38)],
        ),
        boxShadow: [
          BoxShadow(
            color: _consultationBrown.withValues(alpha: 0.18),
            blurRadius: 30,
            offset: const Offset(0, 16),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -16,
            top: -20,
            child: _GlowOrb(size: 96, color: Colors.white.withValues(alpha: 0.10)),
          ),
          Positioned(
            left: -18,
            bottom: -18,
            child: _GlowOrb(size: 82, color: const Color(0xFFFDD096).withValues(alpha: 0.24)),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
                ),
                child: const Text(
                  'Tim konsultasi siap bantu',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
              ),
              const SizedBox(height: 18),
              const Text(
                'Konsultasi properti yang terasa lebih personal, hangat, dan jelas.',
                style: TextStyle(
                  fontFamily: 'TomatoGrotesk',
                  fontSize: 26,
                  height: 1.05,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Diskusikan kebutuhan beli, jual, survey, legalitas, sampai strategi pemasaran dalam satu alur yang rapi dan nyaman.',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.92),
                  height: 1.45,
                  fontSize: 13.5,
                ),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: const [
                  _MiniStat(label: 'Respon cepat', value: '15 menit'),
                  _MiniStat(label: 'Jam layanan', value: '09.00 - 18.00'),
                  _MiniStat(label: 'Fokus', value: 'Beli / Jual'),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 50,
                      child: ElevatedButton(
                        onPressed: onPrimaryTap,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _consultationCream,
                          foregroundColor: Colors.black,
                          elevation: 0,
                          shape: const StadiumBorder(),
                        ),
                        child: const Text(
                          'WhatsApp Sekarang',
                          style: TextStyle(fontWeight: FontWeight.w800),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: SizedBox(
                      height: 50,
                      child: OutlinedButton(
                        onPressed: onSecondaryTap,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          side: BorderSide(color: Colors.white.withValues(alpha: 0.35)),
                          shape: const StadiumBorder(),
                        ),
                        child: const Text(
                          'Kirim Email',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.subtitle,
    required this.child,
  });

  final String title;
  final String subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: Colors.black.withValues(alpha: 0.04)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontFamily: 'TomatoGrotesk',
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: _consultationInk,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            style: TextStyle(
              color: Colors.black.withValues(alpha: 0.56),
              height: 1.4,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 8),
          child,
        ],
      ),
    );
  }
}

class _ContactTile extends StatelessWidget {
  const _ContactTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.accent,
    required this.onTap,
    this.wide = false,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color accent;
  final VoidCallback onTap;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFFF8F4EE),
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.all(wide ? 16 : 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: accent.withValues(alpha: 0.10)),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.white.withValues(alpha: 0.92),
                const Color(0xFFFBF7F1),
              ],
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: accent),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 14.5,
                        color: _consultationInk,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: TextStyle(
                        color: Colors.black.withValues(alpha: 0.56),
                        fontSize: 12.5,
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(Icons.arrow_forward_ios_rounded, size: 14, color: accent),
            ],
          ),
        ),
      ),
    );
  }
}

class _TopicChip extends StatelessWidget {
  const _TopicChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Chip(
      label: Text(
        label,
        style: const TextStyle(
          fontWeight: FontWeight.w700,
          fontSize: 12.5,
        ),
      ),
      backgroundColor: const Color(0xFFF7E7CC),
      side: BorderSide(color: const Color(0xFFEFD7B3).withValues(alpha: 0.8)),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
    );
  }
}

class _ProcessStep extends StatelessWidget {
  const _ProcessStep({
    required this.number,
    required this.title,
    required this.description,
  });

  final String number;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFBF8F2),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.black.withValues(alpha: 0.04)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: const Color(0xFFFDD096),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFFDD096).withValues(alpha: 0.32),
                  blurRadius: 12,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Center(
              child: Text(
                number,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 11,
                  color: Colors.black,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 14.5,
                    color: _consultationInk,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: TextStyle(
                    color: Colors.black.withValues(alpha: 0.58),
                    fontSize: 12.5,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withValues(alpha: 0.15)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.82),
              fontSize: 11,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13.5,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _GlowOrb extends StatelessWidget {
  const _GlowOrb({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
      ),
    );
  }
}

class _RoundIconButton extends StatelessWidget {
  const _RoundIconButton({
    required this.icon,
    required this.backgroundColor,
    required this.iconColor,
    required this.onTap,
  });

  final IconData icon;
  final Color backgroundColor;
  final Color iconColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: backgroundColor,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 44,
          height: 44,
          child: Icon(icon, color: iconColor),
        ),
      ),
    );
  }
}

class _ConsultationTopicChip extends StatelessWidget {
  const _ConsultationTopicChip({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFFF7E7CC),
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: const Color(0xFFEFD7B3)),
          ),
          child: Text(
            label,
            style: const TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 12.5,
              color: Color(0xFF5A4635),
            ),
          ),
        ),
      ),
    );
  }
}