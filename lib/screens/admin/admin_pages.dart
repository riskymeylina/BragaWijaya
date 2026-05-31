import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../models/admin_models.dart';
import '../../models/purchase_order_model.dart';
import '../../services/admin_property_service.dart';
import '../../services/admin_report_service.dart';
import '../../services/admin_user_service.dart';
import '../../services/auth_service.dart';
import '../../services/invoice_pdf_service.dart';
import '../purchases/widgets/staff_payment_summary_card.dart';

final _rupiah = NumberFormat.currency(
  locale: 'id_ID',
  symbol: 'Rp ',
  decimalDigits: 0,
);

class GlobalReportPage extends StatefulWidget {
  const GlobalReportPage({super.key});

  @override
  State<GlobalReportPage> createState() => _GlobalReportPageState();
}

class _GlobalReportPageState extends State<GlobalReportPage> {
  final _filter = _ReportDateFilterState();

  void _applyFilter(_ReportDateFilterState value) {
    setState(() => _filter.setFrom(value));
  }

  @override
  Widget build(BuildContext context) {
    return _AsyncPage<AdminGlobalReportModel>(
      key: ValueKey(_filter.cacheKey),
      title: 'Laporan Global',
      loader: () async {
        final service = AdminReportService();
        final response = await service.getGlobalReport(
          from: _filter.from,
          to: _filter.to,
          month: _filter.month,
          year: _filter.year,
        );
        if (response.statusCode < 200 || response.statusCode >= 300)
          throw service.parseMessage(response.body);
        return service.parseGlobalReport(response.body);
      },
      builder: (context, report, reload) => ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _ReportDateFilter(
            value: _filter,
            onApply: _applyFilter,
            onReset: () => _applyFilter(_ReportDateFilterState()),
          ),
          const SizedBox(height: 14),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            childAspectRatio: 1.25,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            children: [
              _MetricCard(
                'Properti',
                report.totalProperties.toString(),
                Icons.home_work,
              ),
              _MetricCard(
                'Tersedia',
                report.availableProperties.toString(),
                Icons.check_circle,
              ),
              _MetricCard(
                'Booking',
                report.bookingProperties.toString(),
                Icons.hourglass_top,
              ),
              _MetricCard(
                'Terjual',
                report.soldProperties.toString(),
                Icons.sell,
              ),
              _MetricCard(
                'Calon Pembeli',
                report.totalBuyers.toString(),
                Icons.groups,
              ),
              _MetricCard('Staf', report.totalStaff.toString(), Icons.badge),
              _MetricCard(
                'Transaksi',
                report.totalTransactions.toString(),
                Icons.receipt_long,
              ),
              _MetricCard(
                'Deal',
                report.confirmedTransactions.toString(),
                Icons.verified,
              ),
              _MetricCard(
                'Omzet',
                _rupiah.format(report.totalRevenue),
                Icons.payments,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class ManagePropertiesPage extends StatefulWidget {
  const ManagePropertiesPage({super.key});

  @override
  State<ManagePropertiesPage> createState() => _ManagePropertiesPageState();
}

class _ManagePropertiesPageState extends State<ManagePropertiesPage> {
  final _service = AdminPropertyService();
  late Future<List<AdminPropertyModel>> _future = _load();

  Future<List<AdminPropertyModel>> _load() async {
    final response = await _service.getProperties();
    if (response.statusCode < 200 || response.statusCode >= 300)
      throw _service.parseMessage(response.body);
    return _service.parseProperties(response.body);
  }

  void _reload() => setState(() => _future = _load());

  Future<void> _archive(AdminPropertyModel property) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Arsipkan properti?'),
        content: Text(property.title),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Arsipkan'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    final response = await _service.deleteProperty(property.id);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(_service.parseMessage(response.body))),
    );
    _reload();
  }

  Future<void> _openForm([AdminPropertyModel? property]) async {
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (context) =>
          _PropertyForm(service: _service, property: property),
    );
    if (saved == true) _reload();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kelola Data Properti')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(),
        icon: const Icon(Icons.add),
        label: const Text('Tambah'),
      ),
      body: FutureBuilder<List<AdminPropertyModel>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done)
            return const Center(child: CircularProgressIndicator());
          if (snapshot.hasError)
            return _ErrorView(
              message: snapshot.error.toString(),
              onRetry: _reload,
            );
          final properties = snapshot.data ?? const [];
          if (properties.isEmpty)
            return const Center(child: Text('Belum ada data properti'));
          return RefreshIndicator(
            onRefresh: () async => _reload(),
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: properties.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final property = properties[index];
                return Card(
                  child: ListTile(
                    title: Text(property.title),
                    subtitle: Text(
                      '${property.location} • ${property.status}\n${_rupiah.format(property.price)}',
                    ),
                    isThreeLine: true,
                    trailing: PopupMenuButton<String>(
                      onSelected: (value) {
                        if (value == 'edit') _openForm(property);
                        if (value == 'archive') _archive(property);
                      },
                      itemBuilder: (context) => const [
                        PopupMenuItem(value: 'edit', child: Text('Edit')),
                        PopupMenuItem(
                          value: 'archive',
                          child: Text('Arsipkan'),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

class ManageBuyersPage extends StatelessWidget {
  const ManageBuyersPage({super.key});

  @override
  Widget build(BuildContext context) => const _UsersPage(
    title: 'Kelola Data Calon Pembeli',
    role: UserRoles.pembeli,
  );
}

class ManageStaffPage extends StatelessWidget {
  const ManageStaffPage({super.key});

  @override
  Widget build(BuildContext context) => const _UsersPage(
    title: 'Kelola Data Staf Pemasaran',
    role: UserRoles.staf,
  );
}

class SalesReportPage extends StatefulWidget {
  const SalesReportPage({super.key});

  @override
  State<SalesReportPage> createState() => _SalesReportPageState();
}

class _SalesReportPageState extends State<SalesReportPage> {
  final _filter = _ReportDateFilterState();

  void _applyFilter(_ReportDateFilterState value) {
    setState(() => _filter.setFrom(value));
  }

  @override
  Widget build(BuildContext context) {
    return _AsyncPage<AdminSalesReportResult>(
      key: ValueKey(_filter.cacheKey),
      title: 'Laporan Penjualan Properti',
      loader: () async {
        final service = AdminReportService();
        final response = await service.getSalesReport(
          from: _filter.from,
          to: _filter.to,
          month: _filter.month,
          year: _filter.year,
        );
        if (response.statusCode < 200 || response.statusCode >= 300)
          throw service.parseMessage(response.body);
        return service.parseSalesReport(response.body);
      },
      builder: (context, report, reload) => ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _ReportDateFilter(
            value: _filter,
            onApply: _applyFilter,
            onReset: () => _applyFilter(_ReportDateFilterState()),
          ),
          const SizedBox(height: 14),
          _MetricCard(
            'Total Penjualan',
            _rupiah.format(report.totalRevenue),
            Icons.payments,
          ),
          const SizedBox(height: 16),
          ...report.transactions.map(_TransactionTile.new),
        ],
      ),
    );
  }
}

class AvailabilityReportPage extends StatefulWidget {
  const AvailabilityReportPage({super.key});

  @override
  State<AvailabilityReportPage> createState() => _AvailabilityReportPageState();
}

class _AvailabilityReportPageState extends State<AvailabilityReportPage> {
  final _filter = _ReportDateFilterState();

  void _applyFilter(_ReportDateFilterState value) {
    setState(() => _filter.setFrom(value));
  }

  @override
  Widget build(BuildContext context) {
    return _AsyncPage<AdminAvailabilityReportResult>(
      key: ValueKey(_filter.cacheKey),
      title: 'Laporan Ketersediaan Properti',
      loader: () async {
        final service = AdminReportService();
        final response = await service.getAvailabilityReport(
          from: _filter.from,
          to: _filter.to,
          month: _filter.month,
          year: _filter.year,
        );
        if (response.statusCode < 200 || response.statusCode >= 300)
          throw service.parseMessage(response.body);
        return service.parseAvailabilityReport(response.body);
      },
      builder: (context, report, reload) => ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _ReportDateFilter(
            value: _filter,
            onApply: _applyFilter,
            onReset: () => _applyFilter(_ReportDateFilterState()),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: report.summary
                .map(
                  (item) => SizedBox(
                    width: 160,
                    child: _MetricCard(
                      item.status,
                      item.total.toString(),
                      Icons.inventory_2,
                    ),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 16),
          ...report.properties.map(
            (property) => Card(
              child: ListTile(
                title: Text(property.title),
                subtitle: Text('${property.location} • ${property.status}'),
                trailing: Text(_rupiah.format(property.price)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class TransactionsPage extends StatefulWidget {
  const TransactionsPage({super.key});

  @override
  State<TransactionsPage> createState() => _TransactionsPageState();
}

class _TransactionsPageState extends State<TransactionsPage> {
  final _filter = _ReportDateFilterState();

  void _applyFilter(_ReportDateFilterState value) {
    setState(() => _filter.setFrom(value));
  }

  @override
  Widget build(BuildContext context) {
    return _AsyncPage<List<PurchaseOrderModel>>(
      key: ValueKey(_filter.cacheKey),
      title: 'Cetak Invoice / Data Transaksi',
      loader: () async {
        final service = AdminReportService();
        final response = await service.getTransactions(
          from: _filter.from,
          to: _filter.to,
          month: _filter.month,
          year: _filter.year,
        );
        if (response.statusCode < 200 || response.statusCode >= 300)
          throw service.parseMessage(response.body);
        return service.parseTransactions(response.body);
      },
      builder: (context, transactions, reload) => ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: transactions.length + 1,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          if (index == 0) {
            return _ReportDateFilter(
              value: _filter,
              onApply: _applyFilter,
              onReset: () => _applyFilter(_ReportDateFilterState()),
            );
          }
          return _TransactionTile(transactions[index - 1], showInvoice: true);
        },
      ),
    );
  }
}

class _UsersPage extends StatefulWidget {
  const _UsersPage({required this.title, required this.role});

  final String title;
  final String role;

  @override
  State<_UsersPage> createState() => _UsersPageState();
}

class _UsersPageState extends State<_UsersPage> {
  final _service = AdminUserService();
  late Future<List<AdminUserModel>> _future = _load();

  Future<List<AdminUserModel>> _load() async {
    final response = await _service.getUsers(role: widget.role);
    if (response.statusCode < 200 || response.statusCode >= 300)
      throw _service.parseMessage(response.body);
    return _service.parseUsers(response.body);
  }

  void _reload() => setState(() => _future = _load());

  Future<void> _delete(AdminUserModel user) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus user?'),
        content: Text('${user.name}\n${user.email}'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    final response = await _service.deleteUser(user.id);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(_service.parseMessage(response.body))),
    );
    _reload();
  }

  @override
  Widget build(BuildContext context) {
    return _FutureScaffold<List<AdminUserModel>>(
      title: widget.title,
      future: _future,
      onRetry: _reload,
      builder: (users) => ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: users.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          final user = users[index];
          return Card(
            child: ListTile(
              leading: const CircleAvatar(child: Icon(Icons.person)),
              title: Text(user.name),
              subtitle: Text('${user.email}\n${user.phone ?? '-'}'),
              isThreeLine: true,
              trailing: IconButton(
                icon: const Icon(Icons.delete_outline),
                onPressed: () => _delete(user),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _ReportDateFilterState {
  DateTime? from;
  DateTime? to;
  int? month;
  int? year;

  String get cacheKey =>
      '${from?.toIso8601String() ?? ''}|${to?.toIso8601String() ?? ''}|${month ?? ''}|${year ?? ''}';

  void setFrom(_ReportDateFilterState other) {
    from = other.from;
    to = other.to;
    month = other.month;
    year = other.year;
  }
}

class _ReportDateFilter extends StatefulWidget {
  const _ReportDateFilter({
    required this.value,
    required this.onApply,
    required this.onReset,
  });

  final _ReportDateFilterState value;
  final ValueChanged<_ReportDateFilterState> onApply;
  final VoidCallback onReset;

  @override
  State<_ReportDateFilter> createState() => _ReportDateFilterStateWidget();
}

class _ReportDateFilterStateWidget extends State<_ReportDateFilter> {
  late final _draft = _ReportDateFilterState()..setFrom(widget.value);
  final _dateFormat = DateFormat('dd MMM yyyy', 'id_ID');

  Future<void> _pickDate({required bool isFrom}) async {
    final initial = isFrom ? _draft.from : _draft.to;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked == null || !mounted) return;
    setState(() {
      if (isFrom) {
        _draft.from = picked;
      } else {
        _draft.to = picked;
      }
    });
  }

  String _dateLabel(DateTime? value, String fallback) {
    if (value == null) return fallback;
    return _dateFormat.format(value);
  }

  @override
  Widget build(BuildContext context) {
    final years = List<int>.generate(8, (index) => DateTime.now().year - index);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE9D7BF)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Filter Laporan',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              OutlinedButton.icon(
                onPressed: () => _pickDate(isFrom: true),
                icon: const Icon(Icons.event_rounded),
                label: Text(_dateLabel(_draft.from, 'Tanggal awal')),
              ),
              OutlinedButton.icon(
                onPressed: () => _pickDate(isFrom: false),
                icon: const Icon(Icons.event_available_rounded),
                label: Text(_dateLabel(_draft.to, 'Tanggal akhir')),
              ),
              DropdownButton<int?>(
                value: _draft.month,
                hint: const Text('Bulan'),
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
                        DateFormat.MMMM(
                          'id_ID',
                        ).format(DateTime(2024, index + 1)),
                      ),
                    ),
                  ),
                ],
                onChanged: (value) => setState(() => _draft.month = value),
              ),
              DropdownButton<int?>(
                value: _draft.year,
                hint: const Text('Tahun'),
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
                onChanged: (value) => setState(() => _draft.year = value),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              TextButton.icon(
                onPressed: widget.onReset,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Reset'),
              ),
              const Spacer(),
              FilledButton.icon(
                onPressed: () => widget.onApply(_draft),
                icon: const Icon(Icons.filter_alt_rounded),
                label: const Text('Terapkan'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AsyncPage<T> extends StatefulWidget {
  const _AsyncPage({
    super.key,
    required this.title,
    required this.loader,
    required this.builder,
  });

  final String title;
  final Future<T> Function() loader;
  final Widget Function(BuildContext context, T data, VoidCallback reload)
  builder;

  @override
  State<_AsyncPage<T>> createState() => _AsyncPageState<T>();
}

class _AsyncPageState<T> extends State<_AsyncPage<T>> {
  late Future<T> _future = widget.loader();

  void _reload() => setState(() => _future = widget.loader());

  @override
  Widget build(BuildContext context) {
    return _FutureScaffold<T>(
      title: widget.title,
      future: _future,
      onRetry: _reload,
      builder: (data) => RefreshIndicator(
        onRefresh: () async => _reload(),
        child: widget.builder(context, data, _reload),
      ),
    );
  }
}

class _FutureScaffold<T> extends StatelessWidget {
  const _FutureScaffold({
    required this.title,
    required this.future,
    required this.onRetry,
    required this.builder,
  });

  final String title;
  final Future<T> future;
  final VoidCallback onRetry;
  final Widget Function(T data) builder;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: FutureBuilder<T>(
        future: future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done)
            return const Center(child: CircularProgressIndicator());
          if (snapshot.hasError)
            return _ErrorView(
              message: snapshot.error.toString(),
              onRetry: onRetry,
            );
          return builder(snapshot.data as T);
        },
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard(this.label, this.value, this.icon);

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Icon(icon, color: const Color(0xFF8A5A2E)),
            Text(
              value,
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
            ),
            Text(label, maxLines: 2, overflow: TextOverflow.ellipsis),
          ],
        ),
      ),
    );
  }
}

class _TransactionTile extends StatelessWidget {
  const _TransactionTile(this.order, {this.showInvoice = false});

  final PurchaseOrderModel order;
  final bool showInvoice;

  String _formatDate(String? value) {
    final parsed = DateTime.tryParse(value ?? '');
    if (parsed == null) return '-';
    return DateFormat('d MMM y, HH:mm', 'id_ID').format(parsed.toLocal());
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: showInvoice ? () => _showInvoice(context) : null,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFE9D7BF)),
          boxShadow: const [
            BoxShadow(
              color: Color(0x0F000000),
              blurRadius: 10,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF0D9),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.receipt_long_rounded,
                    color: Color(0xFF8E4E16),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        order.propertyTitle,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFF171717),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${order.buyerNameSnapshot} • ${order.paymentMethod}',
                        style: const TextStyle(color: Color(0xFF7A6552)),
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
              formatPrice: _rupiah.format,
              formatDate: _formatDate,
              compact: true,
            ),
            if (showInvoice) ...[
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: () => _showInvoice(context),
                  icon: const Icon(Icons.print_rounded),
                  label: const Text('Lihat Invoice'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _runInvoiceAction(
    BuildContext context,
    Future<void> Function() action,
  ) async {
    try {
      await action();
    } catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal memproses invoice: $error')),
      );
    }
  }

  void _showInvoice(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.receipt_long_rounded,
                      color: Color(0xFF8E4E16),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Invoice #${order.id}',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                StaffPaymentSummaryCard(
                  order: order,
                  formatPrice: _rupiah.format,
                  formatDate: _formatDate,
                ),
                const SizedBox(height: 14),
                _InvoiceRow(label: 'Pembeli', value: order.buyerNameSnapshot),
                _InvoiceRow(label: 'Properti', value: order.propertyTitle),
                _InvoiceRow(label: 'Lokasi', value: order.propertyLocation),
                _InvoiceRow(
                  label: 'Tanggal Pesan',
                  value: _formatDate(order.createdAt),
                ),
                _InvoiceRow(
                  label: 'Status',
                  value: staffStatusStyle(order.status).label,
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _runInvoiceAction(
                          context,
                          () => InvoicePdfService().shareInvoice(order),
                        ),
                        icon: const Icon(Icons.share_rounded),
                        label: const Text('Share PDF'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: () => _runInvoiceAction(
                          context,
                          () => InvoicePdfService().printInvoice(order),
                        ),
                        icon: const Icon(Icons.print_rounded),
                        label: const Text('Cetak'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _InvoiceRow extends StatelessWidget {
  const _InvoiceRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 112,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: Color(0xFF8A735F),
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

class _PropertyForm extends StatefulWidget {
  const _PropertyForm({required this.service, this.property});

  final AdminPropertyService service;
  final AdminPropertyModel? property;

  @override
  State<_PropertyForm> createState() => _PropertyFormState();
}

class _PropertyFormState extends State<_PropertyForm> {
  final _formKey = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.property?.title ?? '');
  late final _slug = TextEditingController(text: widget.property?.slug ?? '');
  late final _category = TextEditingController(
    text: widget.property?.category ?? 'Rumah',
  );
  late final _location = TextEditingController(
    text: widget.property?.location ?? '',
  );
  late final _price = TextEditingController(
    text: widget.property?.price.toStringAsFixed(0) ?? '0',
  );
  late final _address = TextEditingController(
    text: widget.property?.address ?? '',
  );
  String _status = 'available';
  bool _featured = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _status = widget.property?.status ?? 'available';
    _featured = widget.property?.isFeatured ?? false;
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final property = AdminPropertyModel(
      id: widget.property?.id ?? 0,
      slug: _slug.text.trim(),
      title: _title.text.trim(),
      category: _category.text.trim(),
      location: _location.text.trim(),
      address: _address.text.trim().isEmpty ? null : _address.text.trim(),
      price: double.tryParse(_price.text.trim()) ?? 0,
      thumbnailUrl: widget.property?.thumbnailUrl,
      imageUrl: widget.property?.imageUrl,
      promoBadge: widget.property?.promoBadge,
      shortDescription: widget.property?.shortDescription,
      description: widget.property?.description,
      bedrooms: widget.property?.bedrooms,
      bathrooms: widget.property?.bathrooms,
      buildingArea: widget.property?.buildingArea,
      landArea: widget.property?.landArea,
      status: _status,
      isFeatured: _featured,
    );
    final response = widget.property == null
        ? await widget.service.createProperty(property)
        : await widget.service.updateProperty(property);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(widget.service.parseMessage(response.body))),
    );
    Navigator.pop(
      context,
      response.statusCode >= 200 && response.statusCode < 300,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: Form(
        key: _formKey,
        child: ListView(
          shrinkWrap: true,
          children: [
            Text(
              widget.property == null ? 'Tambah Properti' : 'Edit Properti',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            TextFormField(
              controller: _title,
              decoration: const InputDecoration(labelText: 'Judul'),
              validator: _required,
            ),
            TextFormField(
              controller: _slug,
              decoration: const InputDecoration(labelText: 'Slug'),
              validator: _required,
            ),
            TextFormField(
              controller: _category,
              decoration: const InputDecoration(labelText: 'Kategori'),
              validator: _required,
            ),
            TextFormField(
              controller: _location,
              decoration: const InputDecoration(labelText: 'Lokasi'),
              validator: _required,
            ),
            TextFormField(
              controller: _price,
              decoration: const InputDecoration(labelText: 'Harga'),
              keyboardType: TextInputType.number,
              validator: _required,
            ),
            TextFormField(
              controller: _address,
              decoration: const InputDecoration(labelText: 'Alamat'),
            ),
            DropdownButtonFormField<String>(
              value: _status,
              items: const ['available', 'booking', 'sold', 'archived']
                  .map(
                    (status) => DropdownMenuItem(
                      value: status,
                      child: Text(
                        status == 'available'
                            ? 'Tersedia'
                            : status == 'booking'
                                ? 'Booking'
                                : status == 'sold'
                                    ? 'Terjual'
                                    : 'Diarsipkan',
                      ),
                    ),
                  )
                  .toList(),
              onChanged: (value) =>
                  setState(() => _status = value ?? 'available'),
              decoration: const InputDecoration(labelText: 'Status'),
            ),
            SwitchListTile(
              value: _featured,
              onChanged: (value) => setState(() => _featured = value),
              title: const Text('Featured'),
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: _saving ? null : _save,
              child: Text(_saving ? 'Menyimpan...' : 'Simpan'),
            ),
          ],
        ),
      ),
    );
  }

  String? _required(String? value) =>
      (value ?? '').trim().isEmpty ? 'Wajib diisi' : null;
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            FilledButton(onPressed: onRetry, child: const Text('Coba Lagi')),
          ],
        ),
      ),
    );
  }
}
