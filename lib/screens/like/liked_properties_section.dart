import 'package:flutter/material.dart';

import '../../models/property_model.dart';
import '../../services/liked_properties_store.dart';
import '../../services/property_service.dart';

class LikedPropertiesSection extends StatelessWidget {
  const LikedPropertiesSection({
    super.key,
    required this.propertyService,
    required this.onOpenPropertyDetail,
  });

  final PropertyService propertyService;
  final ValueChanged<PropertyModel> onOpenPropertyDetail;

  @override
  Widget build(BuildContext context) {
    final likedPropertiesStore = LikedPropertiesStore.instance;

    return ValueListenableBuilder<int>(
      valueListenable: likedPropertiesStore.listenable,
      builder: (context, _, __) {
        final likedProperties = likedPropertiesStore.likedProperties;
        final totalLiked = likedProperties.length;

        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _RoundIconButton(
                    icon: Icons.arrow_back_rounded,
                    backgroundColor: Colors.white,
                    iconColor: const Color(0xFF1F1A15),
                    onTap: () => Navigator.maybePop(context),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Suka',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFF1F1A15),
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Properti favorit yang tersimpan di detail',
                          style: TextStyle(
                            color: Color(0xFF6A5948),
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF1DD),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      '$totalLiked item',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF8C4E1F),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (likedProperties.isEmpty)
                _LikedEmptyState()
              else ...[
                _RecentLikedCard(
                  property: likedProperties.first,
                  propertyService: propertyService,
                  onTap: () => onOpenPropertyDetail(likedProperties.first),
                  onUnlike: () =>
                      likedPropertiesStore.toggle(likedProperties.first),
                ),
                const SizedBox(height: 18),
                const Text(
                  'History',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF1F1A15),
                  ),
                ),
                const SizedBox(height: 10),
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: likedProperties.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final property = likedProperties[index];
                    return _LikedHistoryTile(
                      property: property,
                      propertyService: propertyService,
                      onTap: () => onOpenPropertyDetail(property),
                      onUnlike: () => likedPropertiesStore.toggle(property),
                    );
                  },
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _LikedEmptyState extends StatelessWidget {
  const _LikedEmptyState();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(18, 22, 18, 18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFE7D9C8)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0F8C4E1F),
            blurRadius: 18,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: const Color(0xFFFFF3E1),
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Icon(
              Icons.favorite_border_rounded,
              size: 28,
              color: Color(0xFF8C4E1F),
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Belum ada properti disukai',
            style: TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 18,
              color: Color(0xFF1F1A15),
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Tekan ikon Suka di detail properti untuk menambahkannya ke halaman ini.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13.5,
              color: Color(0xFF6A5948),
              fontWeight: FontWeight.w600,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }
}

class _RecentLikedCard extends StatelessWidget {
  const _RecentLikedCard({
    required this.property,
    required this.propertyService,
    required this.onTap,
    required this.onUnlike,
  });

  final PropertyModel property;
  final PropertyService propertyService;
  final VoidCallback onTap;
  final VoidCallback onUnlike;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        color: Colors.white,
        border: Border.all(color: const Color(0xFFE7D9C8)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0F8C4E1F),
            blurRadius: 18,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
            child: Image.network(
              property.imageUrl.isNotEmpty
                  ? property.imageUrl
                  : property.thumbnailUrl,
              width: double.infinity,
              height: 140,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                width: double.infinity,
                height: 140,
                color: const Color(0xFFEEDFCF),
                child: const Icon(Icons.image_not_supported_rounded, size: 30),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Recent Liked',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF8C4E1F),
                        ),
                      ),
                    ),
                    _PropertyBadge(label: property.category),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  property.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF1F1A15),
                    height: 1.1,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  property.location,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF6A5948),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        _buildPropertySpecs(property),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Color(0xFF9A7A56),
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Text(
                      propertyService.formatPrice(property.price),
                      style: const TextStyle(
                        color: Color(0xFFA76624),
                        fontWeight: FontWeight.w900,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: onTap,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFF8C4E1F),
                          side: const BorderSide(color: Color(0xFFE7D9C8)),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        icon: const Icon(Icons.open_in_new_rounded, size: 18),
                        label: const Text(
                          'Lihat detail',
                          style: TextStyle(fontWeight: FontWeight.w800),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    SizedBox(
                      height: 46,
                      child: FilledButton.tonalIcon(
                        onPressed: onUnlike,
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFFF3E0CC),
                          foregroundColor: const Color(0xFF8C4E1F),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                        ),
                        icon: const Icon(Icons.favorite_rounded, size: 18),
                        label: const Text(
                          'Hapus',
                          style: TextStyle(fontWeight: FontWeight.w800),
                        ),
                      ),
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

  String _buildPropertySpecs(PropertyModel property) {
    final specs = <String>[];

    if (property.bedrooms != null) {
      specs.add('${property.bedrooms} KT');
    }
    if (property.bathrooms != null) {
      specs.add('${property.bathrooms} KM');
    }
    if (property.buildingArea != null) {
      specs.add('${property.buildingArea} m²');
    }

    if (specs.isEmpty) {
      return property.address.isNotEmpty ? property.address : property.category;
    }

    return specs.join(' • ');
  }
}

class _LikedHistoryTile extends StatelessWidget {
  const _LikedHistoryTile({
    required this.property,
    required this.propertyService,
    required this.onTap,
    required this.onUnlike,
  });

  final PropertyModel property;
  final PropertyService propertyService;
  final VoidCallback onTap;
  final VoidCallback onUnlike;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFE7D9C8)),
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Image.network(
                  property.thumbnailUrl,
                  width: 58,
                  height: 58,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    width: 58,
                    height: 58,
                    color: const Color(0xFFEEDFCF),
                    child: const Icon(
                      Icons.image_not_supported_rounded,
                      size: 20,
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
                      property.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 14.5,
                        color: Color(0xFF1F1A15),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      property.location,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFF746353),
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      propertyService.formatPrice(property.price),
                      style: const TextStyle(
                        color: Color(0xFFA76624),
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                width: 34,
                height: 34,
                child: ElevatedButton(
                  onPressed: onUnlike,
                  style: ElevatedButton.styleFrom(
                    padding: EdgeInsets.zero,
                    backgroundColor: const Color(0xFFF3E0CC),
                    foregroundColor: const Color(0xFF8C4E1F),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    elevation: 0,
                  ),
                  child: const Icon(Icons.favorite_rounded, size: 18),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PropertyBadge extends StatelessWidget {
  const _PropertyBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    if (label.trim().isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF1DD),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w800,
          color: Color(0xFF8C4E1F),
        ),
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
          width: 42,
          height: 42,
          child: Icon(icon, color: iconColor, size: 20),
        ),
      ),
    );
  }
}
