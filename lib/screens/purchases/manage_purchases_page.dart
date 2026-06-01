import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';

import '../../models/purchase_order_model.dart';
import '../../services/purchase_service.dart';
import 'widgets/staff_payment_summary_card.dart';

class ManagePurchasesPage extends StatefulWidget {
  const ManagePurchasesPage({super.key});

  @override
  State<ManagePurchasesPage> createState() => _ManagePurchasesPageState();
}

class _ManagePurchasesPageState extends State<ManagePurchasesPage> {
  final PurchaseService _purchaseService = PurchaseService();

  bool _isLoading = true;
  bool _isLocaleReady = false;
  String? _errorMessage;
  List<PurchaseOrderModel> _orders = const [];
  String? _filterStatus;
  DateTime? _filterFrom;
  DateTime? _filterTo;
  int? _filterMonth;
  int? _filterYear;

  static const _statusFilters = <String, String>{
    '': 'Semua',
    'pending_payment': 'Menunggu Pembayaran',
    'payment_uploaded': 'Bukti Diunggah',
    'payment_review': 'Sedang Ditinjau',
    'confirmed': 'Dikonfirmasi',
    'rejected': 'Ditolak',
    'cancelled': 'Dibatalkan',
  };

  @override
  void initState() {
    super.initState();
    _preparePage();
  }

  Future<void> _preparePage() async {
    await initializeDateFormatting('id_ID');
    if (!mounted) return;
    setState(() => _isLocaleReady = true);
    await _loadOrders();
  }

  Future<void> _loadOrders() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final response = await _purchaseService.getAllOrders(
      status: (_filterStatus ?? '').isEmpty ? null : _filterStatus,
      from: _filterFrom,
      to: _filterTo,
      month: _filterMonth,
      year: _filterYear,
    );
    if (!mounted) return;

    if (response.statusCode >= 200 && response.statusCode < 300) {
      setState(() {
        _orders = _purchaseService.parseOrders(response.body);
        _isLoading = false;
      });
      return;
    }

    setState(() {
      _errorMessage = _purchaseService.parseMessage(response.body);
      _isLoading = false;
    });
  }

  String _formatDate(String? value) {
    final raw = value?.trim();
    if (raw == null || raw.isEmpty) return '-';
    try {
      return DateFormat('d MMM y, HH:mm', 'id_ID').format(DateTime.parse(raw));
    } catch (_) {
      return raw;
    }
  }

  String _formatPrice(double price) {
    final formatter = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );
    return formatter.format(price);
  }

  Future<void> _confirmOrder(PurchaseOrderModel order) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Konfirmasi Pemesanan'),
        content: Text(
          'Konfirmasi pemesanan "${order.propertyTitle}" oleh ${order.buyerNameSnapshot}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Konfirmasi'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    final response = await _purchaseService.updateOrderStatus(
      purchaseId: order.id,
      status: 'confirmed',
    );

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(_purchaseService.parseMessage(response.body))),
    );

    if (response.statusCode >= 200 && response.statusCode < 300) {
      _loadOrders();
    }
  }

  Future<void> _rejectOrder(PurchaseOrderModel order) async {
    final reasonController = TextEditingController();
    final reason = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Tolak Pemesanan'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Tolak pemesanan "${order.propertyTitle}" oleh ${order.buyerNameSnapshot}?',
            ),
            const SizedBox(height: 16),
            TextField(
              controller: reasonController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Alasan penolakan *',
                hintText: 'Masukkan alasan penolakan',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, null),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () {
              final text = reasonController.text.trim();
              if (text.isEmpty) {
                ScaffoldMessenger.of(ctx).showSnackBar(
                  const SnackBar(content: Text('Alasan penolakan wajib diisi')),
                );
                return;
              }
              Navigator.pop(ctx, text);
            },
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFC0392B),
            ),
            child: const Text('Tolak'),
          ),
        ],
      ),
    );

    if (reason == null || !mounted) return;

    final response = await _purchaseService.updateOrderStatus(
      purchaseId: order.id,
      status: 'rejected',
      rejectionReason: reason,
    );

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(_purchaseService.parseMessage(response.body))),
    );

    if (response.statusCode >= 200 && response.statusCode < 300) {
      _loadOrders();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F3EC),
      appBar: AppBar(
        title: const Text('Kelola Pemesanan'),
        leading: Padding(
          padding: const EdgeInsets.only(left: 12),
          child: CircleAvatar(
            backgroundColor: Colors.white.withValues(alpha: 0.9),
            child: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.black),
              onPressed: () => Navigator.of(context).maybePop(),
            ),
          ),
        ),
        backgroundColor: const Color(0xFFF8F3EC),
        elevation: 0,
      ),
      body: Column(
        children: [
          _buildDateFilterCard(),
          // Filter chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: _statusFilters.entries.map((entry) {
                final isSelected = (_filterStatus ?? '') == entry.key;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(entry.value),
                    selected: isSelected,
                    onSelected: (selected) {
                      setState(() {
                        _filterStatus = selected ? entry.key : '';
                      });
                      _loadOrders();
                    },
                    selectedColor: const Color(0xFFFFE9C8),
                    checkmarkColor: const Color(0xFF8E4E16),
                    labelStyle: TextStyle(
                      color: isSelected
                          ? const Color(0xFF8E4E16)
                          : const Color(0xFF6D5540),
                      fontWeight: isSelected
                          ? FontWeight.w700
                          : FontWeight.w500,
                    ),
                  ),
                );
              }).toList(),
            ),
          ),

          // Order list
          Expanded(
            child: RefreshIndicator(
              onRefresh: _loadOrders,
              child: _buildBody(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDateFilterCard() {
    final years = List<int>.generate(8, (index) => DateTime.now().year - index);
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 10, 16, 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFE9D7BF)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0F8E4E16),
            blurRadius: 18,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: const [
              Icon(Icons.tune_rounded, size: 18, color: Color(0xFF8E4E16)),
              SizedBox(width: 8),
              Text(
                'Filter Transaksi',
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 15,
                  color: Color(0xFF3A2B1F),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          const Text(
            'Saring data berdasarkan tanggal, bulan, dan tahun.',
            style: TextStyle(
              fontSize: 12,
              color: Color(0xFF8A735F),
              height: 1.4,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _FilterFieldButton(
                  icon: Icons.date_range_rounded,
                  label: 'Tanggal awal',
                  value: _dateOnly(_filterFrom),
                  onPressed: () => _pickDate(isFrom: true),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _FilterFieldButton(
                  icon: Icons.event_available_rounded,
                  label: 'Tanggal akhir',
                  value: _dateOnly(_filterTo),
                  onPressed: () => _pickDate(isFrom: false),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _DropdownFilterField<int?>(
                  icon: Icons.calendar_month_rounded,
                  value: _filterMonth,
                  hint: 'Semua bulan',
                  items: [
                    const DropdownMenuItem<int?>(
                      value: null,
                      child: Text('Semua bulan'),
                    ),
                    ...List.generate(
                      12,
                      (index) => DropdownMenuItem<int?>(
                        value: index + 1,
                        child: Text(
                          DateFormat.MMMM('id_ID').format(DateTime(2024, index + 1)),
                        ),
                      ),
                    ),
                  ],
                  onChanged: (value) => setState(() => _filterMonth = value),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _DropdownFilterField<int?>(
                  icon: Icons.event_note_rounded,
                  value: _filterYear,
                  hint: 'Semua tahun',
                  items: [
                    const DropdownMenuItem<int?>(
                      value: null,
                      child: Text('Semua tahun'),
                    ),
                    ...years.map(
                      (year) => DropdownMenuItem<int?>(
                        value: year,
                        child: Text(year.toString()),
                      ),
                    ),
                  ],
                  onChanged: (value) => setState(() => _filterYear = value),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              TextButton(
                onPressed: () {
                  setState(() {
                    _filterFrom = null;
                    _filterTo = null;
                    _filterMonth = null;
                    _filterYear = null;
                  });
                  _loadOrders();
                },
                child: const Text('Reset'),
              ),
              const Spacer(),
              FilledButton(
                onPressed: _loadOrders,
                child: const Text('Terapkan'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _pickDate({required bool isFrom}) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: (isFrom ? _filterFrom : _filterTo) ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked == null || !mounted) return;
    setState(() {
      if (isFrom) {
        _filterFrom = picked;
      } else {
        _filterTo = picked;
      }
    });
  }

  String? _dateOnly(DateTime? value) {
    if (value == null) return null;
    return DateFormat('dd MMM yyyy', 'id_ID').format(value);
  }

  Widget _buildBody() {
    if (!_isLocaleReady || _isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          Padding(
            padding: const EdgeInsets.all(24),
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFE9D7BF)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Gagal memuat data',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _errorMessage!,
                    style: const TextStyle(
                      fontSize: 14,
                      color: Color(0xFF6D5540),
                    ),
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: _loadOrders,
                    child: const Text('Coba lagi'),
                  ),
                ],
              ),
            ),
          ),
        ],
      );
    }

    if (_orders.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          Padding(
            padding: const EdgeInsets.all(24),
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFE9D7BF)),
              ),
              child: const Column(
                children: [
                  Icon(Icons.inbox_rounded, size: 46, color: Color(0xFF8F4E1E)),
                  SizedBox(height: 12),
                  Text(
                    'Belum ada pemesanan',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Pemesanan dari buyer akan muncul di sini.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 14, color: Color(0xFF6D5540)),
                  ),
                ],
              ),
            ),
          ),
        ],
      );
    }

    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      itemCount: _orders.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final order = _orders[index];
        return _ManageOrderCard(
          order: order,
          formatDate: _formatDate,
          formatPrice: _formatPrice,
          onConfirm: (order.isPaymentUploaded || order.isPaymentReview)
              ? () => _confirmOrder(order)
              : null,
          onReject: (order.isPaymentUploaded || order.isPaymentReview)
              ? () => _rejectOrder(order)
              : null,
        );
      },
    );
  }
}

class _FilterFieldButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final String? value;
  final VoidCallback onPressed;

  const _FilterFieldButton({
    required this.icon,
    required this.label,
    required this.value,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final showValue = (value ?? '').trim().isNotEmpty;

    return SizedBox(
      height: 58,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          alignment: Alignment.centerLeft,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          foregroundColor: const Color(0xFF8E4E16),
          side: const BorderSide(color: Color(0xFFD8C2A7)),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          backgroundColor: const Color(0xFFFFFCF8),
        ),
        child: Row(
          children: [
            Icon(icon, size: 18),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF8A735F),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    showValue ? value! : 'Pilih tanggal',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: showValue
                          ? const Color(0xFF3A2B1F)
                          : const Color(0xFFB29A80),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            const Icon(Icons.keyboard_arrow_down_rounded, size: 18),
          ],
        ),
      ),
    );
  }
}

class _DropdownFilterField<T> extends StatelessWidget {
  final IconData icon;
  final T? value;
  final String hint;
  final List<DropdownMenuItem<T?>> items;
  final ValueChanged<T?> onChanged;

  const _DropdownFilterField({
    required this.icon,
    required this.value,
    required this.hint,
    required this.items,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 58,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFCF8),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFD8C2A7)),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: const Color(0xFF8E4E16)),
          const SizedBox(width: 8),
          Expanded(
            child: DropdownButtonHideUnderline(
              child: DropdownButton<T?>(
                value: value,
                isExpanded: true,
                icon: const Icon(Icons.keyboard_arrow_down_rounded),
                hint: Text(
                  hint,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFFB29A80),
                  ),
                ),
                items: items,
                onChanged: onChanged,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ManageOrderCard extends StatelessWidget {
  final PurchaseOrderModel order;
  final String Function(String?) formatDate;
  final String Function(double) formatPrice;
  final VoidCallback? onConfirm;
  final VoidCallback? onReject;

  const _ManageOrderCard({
    required this.order,
    required this.formatDate,
    required this.formatPrice,
    this.onConfirm,
    this.onReject,
  });

  @override
  Widget build(BuildContext context) {
    final badge = _statusBadge(order.status);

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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      order.propertyTitle,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF3A2B1F),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      order.propertyLocation,
                      style: const TextStyle(
                        fontSize: 13,
                        color: Color(0xFF7A6552),
                      ),
                    ),
                  ],
                ),
              ),
              StaffStatusBadge(status: order.status),
            ],
          ),
          const SizedBox(height: 14),
          StaffPaymentSummaryCard(
            order: order,
            formatPrice: formatPrice,
            formatDate: formatDate,
          ),
          const SizedBox(height: 14),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFFFFBF7),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFF0E1D2)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Data Pemesan',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF3A2B1F),
                  ),
                ),
                _DetailRow(label: 'Pemesan', value: order.buyerNameSnapshot),
                if ((order.buyerPhoneSnapshot ?? '').isNotEmpty)
                  _DetailRow(
                    label: 'Telepon',
                    value: order.buyerPhoneSnapshot!,
                  ),
                _DetailRow(label: 'Metode', value: order.paymentMethod),
                _DetailRow(
                  label: 'Tanggal Pesan',
                  value: formatDate(order.createdAt),
                ),
                if ((order.notes ?? '').isNotEmpty)
                  _DetailRow(label: 'Catatan', value: order.notes!),
                if ((order.buyerAddressSnapshot ?? '').isNotEmpty)
                  _DetailRow(
                    label: 'Alamat',
                    value: order.buyerAddressSnapshot!,
                  ),
              ],
            ),
          ),

          // Rejection reason
          if (order.isRejected && (order.rejectionReason ?? '').isNotEmpty)
            _DetailRow(label: 'Alasan Ditolak', value: order.rejectionReason!),

          // Confirmed by
          if (order.isConfirmed)
            _DetailRow(
              label: 'Dikonfirmasi oleh',
              value: order.processedByName ?? '-',
            ),

          // Action buttons
          if (onConfirm != null || onReject != null) ...[
            const SizedBox(height: 16),
            Row(
              children: [
                if (onReject != null)
                  Expanded(
                    child: OutlinedButton(
                      onPressed: onReject,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFFC0392B),
                        side: const BorderSide(color: Color(0xFFC0392B)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      child: const Text(
                        'Tolak',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                if (onConfirm != null && onReject != null)
                  const SizedBox(width: 12),
                if (onConfirm != null)
                  Expanded(
                    child: FilledButton(
                      onPressed: onConfirm,
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF1F7A45),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      child: const Text(
                        'Konfirmasi',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  void _showProofFullScreen(BuildContext context, String url) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.black,
        insetPadding: const EdgeInsets.all(16),
        child: Stack(
          children: [
            InteractiveViewer(
              child: Center(
                child: Image.network(
                  url,
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) => const Center(
                    child: Text(
                      'Gagal memuat gambar',
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              top: 8,
              right: 8,
              child: IconButton(
                onPressed: () => Navigator.pop(ctx),
                icon: const Icon(Icons.close, color: Colors.white, size: 28),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: Color(0xFF8A6A48),
            ),
          ),
          const SizedBox(height: 3),
          Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              color: Color(0xFF4E3B2C),
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusBadgeStyle {
  final String label;
  final Color background;
  final Color foreground;

  const _StatusBadgeStyle({
    required this.label,
    required this.background,
    required this.foreground,
  });
}

_StatusBadgeStyle _statusBadge(String status) {
  switch (status) {
    case 'confirmed':
      return const _StatusBadgeStyle(
        label: 'Dikonfirmasi',
        background: Color(0xFFE6F6EC),
        foreground: Color(0xFF1F7A45),
      );
    case 'rejected':
      return const _StatusBadgeStyle(
        label: 'Ditolak',
        background: Color(0xFFFCE8E6),
        foreground: Color(0xFFC0392B),
      );
    case 'cancelled':
      return const _StatusBadgeStyle(
        label: 'Dibatalkan',
        background: Color(0xFFF1F1F1),
        foreground: Color(0xFF6B7280),
      );
    case 'payment_uploaded':
      return const _StatusBadgeStyle(
        label: 'Bukti Diunggah',
        background: Color(0xFFE3EFFD),
        foreground: Color(0xFF1E5FAF),
      );
    case 'payment_review':
      return const _StatusBadgeStyle(
        label: 'Sedang Ditinjau',
        background: Color(0xFFEDE7F6),
        foreground: Color(0xFF5E35B1),
      );
    default:
      return const _StatusBadgeStyle(
        label: 'Menunggu Pembayaran',
        background: Color(0xFFFFF3D9),
        foreground: Color(0xFF9A6700),
      );
  }
}
