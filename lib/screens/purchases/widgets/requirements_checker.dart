import 'package:flutter/material.dart';
import 'purchase_theme.dart';

class RequirementsChecker extends StatelessWidget {
  const RequirementsChecker({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: PurchaseTheme.spacing16),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: PurchaseTheme.orangeBg,
                  borderRadius: BorderRadius.circular(PurchaseTheme.radiusSmall),
                ),
                child: const Icon(
                  Icons.checklist_rounded,
                  color: PurchaseTheme.brown,
                  size: PurchaseTheme.iconMedium,
                ),
              ),
              const SizedBox(width: PurchaseTheme.spacing12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Persyaratan Bukti Pembayaran',
                      style: PurchaseTheme.heading2,
                    ),
                    SizedBox(height: PurchaseTheme.spacing4),
                    Text(
                      'Pastikan bukti pembayaran Anda memenuhi semua syarat berikut',
                      style: PurchaseTheme.bodySecondary,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        _RequirementItem(
          icon: Icons.receipt_rounded,
          title: 'Bukti Pembayaran Lengkap',
          description: 'Harus menampilkan kwitansi atau konfirmasi pembayaran yang jelas',
          isRequired: true,
        ),
        const SizedBox(height: PurchaseTheme.spacing12),
        _RequirementItem(
          icon: Icons.monetization_on_rounded,
          title: 'Nominal Sesuai',
          description: 'Jumlah pembayaran harus sesuai dengan total pesanan properti',
          isRequired: true,
        ),
        const SizedBox(height: PurchaseTheme.spacing12),
        _RequirementItem(
          icon: Icons.person_rounded,
          title: 'Nama Penerima Terlihat',
          description: 'Nama penerima atau rekening harus terlihat jelas di bukti pembayaran',
          isRequired: true,
        ),
        const SizedBox(height: PurchaseTheme.spacing12),
        _RequirementItem(
          icon: Icons.access_time_rounded,
          title: 'Tanggal dan Waktu Terlihat',
          description: 'Tanggal dan jam transaksi harus terlihat dengan jelas',
          isRequired: true,
        ),
        const SizedBox(height: PurchaseTheme.spacing12),
        _RequirementItem(
          icon: Icons.image_rounded,
          title: 'Format File',
          description: 'JPG, PNG, atau WEBP (transparansi PNG akan dikonversi)',
          isRequired: false,
        ),
        const SizedBox(height: PurchaseTheme.spacing12),
        _RequirementItem(
          icon: Icons.storage_rounded,
          title: 'Ukuran File',
          description: 'Maksimal 8 MB untuk performa optimal',
          isRequired: false,
        ),
        const SizedBox(height: PurchaseTheme.spacing12),
        _RequirementItem(
          icon: Icons.image_rounded,
          title: 'Kualitas Gambar',
          description: 'Gambar harus jelas dan tidak blur agar dapat diverifikasi',
          isRequired: true,
        ),
      ],
    );
  }
}

class _RequirementItem extends StatelessWidget {
  const _RequirementItem({
    required this.icon,
    required this.title,
    required this.description,
    required this.isRequired,
  });

  final IconData icon;
  final String title;
  final String description;
  final bool isRequired;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(PurchaseTheme.spacing12),
      decoration: BoxDecoration(
        color: isRequired
            ? PurchaseTheme.warning.withOpacity(0.05)
            : PurchaseTheme.background,
        borderRadius: BorderRadius.circular(PurchaseTheme.radiusMedium),
        border: Border.all(
          color: isRequired
              ? PurchaseTheme.warning.withOpacity(0.2)
              : PurchaseTheme.border,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: isRequired
                  ? PurchaseTheme.warning.withOpacity(0.15)
                  : PurchaseTheme.success.withOpacity(0.15),
              borderRadius: BorderRadius.circular(PurchaseTheme.radiusSmall),
            ),
            child: Icon(
              isRequired ? icon : Icons.check_circle_rounded,
              color: isRequired ? PurchaseTheme.warning : PurchaseTheme.success,
              size: 16,
            ),
          ),
          const SizedBox(width: PurchaseTheme.spacing12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: PurchaseTheme.darkBrown,
                    fontFamily: 'TomatoGrotesk',
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  description,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: PurchaseTheme.hintText,
                    fontFamily: 'TomatoGrotesk',
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
          if (isRequired)
            const Padding(
              padding: EdgeInsets.only(left: PurchaseTheme.spacing8),
              child: Text(
                '*',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: PurchaseTheme.error,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
