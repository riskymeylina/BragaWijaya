import 'package:flutter/material.dart';
import 'dart:convert';

import '../../models/property_model.dart';
import '../../services/like_service.dart';
import '../../services/property_service.dart';

class LikedPropertiesSection extends StatefulWidget {
  const LikedPropertiesSection({
    super.key,
    required this.propertyService,
    required this.onOpenPropertyDetail,
    this.onClose,
  });

  final PropertyService propertyService;
  final ValueChanged<PropertyModel> onOpenPropertyDetail;
  final VoidCallback? onClose;

  @override
  State<LikedPropertiesSection> createState() => _LikedPropertiesSectionState();
}

class _LikedPropertiesSectionState extends State<LikedPropertiesSection> {
  final LikeService _likeService = LikeService();

  List<PropertyModel> _likedProperties = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadLikedProperties();
  }

  Future<void> _loadLikedProperties() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final response = await _likeService.getLikedProperties();

      if (!mounted) return;

      if (response.statusCode >= 200 && response.statusCode < 300) {
        try {
          final decoded = jsonDecode(response.body);
          final properties = decoded['properties'] as List? ?? [];

          final likedProps = properties
              .whereType<Map<String, dynamic>>()
              .map((p) => PropertyModel.fromJson(p))
              .toList();

          setState(() {
            _likedProperties = likedProps;
            _isLoading = false;
          });
        } catch (_) {
          setState(() {
            _errorMessage = 'Gagal memproses data favorit';
            _isLoading = false;
          });
        }
      } else {
        setState(() {
          _errorMessage = 'Gagal memuat favorit';
          _isLoading = false;
        });
      }
    } catch (_) {
      setState(() {
        _errorMessage = 'Gagal terhubung ke server';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final totalLiked = _likedProperties.length;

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
                onTap: () {
                  if (widget.onClose != null) {
                    widget.onClose!();
                    return;
                  }
                  Navigator.maybePop(context);
                },
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Suka',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF33241A),
                      ),
                    ),
                    Text(
                      '$totalLiked Properti',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF8E7560),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (_isLoading)
            const SizedBox(
              height: 200,
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_errorMessage != null)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  Text(
                    _errorMessage!,
                    style: TextStyle(color: Colors.red.shade700),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: _loadLikedProperties,
                    child: const Text('Coba Lagi'),
                  ),
                ],
              ),
            )
          else if (_likedProperties.isEmpty)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 16),
              child: Center(
                child: Column(
                  children: [
                    Icon(
                      Icons.favorite_border_rounded,
                      size: 48,
                      color: Colors.grey.shade300,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Belum ada properti favorit',
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            Column(
              children: _likedProperties
                  .map(
                    (property) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _PropertyCard(
                        property: property,
                        onTap: () => widget.onOpenPropertyDetail(property),
                      ),
                    ),
                  )
                  .toList(),
            ),
        ],
      ),
    );
  }
}

class _PropertyCard extends StatelessWidget {
  const _PropertyCard({
    required this.property,
    required this.onTap,
  });

  final PropertyModel property;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 12,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 140,
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(16),
                  topRight: Radius.circular(16),
                ),
                color: Colors.grey.shade200,
              ),
              child: property.thumbnailUrl.isNotEmpty
                  ? Image.network(
                      property.thumbnailUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Icon(
                        Icons.home_work_rounded,
                        size: 48,
                        color: Colors.grey.shade400,
                      ),
                    )
                  : Icon(
                      Icons.home_work_rounded,
                      size: 48,
                      color: Colors.grey.shade400,
                    ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    property.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF33241A),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    property.location,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF8E7560),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Rp ${property.price.toStringAsFixed(0)}',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF1E2B5B),
                    ),
                  ),
                ],
              ),
            ),
          ],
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
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: SizedBox(
          width: 40,
          height: 40,
          child: Icon(icon, color: iconColor, size: 20),
        ),
      ),
    );
  }
}
