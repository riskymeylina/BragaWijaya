import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';

import '../../models/purchase_order_model.dart';
import '../../services/purchase_service.dart';
import 'widgets/staff_payment_summary_card.dart';
import 'purchase_detail_page.dart';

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
  final DateFormat _dateFormat = DateFormat('dd MMM yyyy, HH:mm', 'id_ID');

  bool _isLoading = true;
  bool _isLocaleReady = false;
  String? _errorMessage;
  List<PurchaseOrderModel> _orders = const [];
  DateTime? _filterFrom;
  DateTime? _filterTo;
  int? _filterMonth;
  int? _filterYear;

  // Pagination
  int _currentPage = 1;
  int _itemsPerPage = 10;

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
      from: _filterFrom,
      to: _filterTo,
      month: _filterMonth,
      year: _filterYear,
    );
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
      _currentPage = 1;
      _isLoading = false;
    });
  }

  int _count(String status) {
    if (_orders.isEmpty) return 0;
    return _orders.where((o) => o.status == status).length;
  }

  double get _confirmedTotal {
    if (_orders.isEmpty) return 0.0;
    final list = _orders.where((o) => o.isConfirmed);
    if (list.isEmpty) return 0.0;
    return list.fold(0.0, (total, o) => total + o.propertyPrice);
  }

  List<PurchaseOrderModel> get _pagedOrders {
    final start = (_currentPage - 1) * _itemsPerPage;
    final end = (start + _itemsPerPage).clamp(0, _orders.length);
    if (start >= _orders.length) return [];
    return _orders.sublist(start, end);
  }

  int get _totalPages => (_orders.length / _itemsPerPage).ceil().clamp(1, 9999);

  String _formatDate(String? value) {
    final parsed = DateTime.tryParse(value ?? '');
    if (parsed == null) return '-';
    return _dateFormat.format(parsed.toLocal());
  }

  String _formatDateShort(String? value) {
    final parsed = DateTime.tryParse(value ?? '');
    if (parsed == null) return '-';
    return DateFormat('dd MMM yyyy', 'id_ID').format(parsed.toLocal());
  }

  String _formatTime(String? value) {
    final parsed = DateTime.tryParse(value ?? '');
    if (parsed == null) return '';
    return '${DateFormat('HH:mm', 'id_ID').format(parsed.toLocal())} WIB';
  }

  String _maskPhone(String phone) {
    if (phone.length <= 4) return phone;
    return '${phone.substring(0, 4)}-****-${phone.substring(phone.length - 4)}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: RefreshIndicator(
        onRefresh: _loadOrders,
        child: _buildBody(),
      ),
    );
  }

  Widget _buildBody() {
    return CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        // ── HERO BANNER COKLAT ────────────────────────────────────────────
        SliverToBoxAdapter(child: _buildHeroBanner()),

        // ── KONTEN UTAMA ──────────────────────────────────────────────────
        if (_isLoading)
          const SliverFillRemaining(
            child: Center(child: CircularProgressIndicator()),
          )
        else if (_errorMessage != null)
          SliverFillRemaining(child: _buildErrorState())
        else ...[
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildFilterSection(),
                  const SizedBox(height: 20),
                  _buildSummaryGrid(),
                  const SizedBox(height: 24),
                  _buildTransactionTable(),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }

  // ── HERO BANNER ──────────────────────────────────────────────────────────
  Widget _buildHeroBanner() {
    return Container(
      width: double.infinity,
      height: 120,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF7B3A10), Color(0xFF4A1E08)],
        ),
        borderRadius: BorderRadius.all(Radius.circular(20)),
      ),
      child: Stack(
        clipBehavior: Clip.hardEdge,
        children: [
          // Lingkaran dekorasi kanan atas
          Positioned(
            right: -30,
            top: -30,
            child: Opacity(
              opacity: 0.10,
              child: Container(
                width: 180,
                height: 180,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          // Ikon dekoratif kanan
          Positioned(
            right: 24,
            top: 0,
            bottom: 0,
            child: Opacity(
              opacity: 0.32,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: const [
                  Icon(Icons.assignment_outlined, color: Colors.white, size: 36),
                  SizedBox(width: 6),
                  Icon(Icons.insert_chart_rounded, color: Colors.white, size: 50),
                  SizedBox(width: 6),
                  Icon(Icons.calculate_outlined, color: Colors.white, size: 36),
                ],
              ),
            ),
          ),
          // Konten utama — full height, center vertikal
          Positioned.fill(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Tombol kembali
                  GestureDetector(
                    onTap: () => Navigator.of(context).maybePop(),
                    child: Container(
                      width: 34,
                      height: 34,
                      margin: const EdgeInsets.only(right: 14),
                      decoration: BoxDecoration(
                        color: Colors.white.withAlpha(35),
                        shape: BoxShape.circle,
                        border: Border.all(
                            color: Colors.white.withAlpha(55), width: 1),
                      ),
                      child: const Icon(Icons.arrow_back,
                          color: Colors.white, size: 16),
                    ),
                  ),
                  // Judul & subtitle
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text(
                          'Rekap Data Transaksi',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                            letterSpacing: -0.3,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          'Lihat ringkasan pembayaran, status pesanan, dan transaksi terbaru.',
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.white.withAlpha(190),
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Spacer agar teks tidak menabrak ikon kanan
                  const SizedBox(width: 170),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── FILTER SECTION ───────────────────────────────────────────────────────
  Widget _buildFilterSection() {
    final years = List<int>.generate(8, (i) => DateTime.now().year - i);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFEFEFEF)),
        boxShadow: const [
          BoxShadow(
              color: Color(0x08000000), blurRadius: 8, offset: Offset(0, 2)),
        ],
      ),
      child: Row(
        children: [
          const Icon(Icons.tune_rounded, size: 15, color: Color(0xFF8B4513)),
          const SizedBox(width: 8),
          const Text(
            'Filter:',
            style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 13,
                color: Color(0xFF1A1A1A)),
          ),
          const SizedBox(width: 10),
          Expanded(child: _buildDateField('Tanggal awal', _filterFrom, () => _pickDate(isFrom: true))),
          const SizedBox(width: 8),
          Expanded(child: _buildDateField('Tanggal akhir', _filterTo, () => _pickDate(isFrom: false))),
          const SizedBox(width: 8),
          Expanded(
            child: _buildDropdownField<int?>(
              icon: Icons.calendar_month_rounded,
              hint: 'Semua bulan',
              value: _filterMonth,
              items: [
                const DropdownMenuItem(value: null, child: Text('Semua bulan')),
                ...List.generate(
                  12,
                  (i) => DropdownMenuItem(
                    value: i + 1,
                    child: Text(
                      _isLocaleReady
                          ? DateFormat.MMMM('id_ID').format(DateTime(2024, i + 1))
                          : '${i + 1}',
                    ),
                  ),
                ),
              ],
              onChanged: (v) => setState(() => _filterMonth = v),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _buildDropdownField<int?>(
              icon: Icons.event_note_rounded,
              hint: 'Semua tahun',
              value: _filterYear,
              items: [
                const DropdownMenuItem(value: null, child: Text('Semua tahun')),
                ...years.map((y) => DropdownMenuItem(value: y, child: Text('$y'))),
              ],
              onChanged: (v) => setState(() => _filterYear = v),
            ),
          ),
          const SizedBox(width: 8),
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
            style: TextButton.styleFrom(
              foregroundColor: const Color(0xFF8B4513),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: const Text('Reset', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
          ),
          const SizedBox(width: 4),
          FilledButton.icon(
            onPressed: _loadOrders,
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF8B4513),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            icon: const Icon(Icons.filter_alt_rounded, size: 14),
            label: const Text('Terapkan', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
          ),
        ],
      ),
    );
  }

  Widget _buildDateField(String label, DateTime? value, VoidCallback onTap) {
    final formatted = value == null
        ? null
        : (_isLocaleReady
            ? DateFormat('dd MMM yyyy', 'id_ID').format(value)
            : '${value.day}/${value.month}/${value.year}');
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 44,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          border: Border.all(color: const Color(0xFFDDDDDD)),
          borderRadius: BorderRadius.circular(10),
          color: const Color(0xFFFAFAFA),
        ),
        child: Row(
          children: [
            const Icon(Icons.event_outlined, size: 14, color: Color(0xFF8B4513)),
            const SizedBox(width: 6),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(label,
                      style: const TextStyle(fontSize: 10, color: Color(0xFF999999))),
                  Text(
                    formatted ?? 'Pilih tanggal',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: formatted != null
                          ? const Color(0xFF1A1A1A)
                          : const Color(0xFFBBBBBB),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const Icon(Icons.keyboard_arrow_down_rounded, size: 14, color: Color(0xFF999999)),
          ],
        ),
      ),
    );
  }

  Widget _buildDropdownField<T>({
    required IconData icon,
    required String hint,
    required T? value,
    required List<DropdownMenuItem<T?>> items,
    required ValueChanged<T?> onChanged,
  }) {
    return Container(
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFFDDDDDD)),
        borderRadius: BorderRadius.circular(10),
        color: const Color(0xFFFAFAFA),
      ),
      child: Row(
        children: [
          Icon(icon, size: 14, color: const Color(0xFF8B4513)),
          const SizedBox(width: 6),
          Expanded(
            child: DropdownButtonHideUnderline(
              child: DropdownButton<T?>(
                value: value,
                isExpanded: true,
                icon: const Icon(Icons.keyboard_arrow_down_rounded,
                    color: Color(0xFF999999), size: 14),
                hint: Text(hint,
                    style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFFBBBBBB))),
                items: items,
                onChanged: onChanged,
                style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1A1A1A)),
              ),
            ),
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
      if (isFrom) _filterFrom = picked;
      else _filterTo = picked;
    });
  }

  // ── SUMMARY GRID ─────────────────────────────────────────────────────────
  Widget _buildSummaryGrid() {
    final summaryItems = [
      _SummaryItem(
        label: 'Total Pemesanan',
        value: '${_orders.length}',
        sublabel: 'transaksi',
        icon: Icons.shopping_bag_outlined,
        iconBg: const Color(0xFFFFF3E0),
        iconColor: const Color(0xFFE65100),
      ),
      _SummaryItem(
        label: 'Nilai Terkonfirmasi',
        value: _priceFormat.format(_confirmedTotal),
        sublabel: '',
        icon: Icons.payments_outlined,
        iconBg: const Color(0xFFFFF3E0),
        iconColor: const Color(0xFFE65100),
        isPrice: true,
      ),
      _SummaryItem(
        label: 'Menunggu Bayar',
        value: '${_count('pending_payment')}',
        sublabel: 'transaksi',
        icon: Icons.hourglass_empty_rounded,
        iconBg: const Color(0xFFE3F2FD),
        iconColor: const Color(0xFF1565C0),
      ),
      _SummaryItem(
        label: 'Bukti Diunggah',
        value: '${_count('payment_uploaded')}',
        sublabel: 'transaksi',
        icon: Icons.cloud_upload_outlined,
        iconBg: const Color(0xFFE3F2FD),
        iconColor: const Color(0xFF1565C0),
      ),
      _SummaryItem(
        label: 'Sedang Ditinjau',
        value: '${_count('payment_review')}',
        sublabel: 'transaksi',
        icon: Icons.remove_red_eye_outlined,
        iconBg: const Color(0xFFF3E5F5),
        iconColor: const Color(0xFF6A1B9A),
      ),
      _SummaryItem(
        label: 'Dikonfirmasi',
        value: '${_count('confirmed')}',
        sublabel: 'transaksi',
        icon: Icons.check_circle_outline_rounded,
        iconBg: const Color(0xFFE8F5E9),
        iconColor: const Color(0xFF2E7D32),
      ),
      _SummaryItem(
        label: 'Ditolak',
        value: '${_count('rejected')}',
        sublabel: 'transaksi',
        icon: Icons.cancel_outlined,
        iconBg: const Color(0xFFFFEBEE),
        iconColor: const Color(0xFFC62828),
      ),
      _SummaryItem(
        label: 'Dibatalkan',
        value: '${_count('cancelled')}',
        sublabel: 'transaksi',
        icon: Icons.do_not_disturb_on_outlined,
        iconBg: const Color(0xFFF5F5F5),
        iconColor: const Color(0xFF616161),
      ),
    ];

    return LayoutBuilder(builder: (context, constraints) {
      final isWide = constraints.maxWidth >= 600;
      final crossCount = isWide ? 4 : 2;
      return GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: crossCount,
          childAspectRatio: isWide ? 3.2 : 2.4,
          crossAxisSpacing: 8,
          mainAxisSpacing: 8,
        ),
        itemCount: summaryItems.length,
        itemBuilder: (_, i) => _buildSummaryCard(summaryItems[i]),
      );
    });
  }

  Widget _buildSummaryCard(_SummaryItem item) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFEFEFEF)),
        boxShadow: const [
          BoxShadow(
              color: Color(0x06000000), blurRadius: 6, offset: Offset(0, 2)),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: item.iconBg,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(item.icon, color: item.iconColor, size: 18),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  item.label,
                  style: const TextStyle(
                      fontSize: 10,
                      color: Color(0xFF888888),
                      fontWeight: FontWeight.w500),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  item.value,
                  style: TextStyle(
                    fontSize: item.isPrice ? 12 : 18,
                    fontWeight: FontWeight.w900,
                    color: item.isPrice
                        ? const Color(0xFF8B4513)
                        : const Color(0xFF1A1A1A),
                    height: 1.1,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (item.sublabel.isNotEmpty)
                  Text(item.sublabel,
                      style: const TextStyle(
                          fontSize: 10, color: Color(0xFFAAAAAA))),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── TABEL TRANSAKSI TERBARU ───────────────────────────────────────────────
  Widget _buildTransactionTable() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFEFEFEF)),
        boxShadow: const [
          BoxShadow(
              color: Color(0x06000000), blurRadius: 8, offset: Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
            child: Row(
              children: [
                const Text(
                  'Transaksi Terbaru',
                  style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF1A1A1A)),
                ),
                const Spacer(),
                if (_orders.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF3E0),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '${_orders.length} transaksi',
                      style: const TextStyle(
                          fontSize: 11,
                          color: Color(0xFF8B4513),
                          fontWeight: FontWeight.w700),
                    ),
                  ),
              ],
            ),
          ),

          if (_orders.isEmpty)
            _buildEmptyState()
          else ...[
            // Header tabel
            _buildTableHeader(),
            const Divider(height: 1, color: Color(0xFFEFEFEF)),
            // Rows
            ..._pagedOrders.map((order) => _buildTableRow(order)),
            // Footer pagination
            _buildPaginationFooter(),
          ],
        ],
      ),
    );
  }

  Widget _buildTableHeader() {
    return Container(
      color: const Color(0xFFFAFAFA),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: const Row(
        children: [
          Expanded(flex: 4, child: _TableHeaderCell('Properti')),
          Expanded(flex: 3, child: _TableHeaderCell('Buyer')),
          Expanded(flex: 2, child: _TableHeaderCell('Status')),
          Expanded(flex: 3, child: _TableHeaderCell('Tanggal Transaksi')),
          Expanded(flex: 3, child: _TableHeaderCell('Nilai Transaksi')),
          SizedBox(width: 110, child: _TableHeaderCell('Aksi')),
        ],
      ),
    );
  }

  Widget _buildTableRow(PurchaseOrderModel order) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          child: Row(
            children: [
              // Properti
              Expanded(
                flex: 4,
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Container(
                        width: 48,
                        height: 48,
                        color: const Color(0xFFF0E6D8),
                        child: const Icon(Icons.home_outlined,
                            color: Color(0xFF8B4513), size: 24),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            order.propertyTitle,
                            style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF1A1A1A)),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Row(
                            children: [
                              const Icon(Icons.location_on_outlined,
                                  size: 11, color: Color(0xFF999999)),
                              const SizedBox(width: 2),
                              Expanded(
                                child: Text(
                                  order.propertyLocation,
                                  style: const TextStyle(
                                      fontSize: 11, color: Color(0xFF999999)),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              // Buyer
              Expanded(
                flex: 3,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      order.buyerNameSnapshot,
                      style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF1A1A1A)),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if ((order.buyerPhoneSnapshot ?? '').isNotEmpty)
                      Text(
                        _maskPhone(order.buyerPhoneSnapshot!),
                        style: const TextStyle(
                            fontSize: 11, color: Color(0xFF888888)),
                      ),
                  ],
                ),
              ),
              // Status
              Expanded(
                flex: 2,
                child: StaffStatusBadge(status: order.status),
              ),
              // Tanggal
              Expanded(
                flex: 3,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.calendar_today_outlined,
                            size: 12, color: Color(0xFF888888)),
                        const SizedBox(width: 4),
                        Text(
                          _formatDateShort(order.createdAt),
                          style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF1A1A1A)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Padding(
                      padding: const EdgeInsets.only(left: 16),
                      child: Text(
                        _formatTime(order.createdAt),
                        style: const TextStyle(
                            fontSize: 11, color: Color(0xFF888888)),
                      ),
                    ),
                  ],
                ),
              ),
              // Nilai
              Expanded(
                flex: 3,
                child: Text(
                  _priceFormat.format(order.propertyPrice),
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF8B4513),
                  ),
                ),
              ),
              // Aksi
              SizedBox(
                width: 110,
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => PurchaseDetailPage(purchaseId: order.id),
                      ),
                    );
                  },
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    foregroundColor: const Color(0xFF8B4513),
                    side: const BorderSide(color: Color(0xFF8B4513)),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  icon: const Icon(Icons.visibility_outlined, size: 12),
                  label: const Text('Lihat Detail',
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
                ),
              ),
            ],
          ),
        ),
        const Divider(height: 1, color: Color(0xFFF5F5F5)),
      ],
    );
  }

  Widget _buildPaginationFooter() {
    final startItem = (_currentPage - 1) * _itemsPerPage + 1;
    final endItem =
        (_currentPage * _itemsPerPage).clamp(0, _orders.length);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: Color(0xFFEFEFEF))),
        color: Color(0xFFFAFAFA),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(14),
          bottomRight: Radius.circular(14),
        ),
      ),
      child: Row(
        children: [
          Text(
            'Menampilkan $startItem – $endItem dari ${_orders.length} transaksi',
            style: const TextStyle(fontSize: 12, color: Color(0xFF888888)),
          ),
          const Spacer(),
          // Prev
          _PaginationButton(
            icon: Icons.chevron_left_rounded,
            enabled: _currentPage > 1,
            onTap: () => setState(() => _currentPage--),
          ),
          const SizedBox(width: 4),
          // Page number
          Container(
            width: 32,
            height: 32,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: const Color(0xFF8B4513),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              '$_currentPage',
              style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: 13),
            ),
          ),
          const SizedBox(width: 4),
          // Next
          _PaginationButton(
            icon: Icons.chevron_right_rounded,
            enabled: _currentPage < _totalPages,
            onTap: () => setState(() => _currentPage++),
          ),
          const SizedBox(width: 16),
          // Items per page
          DropdownButtonHideUnderline(
            child: DropdownButton<int>(
              value: _itemsPerPage,
              items: [5, 10, 20, 50].map((v) => DropdownMenuItem(
                value: v,
                child: Text('$v / halaman',
                    style: const TextStyle(fontSize: 12)),
              )).toList(),
              onChanged: (v) {
                if (v == null) return;
                setState(() {
                  _itemsPerPage = v;
                  _currentPage = 1;
                });
              },
              style: const TextStyle(fontSize: 12, color: Color(0xFF1A1A1A)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Center(
        child: Column(
          children: const [
            Icon(Icons.inbox_outlined, size: 48, color: Color(0xFFCCCCCC)),
            SizedBox(height: 12),
            Text(
              'Belum ada transaksi',
              style: TextStyle(
                  fontWeight: FontWeight.w700, color: Color(0xFF555555)),
            ),
            SizedBox(height: 4),
            Text(
              'Rekap akan muncul setelah ada pemesanan.',
              style: TextStyle(fontSize: 12, color: Color(0xFFAAAAAA)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline_rounded,
              size: 48, color: Color(0xFFCC3333)),
          const SizedBox(height: 12),
          Text(_errorMessage!,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Color(0xFF555555))),
          const SizedBox(height: 16),
          FilledButton(
              onPressed: _loadOrders,
              style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF8B4513)),
              child: const Text('Coba lagi')),
        ],
      ),
    );
  }
}

// ── DATA CLASS ────────────────────────────────────────────────────────────────
class _SummaryItem {
  final String label;
  final String value;
  final String sublabel;
  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final bool isPrice;

  const _SummaryItem({
    required this.label,
    required this.value,
    required this.sublabel,
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    this.isPrice = false,
  });
}

// ── HELPER WIDGETS ────────────────────────────────────────────────────────────
class _TableHeaderCell extends StatelessWidget {
  final String text;
  const _TableHeaderCell(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: Color(0xFF888888)),
    );
  }
}

class _PaginationButton extends StatelessWidget {
  final IconData icon;
  final bool enabled;
  final VoidCallback onTap;
  const _PaginationButton(
      {required this.icon, required this.enabled, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          border: Border.all(
              color: enabled
                  ? const Color(0xFFDDDDDD)
                  : const Color(0xFFEEEEEE)),
          borderRadius: BorderRadius.circular(8),
          color:
              enabled ? Colors.white : const Color(0xFFF9F9F9),
        ),
        child: Icon(icon,
            size: 20,
            color: enabled
                ? const Color(0xFF1A1A1A)
                : const Color(0xFFCCCCCC)),
      ),
    );
  }
}