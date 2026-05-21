import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../models/purchase_order_model.dart';
import '../../services/purchase_service.dart';
import 'widgets/staff_payment_summary_card.dart';

class MarketingTransactionRecapPage extends StatefulWidget {
  const MarketingTransactionRecapPage({super.key});

  @override
  State<MarketingTransactionRecapPage> createState() =>
      _MarketingTransactionRecapPageState();
}

class _MarketingTransactionRecapPageState
    extends State<MarketingTransactionRecapPage> {
  final PurchaseService _purchaseService = PurchaseService();
  final NumberFormat _priceFormat = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  bool _isLoading = true;
  String? _errorMessage;
  List<PurchaseOrderModel> _orders = const [];

  @override
  void initState() {
    super.initState();
    _loadOrders();
  }

  Future<void> _loadOrders() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final response = await _purchaseService.getAllOrders();
    if (!mounted) return;

    if (response.statusCode < 200 || response.statusCode >= 300) {
      setState(() {
        _errorMessage = _purchaseService.parseMessage(response.body);
        _isLoading = false;
      });
      return;
    }

    setState(() {
      _orders = _purchaseService.parseOrders(response.body);
      _isLoading = false;
    });
  }

  int _count(String status) =>
      _orders.where((order) => order.status == status).length;

  double get _confirmedTotal => _orders
      .where((order) => order.isConfirmed)
      .fold(0, (total, order) => total + order.propertyPrice);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF7ED),
      appBar: AppBar(
        title: const Text('Rekap Data Transaksi'),
        backgroundColor: const Color(0xFFFFF7ED),
      ),
      body: RefreshIndicator(onRefresh: _loadOrders, child: _buildBody()),
    );
  }

  Widget _buildBody() {
    if (_isLoading) return const Center(child: CircularProgressIndicator());
    if (_errorMessage != null) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(24),
        children: [
          _SummaryCard(
            title: 'Gagal memuat rekap',
            value: _errorMessage!,
            icon: Icons.error_outline_rounded,
          ),
          const SizedBox(height: 16),
          FilledButton(onPressed: _loadOrders, child: const Text('Coba lagi')),
        ],
      );
    }

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      children: [
        _SummaryCard(
          title: 'Total Pemesanan',
          value: '${_orders.length} transaksi',
          icon: Icons.shopping_bag_rounded,
        ),
        const SizedBox(height: 12),
        _SummaryCard(
          title: 'Nilai Terkonfirmasi',
          value: _priceFormat.format(_confirmedTotal),
          icon: Icons.payments_rounded,
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            _StatusSummary(
              label: 'Menunggu Bayar',
              count: _count('pending_payment'),
            ),
            _StatusSummary(
              label: 'Bukti Diunggah',
              count: _count('payment_uploaded'),
            ),
            _StatusSummary(label: 'Ditinjau', count: _count('payment_review')),
            _StatusSummary(label: 'Terkonfirmasi', count: _count('confirmed')),
            _StatusSummary(label: 'Ditolak', count: _count('rejected')),
            _StatusSummary(label: 'Dibatalkan', count: _count('cancelled')),
          ],
        ),
        const SizedBox(height: 20),
        const Text(
          'Transaksi Terbaru',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 12),
        if (_orders.isEmpty)
          const _SummaryCard(
            title: 'Belum ada transaksi',
            value: 'Rekap akan muncul setelah ada pemesanan.',
            icon: Icons.inbox_rounded,
          )
        else
          ..._orders
              .take(6)
              .map(
                (order) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _TransactionTile(
                    order: order,
                    price: _priceFormat.format(order.payableAmount),
                  ),
                ),
              ),
      ],
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;

  const _SummaryCard({
    required this.title,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE9D7BF)),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: const Color(0xFFFFE8C7),
            child: Icon(icon, color: const Color(0xFF8F4E1E)),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(color: Color(0xFF7A6552))),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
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

class _StatusSummary extends StatelessWidget {
  final String label;
  final int count;

  const _StatusSummary({required this.label, required this.count});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: MediaQuery.sizeOf(context).width / 2 - 22,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFE9D7BF)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '$count',
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 4),
            Text(label, style: const TextStyle(color: Color(0xFF7A6552))),
          ],
        ),
      ),
    );
  }
}

class _TransactionTile extends StatelessWidget {
  final PurchaseOrderModel order;
  final String price;

  const _TransactionTile({required this.order, required this.price});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE9D7BF)),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: const Color(0xFFFFF0D9),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.receipt_long_rounded,
              color: Color(0xFF8F4E1E),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  order.propertyTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 4),
                Text(
                  order.buyerNameSnapshot,
                  style: const TextStyle(color: Color(0xFF7A6552)),
                ),
                const SizedBox(height: 8),
                StaffStatusBadge(status: order.status),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Text(
            price,
            style: const TextStyle(
              fontWeight: FontWeight.w900,
              color: Color(0xFF1E2A5A),
            ),
          ),
        ],
      ),
    );
  }
}
