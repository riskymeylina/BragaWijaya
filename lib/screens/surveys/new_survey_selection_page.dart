import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../models/purchase_order_model.dart';
import '../../services/purchase_service.dart';

class NewSurveySelectionPage extends StatefulWidget {
  const NewSurveySelectionPage({super.key});

  @override
  State<NewSurveySelectionPage> createState() => _NewSurveySelectionPageState();
}

class _NewSurveySelectionPageState extends State<NewSurveySelectionPage> {
  final PurchaseService _purchaseService = PurchaseService();

  bool _isLoading = true;
  String? _errorMessage;
  List<PurchaseOrderModel> _eligiblePurchases = [];

  @override
  void initState() {
    super.initState();
    _loadEligiblePurchases();
  }

  Future<void> _loadEligiblePurchases() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final response = await _purchaseService.getMyOrders();
    if (!mounted) return;

    if (response.statusCode < 200 || response.statusCode >= 300) {
      setState(() {
        _errorMessage = _purchaseService.parseMessage(response.body);
        _isLoading = false;
      });
      return;
    }

    final allOrders = _purchaseService.parseOrders(response.body);
    // Filter for confirmed purchases only (eligible for survey)
    final eligible = allOrders.where((p) => p.isConfirmed).toList();

    setState(() {
      _eligiblePurchases = eligible;
      _isLoading = false;
    });
  }

  void _selectPurchase(PurchaseOrderModel purchase) {
    Navigator.pushNamed(
      context,
      '/survey-form',
      arguments: {
        'propertyId': purchase.propertyId,
        'propertyTitle': purchase.propertyTitle,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF7ED),
      appBar: AppBar(
        title: const Text('Pilih Properti untuk Survei'),
        backgroundColor: const Color(0xFFFFF7ED),
        elevation: 0,
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 48, color: Color(0xFF8F4E1E)),
              const SizedBox(height: 16),
              Text(
                'Gagal memuat data',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              Text(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Color(0xFF6D5540)),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: _loadEligiblePurchases,
                child: const Text('Coba Lagi'),
              ),
            ],
          ),
        ),
      );
    }

    if (_eligiblePurchases.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.home_work_outlined, size: 56, color: Colors.grey.shade400),
              const SizedBox(height: 16),
              Text(
                'Belum ada properti',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              const Text(
                'Survei hanya tersedia untuk properti yang sudah dibeli dan transaksi dikonfirmasi.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Color(0xFF6D5540)),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _eligiblePurchases.length,
      itemBuilder: (context, index) {
        final purchase = _eligiblePurchases[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: _PurchaseCard(
            purchase: purchase,
            onTap: () => _selectPurchase(purchase),
          ),
        );
      },
    );
  }
}

class _PurchaseCard extends StatelessWidget {
  final PurchaseOrderModel purchase;
  final VoidCallback onTap;

  const _PurchaseCard({
    required this.purchase,
    required this.onTap,
  });

  String _formatPrice(double price) {
    return NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ').format(price);
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.06),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              // Thumbnail
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: purchase.propertyThumbnailUrl != null
                    ? Image.network(
                        purchase.propertyThumbnailUrl!,
                        width: 100,
                        height: 100,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          width: 100,
                          height: 100,
                          color: const Color(0xFFFFF7ED),
                          child: const Icon(Icons.image_not_supported),
                        ),
                      )
                    : Container(
                        width: 100,
                        height: 100,
                        color: const Color(0xFFFFF7ED),
                        child: const Icon(Icons.apartment_rounded),
                      ),
              ),
              const SizedBox(width: 12),
              // Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      purchase.propertyTitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF33241A),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      purchase.propertyLocation,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF6D5540),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _formatPrice(purchase.propertyPrice),
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF8F4E1E),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE8F5E9),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        'Transaksi Dikonfirmasi',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF2E7D32),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                Icons.chevron_right_rounded,
                color: Colors.grey.shade400,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
