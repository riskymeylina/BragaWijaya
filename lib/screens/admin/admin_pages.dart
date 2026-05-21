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

class GlobalReportPage extends StatelessWidget {
  const GlobalReportPage({super.key});

  @override
  Widget build(BuildContext context) {
    return _AsyncPage<AdminGlobalReportModel>(
      title: 'Laporan Global',
      loader: () async {
        final service = AdminReportService();
        final response = await service.getGlobalReport();
        if (response.statusCode < 200 || response.statusCode >= 300)
          throw service.parseMessage(response.body);
        return service.parseGlobalReport(response.body);
      },
      builder: (context, report, reload) => GridView.count(
        padding: const EdgeInsets.all(16),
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
          _MetricCard('Terjual', report.soldProperties.toString(), Icons.sell),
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

class SalesReportPage extends StatelessWidget {
  const SalesReportPage({super.key});

  @override
  Widget build(BuildContext context) {
    return _AsyncPage<AdminSalesReportResult>(
      title: 'Laporan Penjualan Properti',
      loader: () async {
        final service = AdminReportService();
        final response = await service.getSalesReport();
        if (response.statusCode < 200 || response.statusCode >= 300)
          throw service.parseMessage(response.body);
        return service.parseSalesReport(response.body);
      },
      builder: (context, report, reload) => ListView(
        padding: const EdgeInsets.all(16),
        children: [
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

class AvailabilityReportPage extends StatelessWidget {
  const AvailabilityReportPage({super.key});

  @override
  Widget build(BuildContext context) {
    return _AsyncPage<AdminAvailabilityReportResult>(
      title: 'Laporan Ketersediaan Properti',
      loader: () async {
        final service = AdminReportService();
        final response = await service.getAvailabilityReport();
        if (response.statusCode < 200 || response.statusCode >= 300)
          throw service.parseMessage(response.body);
        return service.parseAvailabilityReport(response.body);
      },
      builder: (context, report, reload) => ListView(
        padding: const EdgeInsets.all(16),
        children: [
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

class TransactionsPage extends StatelessWidget {
  const TransactionsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return _AsyncPage<List<PurchaseOrderModel>>(
      title: 'Cetak Invoice / Data Transaksi',
      loader: () async {
        final service = AdminReportService();
        final response = await service.getTransactions();
        if (response.statusCode < 200 || response.statusCode >= 300)
          throw service.parseMessage(response.body);
        return service.parseTransactions(response.body);
      },
      builder: (context, transactions, reload) => ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: transactions.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (context, index) =>
            _TransactionTile(transactions[index], showInvoice: true),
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

class _AsyncPage<T> extends StatefulWidget {
  const _AsyncPage({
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
              items: const ['available', 'reserved', 'sold', 'archived']
                  .map(
                    (status) =>
                        DropdownMenuItem(value: status, child: Text(status)),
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
