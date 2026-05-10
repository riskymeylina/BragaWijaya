import 'package:flutter/material.dart';

import '../../models/property_model.dart';
import '../../services/property_service.dart';

class MarketingPropertyAvailabilityPage extends StatefulWidget {
  const MarketingPropertyAvailabilityPage({super.key});

  @override
  State<MarketingPropertyAvailabilityPage> createState() =>
      _MarketingPropertyAvailabilityPageState();
}

class _MarketingPropertyAvailabilityPageState
    extends State<MarketingPropertyAvailabilityPage> {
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
    if (!mounted) return;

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF7ED),
      appBar: AppBar(
        title: const Text('Konfirmasi Ketersediaan'),
        backgroundColor: const Color(0xFFFFF7ED),
      ),
      body: RefreshIndicator(onRefresh: _loadProperties, child: _buildBody()),
    );
  }

  Widget _buildBody() {
    if (_isLoading) return const Center(child: CircularProgressIndicator());
    if (_errorMessage != null) {
      return _AvailabilityState(
        title: 'Gagal memuat properti',
        message: _errorMessage!,
        onRetry: _loadProperties,
      );
    }
    if (_properties.isEmpty) {
      return const _AvailabilityState(
        title: 'Belum ada properti tersedia',
        message: 'Data properti aktif akan muncul di sini.',
      );
    }

    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      itemCount: _properties.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final property = _properties[index];
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFE9D7BF)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      property.title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const Chip(
                    label: Text('Tersedia'),
                    visualDensity: VisualDensity.compact,
                    backgroundColor: Color(0xFFDFF7E6),
                    side: BorderSide.none,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                property.location,
                style: const TextStyle(color: Color(0xFF7A6552)),
              ),
              const SizedBox(height: 12),
              Text(property.shortDescription),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () => Navigator.pushNamed(
                  context,
                  '/property-detail',
                  arguments: property.id,
                ),
                icon: const Icon(Icons.visibility_rounded),
                label: const Text('Lihat Detail'),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _AvailabilityState extends StatelessWidget {
  final String title;
  final String message;
  final VoidCallback? onRetry;

  const _AvailabilityState({
    required this.title,
    required this.message,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(24),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFE9D7BF)),
          ),
          child: Column(
            children: [
              const Icon(
                Icons.home_work_rounded,
                size: 46,
                color: Color(0xFF8F4E1E),
              ),
              const SizedBox(height: 12),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              Text(message, textAlign: TextAlign.center),
              if (onRetry != null) ...[
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: onRetry,
                  child: const Text('Coba lagi'),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
