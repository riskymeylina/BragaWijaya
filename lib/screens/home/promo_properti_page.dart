import 'package:flutter/material.dart';

class PromoPropertiPage extends StatelessWidget {
  const PromoPropertiPage({super.key});

  static const List<_PromoItem> _promos = [
    _PromoItem(
      title: 'Diskon Booking Fee 25%',
      subtitle: 'Cluster Sunrise Residence - Bandung Timur',
      image: 'assets/images/1.jpg',
      price: 'Mulai Rp 650 jt',
    ),
    _PromoItem(
      title: 'Gratis Biaya KPR 1 Tahun',
      subtitle: 'Villa Green Valley - Lembang',
      image: 'assets/images/2.jpg',
      price: 'Mulai Rp 1.2 M',
    ),
    _PromoItem(
      title: 'Cashback Furnitur 15 Juta',
      subtitle: 'Ruko Prime Bisnis - Kota Bandung',
      image: 'assets/images/home atas.jpg',
      price: 'Mulai Rp 980 jt',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF6EC),
      appBar: AppBar(
        title: const Text('Promo Properti Saat Ini'),
        backgroundColor: const Color(0xFFFFEFD8),
        foregroundColor: const Color(0xFF6E3F16),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 18),
        itemCount: _promos.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final promo = _promos[index];
          return _PromoListCard(item: promo);
        },
      ),
    );
  }
}

class _PromoListCard extends StatelessWidget {
  final _PromoItem item;

  const _PromoListCard({required this.item});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5C8A7)),
        boxShadow: const [
          BoxShadow(color: Color(0x19000000), blurRadius: 10, offset: Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(15)),
            child: Image.asset(
              item.image,
              fit: BoxFit.cover,
              height: 165,
              width: double.infinity,
              errorBuilder: (_, __, ___) => Container(
                height: 165,
                color: const Color(0xFFF3DDC2),
                child: const Center(
                  child: Icon(Icons.image_not_supported_rounded, color: Color(0xFF8E4E16)),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF3A2B1F),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  item.subtitle,
                  style: const TextStyle(fontSize: 13.5, color: Color(0xFF6D5540)),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.local_offer_rounded, size: 18, color: Color(0xFF8E4E16)),
                    const SizedBox(width: 6),
                    Text(
                      item.price,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF8E4E16),
                      ),
                    ),
                    const Spacer(),
                    TextButton(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Promo ${item.title} dipilih')),
                        );
                      },
                      child: const Text('Lihat Detail'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PromoItem {
  final String title;
  final String subtitle;
  final String image;
  final String price;

  const _PromoItem({
    required this.title,
    required this.subtitle,
    required this.image,
    required this.price,
  });
}
