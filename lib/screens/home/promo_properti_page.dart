import 'package:flutter/material.dart';

import '../../models/property_model.dart';
import '../../services/property_service.dart';

class PromoPropertiPage extends StatefulWidget {
  const PromoPropertiPage({super.key});

  @override
  State<PromoPropertiPage> createState() => _PromoPropertiPageState();
}

class _PromoPropertiPageState extends State<PromoPropertiPage> {
  final PropertyService _propertyService = PropertyService();

  bool _isLoading = true;
  String? _errorMessage;
  List<PropertyModel> _properties = const [];

  @override
  void initState() {
    super.initState();
    _loadProperties();
  }

  Future<void> _loadProperties() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final response = await _propertyService.getProperties();
    if (response.statusCode < 200 || response.statusCode >= 300) {
      setState(() {
        _errorMessage = _propertyService.parseMessage(response.body);
        _isLoading = false;
      });
      return;
    }

    setState(() {
      _properties = _propertyService.parseProperties(response.body);
      _isLoading = false;
    });
  }

  List<PropertyModel> get _orderedProperties {
    final featured = _properties
        .where((property) => property.isFeatured)
        .toList();
    final others = _properties
        .where((property) => !property.isFeatured)
        .toList();
    return [...featured, ...others];
  }

  PropertyModel? get _heroProperty {
    if (_orderedProperties.isEmpty) {
      return null;
    }
    return _orderedProperties.first;
  }

  List<PropertyModel> get _galleryProperties {
    if (_orderedProperties.length <= 1) {
      return const [];
    }
    return _orderedProperties.sublist(1);
  }

  void _openPropertyDetail(PropertyModel property) {
    Navigator.pushNamed(context, '/property-detail', arguments: property.id);
  }

  @override
  Widget build(BuildContext context) {
    final heroProperty = _heroProperty;

    return Scaffold(
      backgroundColor: const Color(0xFFF3E8DA),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFF8E4E16)),
            )
          : _errorMessage != null
          ? _PromoStateMessage(
              message: _errorMessage!,
              onPressed: _loadProperties,
            )
          : heroProperty == null
          ? _PromoStateMessage(
              message: 'Belum ada properti promo tersedia',
              onPressed: _loadProperties,
            )
          : SafeArea(
              child: RefreshIndicator(
                onRefresh: _loadProperties,
                color: const Color(0xFF8E4E16),
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _PromoHeroSection(
                        property: heroProperty,
                        totalCount: _orderedProperties.length,
                        onBack: () => Navigator.of(context).maybePop(),
                      ),
                      Transform.translate(
                        offset: const Offset(0, -16),
                        child: Container(
                          width: double.infinity,
                          decoration: const BoxDecoration(
                            color: Color(0xFFFFFBF6),
                            borderRadius: BorderRadius.vertical(
                              top: Radius.circular(30),
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Color(0x22000000),
                                blurRadius: 24,
                                offset: Offset(0, -6),
                              ),
                            ],
                          ),
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(18, 22, 18, 24),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _PromoTitleBlock(
                                  property: heroProperty,
                                  propertyService: _propertyService,
                                  onOpenDetail: () =>
                                      _openPropertyDetail(heroProperty),
                                ),
                                const SizedBox(height: 18),
                                const _PromoSectionHeader(
                                  title: 'Fasilitas',
                                  subtitle:
                                      'Sorotan cepat untuk unit promo ini',
                                ),
                                const SizedBox(height: 12),
                                Row(
                                  children: [
                                    Expanded(
                                      child: _PromoFacilityTile(
                                        icon: Icons.bed_rounded,
                                        label: 'Kamar',
                                        value: _formatCount(
                                          heroProperty.bedrooms,
                                          fallback: '0',
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: _PromoFacilityTile(
                                        icon: Icons.bathroom_rounded,
                                        label: 'Kamar mandi',
                                        value: _formatCount(
                                          heroProperty.bathrooms,
                                          fallback: '0',
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: _PromoFacilityTile(
                                        icon: Icons.square_foot_rounded,
                                        label: 'Bangunan',
                                        value: _formatArea(
                                          heroProperty.buildingArea,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 16),
                                _PromoOverviewCard(
                                  property: heroProperty,
                                  propertyService: _propertyService,
                                ),
                                const SizedBox(height: 22),
                                const _PromoSectionHeader(
                                  title: 'Promo lainnya',
                                  subtitle:
                                      'Pilihan properti serupa di katalog',
                                ),
                                const SizedBox(height: 12),
                                if (_galleryProperties.isEmpty)
                                  _PromoEmptyGallery(onRetry: _loadProperties)
                                else
                                  GridView.builder(
                                    itemCount: _galleryProperties.length,
                                    shrinkWrap: true,
                                    physics:
                                        const NeverScrollableScrollPhysics(),
                                    gridDelegate:
                                        const SliverGridDelegateWithFixedCrossAxisCount(
                                          crossAxisCount: 2,
                                          mainAxisSpacing: 12,
                                          crossAxisSpacing: 12,
                                          childAspectRatio: 0.82,
                                        ),
                                    itemBuilder: (context, index) {
                                      final property =
                                          _galleryProperties[index];
                                      return _PromoGalleryCard(
                                        property: property,
                                        propertyService: _propertyService,
                                        onTap: () =>
                                            _openPropertyDetail(property),
                                      );
                                    },
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }

  String _formatCount(int? value, {required String fallback}) {
    return value == null || value <= 0 ? fallback : value.toString();
  }

  String _formatArea(int? value) {
    if (value == null || value <= 0) {
      return '-';
    }
    return '${value} m²';
  }
}

class _PromoHeroSection extends StatelessWidget {
  const _PromoHeroSection({
    required this.property,
    required this.totalCount,
    required this.onBack,
  });

  final PropertyModel property;
  final int totalCount;
  final VoidCallback onBack;

  String get _displayImageUrl {
    if (property.gallery.isNotEmpty &&
        property.gallery.first.imageUrl.isNotEmpty) {
      return property.gallery.first.imageUrl;
    }
    return property.thumbnailUrl;
  }

  String get _heroSubtitle {
    final pieces = <String>[
      if (property.promoBadge?.isNotEmpty == true) property.promoBadge!,
      property.location,
      property.category,
      property.statusLabel,
    ];
    return pieces.join(' • ');
  }

  @override
  Widget build(BuildContext context) {
    final heroHeight = (MediaQuery.of(context).size.height * 0.5)
        .clamp(360.0, 460.0)
        .toDouble();

    return SizedBox(
      height: heroHeight,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.network(
            _displayImageUrl,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => Container(
              color: const Color(0xFFF0DCC0),
              child: const Center(
                child: Icon(
                  Icons.image_not_supported_rounded,
                  color: Color(0xFF8E4E16),
                  size: 42,
                ),
              ),
            ),
          ),
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withValues(alpha: 0.20),
                  Colors.black.withValues(alpha: 0.20),
                  Colors.black.withValues(alpha: 0.72),
                ],
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 54),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      _roundActionButton(
                        icon: Icons.arrow_back_rounded,
                        onTap: onBack,
                      ),
                      const Spacer(),
                      _InfoPill(label: '$totalCount Promo'),
                    ],
                  ),
                  const Spacer(),
                  _InfoPill(
                    label: property.category.toUpperCase(),
                    filled: true,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    property.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                      height: 1.03,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _heroSubtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.88),
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _roundActionButton({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.black.withValues(alpha: 0.34),
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: 42,
          height: 42,
          child: Icon(icon, color: Colors.white, size: 21),
        ),
      ),
    );
  }
}

class _PromoTitleBlock extends StatelessWidget {
  const _PromoTitleBlock({
    required this.property,
    required this.propertyService,
    required this.onOpenDetail,
  });

  final PropertyModel property;
  final PropertyService propertyService;
  final VoidCallback onOpenDetail;

  @override
  Widget build(BuildContext context) {
    final details = <String>[
      property.location,
      if (property.bedrooms != null) '${property.bedrooms} KT',
      if (property.bathrooms != null) '${property.bathrooms} KM',
      if (property.buildingArea != null) '${property.buildingArea} m²',
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          property.title,
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w900,
            color: Color(0xFF2F2318),
            height: 1.1,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          property.shortDescription.isNotEmpty
              ? property.shortDescription
              : property.description,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 13.5,
            height: 1.45,
            color: Color(0xFF6B5744),
          ),
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _InfoPill(
              label: propertyService.formatPrice(property.price),
              filled: true,
            ),
            for (final detail in details.take(3)) _InfoPill(label: detail),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _QuickFeatureCard(
                icon: Icons.verified_rounded,
                title: 'Status',
                value: property.statusLabel,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _QuickFeatureCard(
                icon: Icons.place_rounded,
                title: 'Lokasi',
                value: property.location,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Align(
          alignment: Alignment.centerRight,
          child: ElevatedButton.icon(
            onPressed: onOpenDetail,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFF2B04B),
              foregroundColor: Colors.white,
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            icon: const Icon(Icons.visibility_rounded, size: 18),
            label: const Text(
              'Lihat Detail',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
        ),
      ],
    );
  }
}

class _PromoOverviewCard extends StatelessWidget {
  const _PromoOverviewCard({
    required this.property,
    required this.propertyService,
  });

  final PropertyModel property;
  final PropertyService propertyService;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF8EFE4),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFE8D1B4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Overview',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                    color: Colors.brown.shade900,
                  ),
                ),
              ),
              _InfoPill(
                label: property.isFeatured ? 'Featured' : 'Promo',
                filled: true,
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _QuickFeatureCard(
                  icon: Icons.sell_rounded,
                  title: 'Harga',
                  value: propertyService.formatPrice(property.price),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _QuickFeatureCard(
                  icon: Icons.category_rounded,
                  title: 'Kategori',
                  value: property.category,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _QuickFeatureCard(
                  icon: Icons.terrain_rounded,
                  title: 'Tanah',
                  value: property.landArea == null || property.landArea! <= 0
                      ? '-'
                      : '${property.landArea} m²',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _QuickFeatureCard(
                  icon: Icons.campaign_rounded,
                  title: 'Promo',
                  value: property.promoBadge?.isNotEmpty == true
                      ? property.promoBadge!
                      : 'Aktif',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PromoFacilityTile extends StatelessWidget {
  const _PromoFacilityTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE7D4BD)),
      ),
      child: Column(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: const Color(0xFFFFE8CC),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: const Color(0xFF8E4E16), size: 19),
          ),
          const SizedBox(height: 10),
          Text(
            value,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w900,
              color: Color(0xFF2E2117),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: Color(0xFF8A715A),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickFeatureCard extends StatelessWidget {
  const _QuickFeatureCard({
    required this.icon,
    required this.title,
    required this.value,
  });

  final IconData icon;
  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: const Color(0xFFF3E0C7),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(icon, color: const Color(0xFF8E4E16), size: 18),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF8B7158),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13.2,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF2E2218),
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

class _InfoPill extends StatelessWidget {
  const _InfoPill({required this.label, this.filled = false});

  final String label;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: filled
            ? Colors.white.withValues(alpha: 0.16)
            : const Color(0xFFF4E3CC),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: filled
              ? Colors.white.withValues(alpha: 0.24)
              : const Color(0xFFE0C6A5),
        ),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w800,
          color: filled ? Colors.white : const Color(0xFF7D4A1D),
        ),
      ),
    );
  }
}

class _PromoSectionHeader extends StatelessWidget {
  const _PromoSectionHeader({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w900,
            color: Color(0xFF2F2318),
          ),
        ),
        const SizedBox(height: 3),
        Text(
          subtitle,
          style: const TextStyle(
            fontSize: 12.8,
            color: Color(0xFF7A6653),
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _PromoGalleryCard extends StatelessWidget {
  const _PromoGalleryCard({
    required this.property,
    required this.propertyService,
    required this.onTap,
  });

  final PropertyModel property;
  final PropertyService propertyService;
  final VoidCallback onTap;

  String get _displayImageUrl {
    if (property.gallery.isNotEmpty &&
        property.gallery.first.imageUrl.isNotEmpty) {
      return property.gallery.first.imageUrl;
    }
    return property.thumbnailUrl;
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: const [
              BoxShadow(
                color: Color(0x12000000),
                blurRadius: 16,
                offset: Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(20),
                  ),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.network(
                        _displayImageUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          color: const Color(0xFFF3DDC2),
                          child: const Center(
                            child: Icon(
                              Icons.image_not_supported_rounded,
                              color: Color(0xFF8E4E16),
                            ),
                          ),
                        ),
                      ),
                      Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.bottomCenter,
                            end: Alignment.topCenter,
                            colors: [
                              Colors.black.withValues(alpha: 0.40),
                              Colors.transparent,
                            ],
                          ),
                        ),
                      ),
                      Positioned(
                        left: 10,
                        right: 10,
                        bottom: 10,
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: _InfoPill(
                            label: property.promoBadge?.isNotEmpty == true
                                ? property.promoBadge!
                                : 'Promo',
                            filled: true,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      property.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFF2F2318),
                        fontWeight: FontWeight.w900,
                        fontSize: 14.2,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      property.location,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFF786351),
                        fontWeight: FontWeight.w600,
                        fontSize: 11.8,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Text(
                          propertyService.formatPrice(property.price),
                          style: const TextStyle(
                            color: Color(0xFF8E4E16),
                            fontWeight: FontWeight.w900,
                            fontSize: 12.8,
                          ),
                        ),
                        const Spacer(),
                        const Icon(
                          Icons.arrow_forward_ios_rounded,
                          size: 12,
                          color: Color(0xFFB08963),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PromoEmptyGallery extends StatelessWidget {
  const _PromoEmptyGallery({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFFF8EFE4),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE6CFB4)),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.photo_library_outlined,
            color: Color(0xFF8E4E16),
            size: 30,
          ),
          const SizedBox(height: 8),
          const Text(
            'Belum ada promo lain untuk ditampilkan.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Color(0xFF6B5744),
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          TextButton(onPressed: onRetry, child: const Text('Muat ulang')),
        ],
      ),
    );
  }
}

class _PromoStateMessage extends StatelessWidget {
  const _PromoStateMessage({required this.message, required this.onPressed});

  final String message;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.home_work_rounded,
              size: 48,
              color: Color(0xFF8E4E16),
            ),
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
                backgroundColor: const Color(0xFF8E4E16),
                foregroundColor: Colors.white,
              ),
              child: const Text('Muat Ulang'),
            ),
          ],
        ),
      ),
    );
  }
}
