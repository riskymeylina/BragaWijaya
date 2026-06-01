import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';

import '../../models/purchase_order_model.dart';
import '../../services/purchase_service.dart';
import '../../services/invoice_pdf_service.dart';
import 'widgets/purchase_theme.dart';
import 'widgets/payment_info_card.dart';

class PurchaseDetailPage extends StatefulWidget {
  final int purchaseId;

  const PurchaseDetailPage({super.key, required this.purchaseId});

  @override
  State<PurchaseDetailPage> createState() => _PurchaseDetailPageState();
}

class _PurchaseDetailPageState extends State<PurchaseDetailPage> {
  final PurchaseService _purchaseService = PurchaseService();
  final DateFormat _dateFormat = DateFormat('dd MMM yyyy, HH:mm', 'id_ID');
  final NumberFormat _priceFormat = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  bool _isLoading = true;
  String? _errorMessage;
  PurchaseOrderModel? _order;

  @override
  void initState() {
    super.initState();
    _preparePage();
  }

  Future<void> _preparePage() async {
    await initializeDateFormatting('id_ID');
    await _loadOrder();
  }

  Future<void> _loadOrder() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final response = await _purchaseService.getOrderDetail(widget.purchaseId);
    if (!mounted) return;

    if (response.statusCode < 200 || response.statusCode >= 300) {
      setState(() {
        _errorMessage = _purchaseService.parseMessage(response.body);
        _isLoading = false;
      });
      return;
    }

    setState(() {
      _order = _purchaseService.parseOrder(response.body);
      _isLoading = false;
    });
  }

  String _formatDate(String? value) {
    final parsed = DateTime.tryParse(value ?? '');
    if (parsed == null) return '-';
    return _dateFormat.format(parsed.toLocal());
  }

  String _formatPrice(double value) => _priceFormat.format(value);

  Future<void> _runInvoiceAction(Future<void> Function() action) async {
    try {
      await action();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal memproses invoice: $error')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PurchaseTheme.background,
      appBar: AppBar(
        title: const Text('Detail Pemesanan'),
        backgroundColor: PurchaseTheme.background,
      ),
      body: RefreshIndicator(onRefresh: _loadOrder, child: _buildBody()),
    );
  }

  Widget _buildBody() {
    if (_isLoading) return const Center(child: CircularProgressIndicator());
    if (_errorMessage != null) {
      return _MessageState(
        title: 'Gagal memuat pemesanan',
        message: _errorMessage!,
        onRetry: _loadOrder,
      );
    }

    final order = _order;
    if (order == null) {
      return const _MessageState(
        title: 'Data tidak ditemukan',
        message: 'Detail pemesanan tidak tersedia.',
      );
    }

    final badge = _statusBadge(order.status);
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      children: [
        _SectionCard(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _PropertyThumb(imageUrl: order.propertyThumbnailUrl, size: 72),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      order.propertyTitle,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      order.propertyLocation,
                      style: const TextStyle(
                        color: Color(0xFF777777),
                        height: 1.35,
                      ),
                    ),
                    const SizedBox(height: 10),
                    _StatusChip(
                      label: badge.label,
                      background: badge.background,
                      foreground: badge.foreground,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        _SectionCard(
          title: 'Ringkasan Transaksi',
          child: Column(
            children: [
              _DetailRow(
                label: 'Harga',
                value: _formatPrice(order.propertyPrice),
              ),
              _DetailRow(
                label: 'Metode pembayaran',
                value: order.paymentMethod,
              ),
              _DetailRow(
                label: 'Tanggal pesan',
                value: _formatDate(order.createdAt),
              ),
              _DetailRow(label: 'Catatan buyer', value: order.notes ?? '-'),
            ],
          ),
        ),
        const SizedBox(height: 14),
        PaymentInfoCard(
          order: order,
          formatPrice: _formatPrice,
          formatDate: _formatDate,
          statusLabel: (status) => _statusBadge(status).label,
        ),
        const SizedBox(height: 14),
        _SectionCard(
          title: 'Data Buyer',
          child: Column(
            children: [
              _DetailRow(label: 'Nama', value: order.buyerNameSnapshot),
              _DetailRow(
                label: 'Telepon',
                value: order.buyerPhoneSnapshot ?? '-',
              ),
              _DetailRow(
                label: 'Alamat',
                value: order.buyerAddressSnapshot ?? '-',
              ),
              _DetailRow(label: 'Catatan', value: order.notes ?? '-'),
            ],
          ),
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: () => _showBuyerDetailSheet(order),
          icon: const Icon(Icons.person_outline_rounded),
          label: const Text('Detail Pemesan'),
        ),
        const SizedBox(height: 14),
        _SectionCard(
          title: 'Bukti & Verifikasi',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _ProofMetaGrid(
                uploadedAt: _formatDate(order.paymentProofUploadedAt),
                processedBy: order.processedByName ?? '-',
                processedAt: _formatDate(order.processedAt),
                rejectionReason: order.rejectionReason,
              ),
              if (order.paymentProofUrl != null) ...[
                const SizedBox(height: 14),
                GestureDetector(
                  onTap: () => _showProofFullScreen(order.paymentProofUrl!),
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFFBF7),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: const Color(0xFFE9D7BF)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 34,
                              height: 34,
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFE8C7),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(
                                Icons.image_search_rounded,
                                color: Color(0xFF8F4E1E),
                                size: 18,
                              ),
                            ),
                            const SizedBox(width: 10),
                            const Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Bukti Pembayaran',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w900,
                                      color: Color(0xFF3A2B1F),
                                    ),
                                  ),
                                  SizedBox(height: 2),
                                  Text(
                                    'Ketuk gambar untuk melihat detail penuh',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF8A6A48),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Icon(
                              Icons.open_in_full_rounded,
                              size: 18,
                              color: Color(0xFF8A6A48),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: Image.network(
                            order.paymentProofUrl!,
                            height: 220,
                            width: double.infinity,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) =>
                                const _ImageFallback(height: 160),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ] else ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFFBF7),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: const Color(0xFFE9D7BF)),
                  ),
                  child: const Text(
                    'Bukti pembayaran belum diunggah.',
                    style: TextStyle(
                      fontSize: 13,
                      color: Color(0xFF7A6552),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 18),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _runInvoiceAction(
                  () => InvoicePdfService().shareInvoice(order),
                ),
                icon: const Icon(Icons.share_rounded),
                label: const Text('Share Invoice'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: FilledButton.icon(
                onPressed: () => _runInvoiceAction(
                  () => InvoicePdfService().printInvoice(order),
                ),
                icon: const Icon(Icons.print_rounded),
                label: const Text('Cetak'),
              ),
            ),
          ],
        ),
        if (order.canUploadProof) ...[
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: () => Navigator.pushNamed(
              context,
              '/upload-payment',
              arguments: order,
            ).then((_) => _loadOrder()),
            icon: const Icon(Icons.upload_file_rounded),
            label: const Text('Upload Bukti Pembayaran'),
          ),
        ],
      ],
    );
  }

  void _showBuyerDetailSheet(PurchaseOrderModel order) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _BuyerDetailSheet(
        order: order,
        total: _formatPrice(order.payableAmount),
      ),
    );
  }

  void _showProofFullScreen(String url) {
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

class _BuyerDetailSheet extends StatelessWidget {
  const _BuyerDetailSheet({required this.order, required this.total});

  final PurchaseOrderModel order;
  final String total;

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).viewInsets.bottom;

    return SafeArea(
      child: DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.72,
        minChildSize: 0.45,
        maxChildSize: 0.92,
        builder: (context, scrollController) => Container(
          margin: const EdgeInsets.symmetric(horizontal: 14),
          decoration: const BoxDecoration(
            color: Color(0xFFFFF4E8),
            borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
          ),
          child: SingleChildScrollView(
            controller: scrollController,
            padding: EdgeInsets.fromLTRB(18, 10, 18, 24 + bottomPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 42,
                    height: 4,
                    decoration: BoxDecoration(
                      color: const Color(0xFF6D5540),
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: const BoxDecoration(
                        color: Color(0xFFFFD9B0),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.person_rounded,
                        color: Color(0xFF8E4E16),
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Detail Pemesan',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w900,
                              color: Color(0xFF171717),
                              fontFamily: 'TomatoGrotesk',
                            ),
                          ),
                          SizedBox(height: 3),
                          Text(
                            'Data pemesan dan ringkasan pesanan',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF8A735F),
                              fontFamily: 'TomatoGrotesk',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                _BuyerInfoCard(
                  title: 'Data Pemesan',
                  icon: Icons.badge_outlined,
                  rows: [
                    _BuyerInfoRowData('Nama', order.buyerNameSnapshot),
                    _BuyerInfoRowData(
                      'WhatsApp',
                      order.buyerPhoneSnapshot ?? '-',
                    ),
                    _BuyerInfoRowData(
                      'Alamat',
                      order.buyerAddressSnapshot ?? '-',
                    ),
                    _BuyerInfoRowData('Catatan', order.notes ?? '-'),
                  ],
                ),
                const SizedBox(height: 12),
                _BuyerInfoCard(
                  title: 'Rincian Pesanan',
                  icon: Icons.receipt_long_rounded,
                  rows: [
                    _BuyerInfoRowData('Properti', order.propertyTitle),
                    _BuyerInfoRowData('Metode', order.paymentMethod),
                    _BuyerInfoRowData('Total', total, isEmphasized: true),
                  ],
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1E2A5A),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                    child: const Text(
                      'Tutup',
                      style: TextStyle(
                        fontWeight: FontWeight.w900,
                        fontFamily: 'TomatoGrotesk',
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
}

class _BuyerInfoCard extends StatelessWidget {
  const _BuyerInfoCard({
    required this.title,
    required this.icon,
    required this.rows,
  });

  final String title;
  final IconData icon;
  final List<_BuyerInfoRowData> rows;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFF0DCC8)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: const Color(0xFF8E4E16)),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF171717),
                  fontFamily: 'TomatoGrotesk',
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ...rows.map(_BuyerInfoRow.new),
        ],
      ),
    );
  }
}

class _BuyerInfoRowData {
  const _BuyerInfoRowData(this.label, this.value, {this.isEmphasized = false});

  final String label;
  final String value;
  final bool isEmphasized;
}

class _BuyerInfoRow extends StatelessWidget {
  const _BuyerInfoRow(this.data);

  final _BuyerInfoRowData data;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 9),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            data.label,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: Color(0xFF8A735F),
              fontFamily: 'TomatoGrotesk',
            ),
          ),
          const SizedBox(height: 3),
          Text(
            data.value.trim().isEmpty ? '-' : data.value,
            style: TextStyle(
              fontSize: data.isEmphasized ? 15 : 13,
              fontWeight: data.isEmphasized ? FontWeight.w900 : FontWeight.w700,
              color: data.isEmphasized
                  ? const Color(0xFF1E2A5A)
                  : const Color(0xFF303030),
              height: 1.35,
              fontFamily: 'TomatoGrotesk',
            ),
          ),
        ],
      ),
    );
  }
}

class _PropertyThumb extends StatelessWidget {
  final String? imageUrl;
  final double size;

  const _PropertyThumb({required this.imageUrl, required this.size});

  @override
  Widget build(BuildContext context) {
    final url = imageUrl?.trim();
    if (url == null || url.isEmpty) {
      return _ImageFallback(width: size, height: size);
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Image.network(
        url,
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _ImageFallback(width: size, height: size),
      ),
    );
  }
}

class _ImageFallback extends StatelessWidget {
  final double? width;
  final double height;

  const _ImageFallback({this.width, required this.height});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: const Color(0xFFFFE8C7),
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Icon(Icons.home_work_rounded, color: Color(0xFF8F4E1E)),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String? title;
  final Widget child;

  const _SectionCard({this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: PurchaseTheme.cardBackground,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: PurchaseTheme.dividerColor),
        boxShadow: PurchaseTheme.shadowsSmall,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title != null) ...[
            Text(
              title!,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 8),
          ],
          child,
        ],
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
              fontWeight: FontWeight.w800,
              color: Color(0xFF8A6A48),
            ),
          ),
          const SizedBox(height: 3),
          Text(
            value.trim().isEmpty ? '-' : value,
            style: const TextStyle(
              fontSize: 14,
              color: Color(0xFF303030),
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }
}

class _ProofMetaGrid extends StatelessWidget {
  final String uploadedAt;
  final String processedBy;
  final String processedAt;
  final String? rejectionReason;

  const _ProofMetaGrid({
    required this.uploadedAt,
    required this.processedBy,
    required this.processedAt,
    required this.rejectionReason,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFDF8F1),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFF0E1D2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _ProofMetaChip(label: 'Diunggah', value: uploadedAt),
              _ProofMetaChip(label: 'Diproses oleh', value: processedBy),
              _ProofMetaChip(label: 'Tanggal proses', value: processedAt),
            ],
          ),
          if ((rejectionReason ?? '').trim().isNotEmpty) ...[
            const SizedBox(height: 12),
            _ProofMetaChip(
              label: 'Alasan penolakan',
              value: rejectionReason!,
              fullWidth: true,
              emphasize: true,
            ),
          ],
        ],
      ),
    );
  }
}

class _ProofMetaChip extends StatelessWidget {
  final String label;
  final String value;
  final bool fullWidth;
  final bool emphasize;

  const _ProofMetaChip({
    required this.label,
    required this.value,
    this.fullWidth = false,
    this.emphasize = false,
  });

  @override
  Widget build(BuildContext context) {
    final content = Container(
      width: fullWidth ? double.infinity : null,
      constraints: const BoxConstraints(minWidth: 140),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE8DACA)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: Color(0xFF8A6A48),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value.trim().isEmpty ? '-' : value,
            maxLines: emphasize ? 3 : 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: emphasize ? 13 : 12,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF3A2B1F),
              height: 1.35,
            ),
          ),
        ],
      ),
    );

    return fullWidth ? content : IntrinsicWidth(child: content);
  }
}

class _StatusChip extends StatelessWidget {
  final String label;
  final Color background;
  final Color foreground;

  const _StatusChip({
    required this.label,
    required this.background,
    required this.foreground,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w900,
          color: foreground,
        ),
      ),
    );
  }
}

class _MessageState extends StatelessWidget {
  final String title;
  final String message;
  final VoidCallback? onRetry;

  const _MessageState({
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
        _SectionCard(
          child: Column(
            children: [
              const Icon(
                Icons.receipt_long_rounded,
                size: 44,
                color: Color(0xFF8F4E1E),
              ),
              const SizedBox(height: 12),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                message,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Color(0xFF777777)),
              ),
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

class _StatusBadgeData {
  final String label;
  final Color background;
  final Color foreground;

  const _StatusBadgeData(this.label, this.background, this.foreground);
}

_StatusBadgeData _statusBadge(String status) {
  switch (status) {
    case 'payment_uploaded':
      return const _StatusBadgeData(
        'Bukti Diunggah',
        Color(0xFFE8F0FF),
        Color(0xFF1E4E8C),
      );
    case 'payment_review':
      return const _StatusBadgeData(
        'Ditinjau',
        Color(0xFFE8F0FF),
        Color(0xFF1E4E8C),
      );
    case 'confirmed':
      return const _StatusBadgeData(
        'Terkonfirmasi',
        Color(0xFFE7F7ED),
        Color(0xFF1F7A3D),
      );
    case 'rejected':
      return const _StatusBadgeData(
        'Ditolak',
        Color(0xFFFFE7E7),
        Color(0xFFB42318),
      );
    case 'cancelled':
      return const _StatusBadgeData(
        'Dibatalkan',
        Color(0xFFF1F1F1),
        Color(0xFF6B7280),
      );
    default:
      return const _StatusBadgeData(
        'Menunggu Pembayaran',
        Color(0xFFFFF2D8),
        Color(0xFF9A5A00),
      );
  }
}
