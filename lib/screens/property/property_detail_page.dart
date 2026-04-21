import 'dart:convert';

import 'package:flutter/material.dart';

import '../../models/property_model.dart';
import '../../services/property_service.dart';

class PropertyDetailPage extends StatefulWidget {
  const PropertyDetailPage({super.key, required this.propertyId});

  final int propertyId;

  @override
  State<PropertyDetailPage> createState() => _PropertyDetailPageState();
}

class _PropertyDetailPageState extends State<PropertyDetailPage> {
  final PropertyService _propertyService = PropertyService();

  PropertyModel? _property;
  String? _errorMessage;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadPropertyDetail();
  }

  Future<void> _loadPropertyDetail() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final response = await _propertyService.getPropertyDetail(widget.propertyId);
      if (response.statusCode < 200 || response.statusCode >= 300) {
        final decoded = jsonDecode(response.body) as Map<String, dynamic>;
        setState(() {
          _errorMessage = (decoded['message'] ?? 'Gagal memuat detail properti').toString();
          _isLoading = false;
        });
        return;
      }

      final property = _propertyService.parsePropertyDetail(response.body);
      setState(() {
        _property = property;
        _isLoading = false;
      });
    } catch (_) {
      setState(() {
        _errorMessage = 'Gagal memuat detail properti';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF6EC),
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _errorMessage != null
                ? _PropertyStateMessage(
                    message: _errorMessage!,
                    buttonLabel: 'Coba Lagi',
                    onPressed: _loadPropertyDetail,
                  )
                : _property == null
                    ? _PropertyStateMessage(
                        message: 'Properti tidak ditemukan',
                        buttonLabel: 'Kembali',
                        onPressed: () => Navigator.pop(context),
                      )
                    : _PropertyDetailContent(
                        property: _property!,
                        propertyService: _propertyService,
                      ),
      ),
    );
  }
}

class _PropertyDetailContent extends StatelessWidget {
  const _PropertyDetailContent({
    required this.property,
    required this.propertyService,
  });

  final PropertyModel property;
  final PropertyService propertyService;

  List<_GalleryItem> get _galleryItems {
    final bedrooms = property.bedrooms ?? 0;
    final bathrooms = property.bathrooms ?? 0;
    final buildingArea = property.buildingArea ?? 0;
    final galleryItems = <_GalleryItem>[];

    if (property.imageUrl.isNotEmpty) {
      galleryItems.add(
        _GalleryItem(
          source: property.imageUrl,
          title: 'Fasad Utama',
          subtitle: 'Tampilan depan properti',
          details: [
            'Estetika bangunan',
            'Area: ${buildingArea > 0 ? '$buildingArea m²' : 'Tidak tersedia'}',
          ],
        ),
      );
    }

    if (property.thumbnailUrl.isNotEmpty) {
      galleryItems.add(
        _GalleryItem(
          source: property.thumbnailUrl,
          title: 'Thumbnail Properti',
          subtitle: 'Gambar ringkas listing',
          details: [
            'Preview cepat listing',
            'Cocok untuk detail promosi',
          ],
        ),
      );
    }

    galleryItems.addAll([
      _GalleryItem(
        source: 'assets/images/1.jpg',
        title: 'Kamar Tidur',
        subtitle: 'Area istirahat utama',
        details: [
          '$bedrooms Bedroom',
          'Ruang lebih nyaman untuk penghuni',
        ],
      ),
      _GalleryItem(
        source: 'assets/images/2.jpg',
        title: 'Kamar Mandi',
        subtitle: 'Fasilitas sanitasi',
        details: [
          '$bathrooms Bathroom',
          'Area bersih dan fungsional',
        ],
      ),
    ]);

    return galleryItems;
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 100),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.only(
                      bottomLeft: Radius.circular(28),
                      bottomRight: Radius.circular(28),
                    ),
                    child: Image.network(
                      property.imageUrl,
                      width: double.infinity,
                      height: 340,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        width: double.infinity,
                        height: 340,
                        color: const Color(0xFFEADCCB),
                        child: const Icon(Icons.image_not_supported_rounded, size: 48),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 16,
                    left: 16,
                    child: _CircleButton(
                      icon: Icons.arrow_back_ios_new_rounded,
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                ],
              ),
              Transform.translate(
                offset: const Offset(0, -24),
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  padding: const EdgeInsets.fromLTRB(18, 18, 18, 22),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(26),
                    boxShadow: const [
                      BoxShadow(color: Color(0x1F000000), blurRadius: 14, offset: Offset(0, 4)),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if ((property.promoBadge ?? '').isNotEmpty) ...[
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFFFE9C8),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      property.promoBadge!,
                                      style: const TextStyle(
                                        color: Color(0xFF8E4E16),
                                        fontWeight: FontWeight.w800,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                ],
                                Text(
                                  property.title,
                                  style: const TextStyle(
                                    fontSize: 28,
                                    fontWeight: FontWeight.w800,
                                    color: Color(0xFF33241A),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    const Icon(Icons.place_rounded, size: 16, color: Color(0xFF6D5540)),
                                    const SizedBox(width: 4),
                                    Expanded(
                                      child: Text(
                                        property.location,
                                        style: const TextStyle(
                                          fontSize: 14,
                                          color: Color(0xFF6D5540),
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 16),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                            decoration: BoxDecoration(
                              color: const Color(0xFF1E2B5B),
                              borderRadius: BorderRadius.circular(18),
                            ),
                            child: Column(
                              children: [
                                Text(
                                  propertyService.formatPrice(property.price),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 22,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                                const Text(
                                  '/Night',
                                  style: TextStyle(
                                    color: Color(0xFFE6E8F8),
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        'Overview',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF33241A),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        property.description,
                        style: const TextStyle(
                          fontSize: 14.5,
                          color: Color(0xFF6D5540),
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        'Amenities',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF33241A),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 14,
                        runSpacing: 14,
                        children: [
                          _AmenityItem(icon: Icons.king_bed_rounded, label: '${property.bedrooms ?? 0} Kamar'),
                          _AmenityItem(icon: Icons.bathtub_rounded, label: '${property.bathrooms ?? 0} K. Mandi'),
                          _AmenityItem(icon: Icons.square_foot_rounded, label: '${property.buildingArea ?? 0} m² Bangunan'),
                          _AmenityItem(icon: Icons.crop_square_rounded, label: '${property.landArea ?? 0} m² Tanah'),
                        ],
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        'Alamat',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF33241A),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        property.address,
                        style: const TextStyle(
                          fontSize: 14.5,
                          color: Color(0xFF6D5540),
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        'Gallery',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF33241A),
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        height: 88,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          physics: const BouncingScrollPhysics(),
                          itemCount: _galleryItems.length,
                          separatorBuilder: (_, __) => const SizedBox(width: 12),
                          itemBuilder: (context, index) {
                            final galleryItem = _galleryItems[index];

                            return _GalleryThumbnail(
                              item: galleryItem,
                              onTap: () => _showGalleryPreview(context, galleryItem),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        Positioned(
          left: 16,
          right: 16,
          bottom: 16,
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: const [
                    BoxShadow(color: Color(0x1A000000), blurRadius: 12, offset: Offset(0, 3)),
                  ],
                ),
                child: const Icon(Icons.favorite_border_rounded, color: Color(0xFF1E2B5B)),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: SizedBox(
                  height: 56,
                  child: ElevatedButton(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Fitur booking akan ditambahkan berikutnya.')),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1E2B5B),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                    ),
                    child: const Text(
                      'Book Now',
                      style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _showGalleryPreview(BuildContext context, _GalleryItem item) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(28),
                boxShadow: const [
                  BoxShadow(color: Color(0x22000000), blurRadius: 24, offset: Offset(0, 12)),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(28),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Stack(
                        children: [
                          SizedBox(
                            width: double.infinity,
                            height: 320,
                            child: item.isAsset
                                ? Image.asset(
                                    item.source,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) => _GalleryImageFallback(
                                      title: item.title,
                                    ),
                                  )
                                : Image.network(
                                    item.source,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) => _GalleryImageFallback(
                                      title: item.title,
                                    ),
                                  ),
                          ),
                          Positioned(
                            top: 14,
                            right: 14,
                            child: Material(
                              color: Colors.white,
                              shape: const CircleBorder(),
                              elevation: 3,
                              child: IconButton(
                                onPressed: () => Navigator.pop(sheetContext),
                                icon: const Icon(Icons.close_rounded),
                              ),
                            ),
                          ),
                        ],
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.title,
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF33241A),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              item.subtitle,
                              style: const TextStyle(
                                fontSize: 14,
                                color: Color(0xFF6D5540),
                                height: 1.4,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Wrap(
                              spacing: 10,
                              runSpacing: 10,
                              children: item.details
                                  .map(
                                    (detail) => Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFFFF3D9),
                                        borderRadius: BorderRadius.circular(999),
                                      ),
                                      child: Text(
                                        detail,
                                        style: const TextStyle(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w700,
                                          color: Color(0xFF5A4634),
                                        ),
                                      ),
                                    ),
                                  )
                                  .toList(),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _GalleryItem {
  const _GalleryItem({
    required this.source,
    required this.title,
    required this.subtitle,
    required this.details,
  });

  final String source;
  final String title;
  final String subtitle;
  final List<String> details;

  bool get isAsset => source.startsWith('assets/');
}

class _GalleryThumbnail extends StatelessWidget {
  const _GalleryThumbnail({required this.item, required this.onTap});

  final _GalleryItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: Container(
            width: 88,
            height: 88,
            color: const Color(0xFFEAE5DD),
            child: item.isAsset
                ? Image.asset(
                    item.source,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const Icon(
                      Icons.image_rounded,
                      color: Color(0xFF8B8277),
                    ),
                  )
                : Image.network(
                    item.source,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const Icon(
                      Icons.image_rounded,
                      color: Color(0xFF8B8277),
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}

class _GalleryImageFallback extends StatelessWidget {
  const _GalleryImageFallback({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFEAE5DD),
      alignment: Alignment.center,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.image_not_supported_rounded, color: Color(0xFF8B8277), size: 42),
          const SizedBox(height: 8),
          Text(
            title,
            style: const TextStyle(
              color: Color(0xFF6D5540),
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _CircleButton extends StatelessWidget {
  const _CircleButton({required this.icon, required this.onPressed});

  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      shape: const CircleBorder(),
      elevation: 4,
      child: IconButton(
        onPressed: onPressed,
        icon: Icon(icon, size: 18, color: const Color(0xFF1E2B5B)),
      ),
    );
  }
}

class _AmenityItem extends StatelessWidget {
  const _AmenityItem({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 144,
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: const Color(0xFFFFE9C8),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: const Color(0xFF8E4E16), size: 21),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                color: Color(0xFF574332),
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PropertyStateMessage extends StatelessWidget {
  const _PropertyStateMessage({
    required this.message,
    required this.buttonLabel,
    required this.onPressed,
  });

  final String message;
  final String buttonLabel;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.home_work_rounded, size: 48, color: Color(0xFF8E4E16)),
            const SizedBox(height: 14),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 16,
                color: Color(0xFF574332),
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: onPressed,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1E2B5B),
                foregroundColor: Colors.white,
              ),
              child: Text(buttonLabel),
            ),
          ],
        ),
      ),
    );
  }
}
