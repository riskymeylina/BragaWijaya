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

  void _openPropertyDetail(PropertyModel property) {
    Navigator.pushNamed(context, '/property-detail', arguments: property.id);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF6EC),
      appBar: AppBar(
        title: const Text('Promo Properti Saat Ini'),
        backgroundColor: const Color(0xFFFFEFD8),
        foregroundColor: const Color(0xFF6E3F16),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage != null
              ? _PromoStateMessage(message: _errorMessage!, onPressed: _loadProperties)
              : _properties.isEmpty
                  ? _PromoStateMessage(message: 'Belum ada properti tersedia', onPressed: _loadProperties)
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(14, 12, 14, 18),
                      itemCount: _properties.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final property = _properties[index];
                        return _PromoListCard(
                          property: property,
                          propertyService: _propertyService,
                          onTap: () => _openPropertyDetail(property),
                        );
                      },
                    ),
    );
  }
}

class _PromoListCard extends StatelessWidget {
  final PropertyModel property;
  final PropertyService propertyService;
  final VoidCallback onTap;

  const _PromoListCard({
    required this.property,
    required this.propertyService,
    required this.onTap,
  });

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
            child: Image.network(
              property.thumbnailUrl,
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
                  property.promoBadge?.isNotEmpty == true ? property.promoBadge! : property.title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF3A2B1F),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${property.title} - ${property.location}',
                  style: const TextStyle(fontSize: 13.5, color: Color(0xFF6D5540)),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.local_offer_rounded, size: 18, color: Color(0xFF8E4E16)),
                    const SizedBox(width: 6),
                    Text(
                      'Mulai ${propertyService.formatPrice(property.price)}',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF8E4E16),
                      ),
                    ),
                    const Spacer(),
                    TextButton(
                      onPressed: onTap,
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
              child: const Text('Muat Ulang'),
            ),
          ],
        ),
      ),
    );
  }
}
