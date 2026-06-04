import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../models/notification_model.dart';
import '../../services/notification_service.dart';

// ─── Date helpers ─────────────────────────────────────────────────────────────
String formatNotificationDate(String? value) {
  final raw = value?.trim();
  if (raw == null || raw.isEmpty) return '-';
  try {
    return DateFormat('d MMMM y, HH:mm', 'id_ID').format(DateTime.parse(raw));
  } catch (_) {
    return raw;
  }
}

String _shortDate(String? value) {
  final raw = value?.trim();
  if (raw == null || raw.isEmpty) return '-';
  try {
    final dt = DateTime.parse(raw).toLocal();
    final now = DateTime.now();
    final diff = DateTime(now.year, now.month, now.day)
        .difference(DateTime(dt.year, dt.month, dt.day))
        .inDays;
    if (diff == 0) return DateFormat('HH:mm').format(dt);
    if (diff == 1) return 'Kemarin ${DateFormat('HH:mm').format(dt)}';
    return DateFormat('d MMM').format(dt);
  } catch (_) {
    return raw;
  }
}

/// Groups notifications into: Hari ini / Kemarin / Minggu ini / Lebih lama
Map<String, List<NotificationModel>> _groupByDay(
    List<NotificationModel> items) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final yesterday = today.subtract(const Duration(days: 1));
  final weekAgo = today.subtract(const Duration(days: 7));

  final groups = <String, List<NotificationModel>>{};

  for (final item in items) {
    DateTime? dt;
    try {
      dt = DateTime.parse(item.createdAt ?? '').toLocal();
    } catch (_) {}

    final String key;
    if (dt == null) {
      key = 'Lebih lama';
    } else {
      final day = DateTime(dt.year, dt.month, dt.day);
      if (!day.isBefore(today)) {
        key = 'Hari ini';
      } else if (!day.isBefore(yesterday)) {
        key = 'Kemarin';
      } else if (!day.isBefore(weekAgo)) {
        key = 'Minggu ini';
      } else {
        key = 'Lebih lama';
      }
    }

    groups.putIfAbsent(key, () => []).add(item);
  }

  // Preserve order
  const order = ['Hari ini', 'Kemarin', 'Minggu ini', 'Lebih lama'];
  return {
    for (final k in order)
      if (groups.containsKey(k)) k: groups[k]!,
  };
}

// ─── Colour palette (matches app brown/cream theme) ───────────────────────────
const _kBrown      = Color(0xFF6E340B);
const _kBrownMid   = Color(0xFF8D4E1B);
const _kBrownLight = Color(0xFFF0A23A);
const _kCream      = Color(0xFFFDD096);
const _kCreamBg    = Color(0xFFFFF6EC);
const _kCreamCard  = Color(0xFFFFF1DD);
const _kBorder     = Color(0xFFE7D9C8);
const _kInk        = Color(0xFF1F1A15);
const _kMuted      = Color(0xFF6A5948);
const _kRed        = Color(0xFFE96868);

// ═════════════════════════════════════════════════════════════════════════════
//  NotificationsPage
// ═════════════════════════════════════════════════════════════════════════════
class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  final NotificationService _notificationService = NotificationService();
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocus = FocusNode();

  bool _isLoading = true;
  bool _isLocaleReady = false;
  bool _isSearching = false;
  bool _dismissedPermissionPrompt = false;
  PermissionStatus? _notificationPermissionStatus;
  String? _errorMessage;
  List<NotificationModel> _notifications = const [];

  @override
  void initState() {
    super.initState();
    _preparePage();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  Future<void> _preparePage() async {
    await initializeDateFormatting('id_ID');
    if (!mounted) return;
    setState(() => _isLocaleReady = true);
    await _loadNotificationPermissionStatus();
    await _loadNotifications();
  }

  Future<void> _loadNotificationPermissionStatus() async {
    final status = await Permission.notification.status;
    if (!mounted) return;
    setState(() {
      _notificationPermissionStatus = status;
      if (status.isGranted) _dismissedPermissionPrompt = false;
    });
  }

  Future<void> _loadNotifications({String? search}) async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    final response = await _notificationService.getNotifications(
      search: search ?? _searchController.text,
    );
    if (!mounted) return;
    if (response.statusCode >= 200 && response.statusCode < 300) {
      setState(() {
        _notifications =
            _notificationService.parseNotifications(response.body);
        _isLoading = false;
      });
      return;
    }
    setState(() {
      _errorMessage = _notificationService.parseMessage(response.body);
      _isLoading = false;
    });
  }

  Future<void> _refreshPage() async {
    await _loadNotificationPermissionStatus();
    await _loadNotifications();
  }

  Future<void> _deleteNotification(int index) async {
    final notification = _notifications[index];
    setState(() {
      _notifications = List<NotificationModel>.from(_notifications)
        ..removeAt(index);
    });
    final response =
        await _notificationService.deleteNotification(notification.id);
    if (!mounted) return;
    if (response.statusCode >= 200 && response.statusCode < 300) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${notification.title} dihapus')));
      return;
    }
    setState(() {
      _notifications = List<NotificationModel>.from(_notifications)
        ..insert(index, notification);
    });
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(_notificationService.parseMessage(response.body))));
  }

  Future<void> _openNotification(NotificationModel notification) async {
    var selected = notification;
    final response =
        await _notificationService.markAsRead(notification.id);
    if (mounted && response.statusCode >= 200 && response.statusCode < 300) {
      selected = _notificationService.parseNotification(response.body);
      setState(() {
        _notifications = _notifications
            .map((item) => item.id == selected.id ? selected : item)
            .toList(growable: false);
      });
    }
    if (!mounted) return;
    _showNotificationDetail(selected);
  }

  bool get _shouldShowPermissionPrompt {
    if (_dismissedPermissionPrompt) return false;
    final status = _notificationPermissionStatus;
    return status == null || !status.isGranted;
  }

  Future<void> _requestNotificationPermission() async {
    final status = await Permission.notification.request();
    if (!mounted) return;
    setState(() {
      _notificationPermissionStatus = status;
      _dismissedPermissionPrompt = status.isGranted;
    });
    final messenger = ScaffoldMessenger.of(context);
    if (status.isGranted) {
      messenger
          .showSnackBar(const SnackBar(content: Text('Izin notifikasi aktif')));
      return;
    }
    if (status.isPermanentlyDenied) {
      messenger.showSnackBar(SnackBar(
        content: const Text(
            'Izin notifikasi diblokir. Buka pengaturan untuk mengaktifkan.'),
        action: SnackBarAction(label: 'Settings', onPressed: openAppSettings),
      ));
      return;
    }
    messenger.showSnackBar(
        const SnackBar(content: Text('Izin notifikasi belum diberikan')));
  }

  void _dismissPermissionPrompt() =>
      setState(() => _dismissedPermissionPrompt = true);

  void _submitSearch(String value) => _loadNotifications(search: value);

  void _toggleSearch() {
    setState(() {
      _isSearching = !_isSearching;
      if (!_isSearching) _searchController.clear();
    });
    if (_isSearching) {
      Future.delayed(const Duration(milliseconds: 100),
          () => _searchFocus.requestFocus());
    } else {
      _loadNotifications(search: '');
    }
  }

  IconData _iconForType(String type) {
    switch (type) {
      case 'purchase':
        return Icons.shopping_bag_outlined;
      case 'survey':
        return Icons.calendar_month_outlined;
      case 'consultation':
        return Icons.support_agent_outlined;
      case 'promotion':
        return Icons.local_offer_outlined;
      default:
        return Icons.notifications_outlined;
    }
  }

  Color _colorForType(String type) {
    switch (type) {
      case 'purchase':
        return const Color(0xFF2563EB);
      case 'survey':
        return _kBrown;
      case 'consultation':
        return const Color(0xFF059669);
      case 'promotion':
        return const Color(0xFFD97706);
      default:
        return _kMuted;
    }
  }

  void _showNotificationDetail(NotificationModel notification) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 22, 22, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Handle
              Center(
                child: Container(
                  width: 40, height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFDDD0C2),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Container(
                    width: 52, height: 52,
                    decoration: BoxDecoration(
                      color: _colorForType(notification.type)
                          .withOpacity(0.1),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(_iconForType(notification.type),
                        color: _colorForType(notification.type), size: 24),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(notification.title,
                        style: const TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w900,
                            color: _kInk)),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(formatNotificationDate(notification.createdAt),
                  style: const TextStyle(
                      fontSize: 12.5,
                      color: _kMuted,
                      fontWeight: FontWeight.w600)),
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: _kCreamBg,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: _kBorder),
                ),
                child: Text(notification.message,
                    style: const TextStyle(
                        fontSize: 14.5, height: 1.5, color: _kInk)),
              ),
              if (notification.actionUrl != null) ...[
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(ctx);
                      _handleActionUrl(notification.actionUrl!);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _kBrown,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16)),
                      elevation: 0,
                    ),
                    child: const Text('Lihat Detail',
                        style: TextStyle(
                            fontWeight: FontWeight.w800, fontSize: 15)),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  void _handleActionUrl(String actionUrl) {
    final route = switch (actionUrl) {
      '/consultations' => '/consultation',
      '/surveys' => '/buyer-survey-requests',
      '/purchases' => '/purchase-status',
      _ => actionUrl,
    };
    const knownRoutes = {
      '/consultation',
      '/buyer-survey-requests',
      '/purchase-status',
      '/home',
    };
    if (knownRoutes.contains(route)) {
      Navigator.pushNamed(context, route);
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Detail notifikasi sudah dibuka')));
  }

  // ─── Build ─────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width >= 700;
    return isWide ? _buildWideLayout() : _buildNarrowLayout();
  }

  // ══════════════════════════════════════════════════════════════════════════
  //  NARROW  (mobile)
  // ══════════════════════════════════════════════════════════════════════════
  Widget _buildNarrowLayout() {
    return Scaffold(
      backgroundColor: _kCreamBg,
      appBar: AppBar(
        backgroundColor: _kCreamBg,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: Icon(
            _isSearching ? Icons.close : Icons.arrow_back_ios_new_rounded,
            color: _kInk,
            size: 20,
          ),
          onPressed:
              _isSearching ? _toggleSearch : () => Navigator.pop(context),
        ),
        title: _isSearching
            ? TextField(
                controller: _searchController,
                focusNode: _searchFocus,
                autofocus: true,
                textInputAction: TextInputAction.search,
                onSubmitted: _submitSearch,
                style: const TextStyle(color: _kInk, fontSize: 15),
                decoration: const InputDecoration(
                  hintText: 'Cari notifikasi...',
                  hintStyle: TextStyle(color: _kMuted),
                  border: InputBorder.none,
                ),
              )
            : const Text('Notifikasi',
                style: TextStyle(
                    color: _kInk,
                    fontWeight: FontWeight.w900,
                    fontSize: 20)),
        centerTitle: !_isSearching,
        actions: [
          IconButton(
            icon: const Icon(Icons.search_rounded, color: _kInk),
            onPressed:
                _isSearching ? () => _submitSearch(_searchController.text) : _toggleSearch,
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refreshPage,
        color: _kBrown,
        child: _isLocaleReady
            ? _buildNarrowBody()
            : const Center(child: CircularProgressIndicator()),
      ),
    );
  }

  Widget _buildNarrowBody() {
    final unread = _notifications.where((n) => !n.isRead).length;
    final read   = _notifications.length - unread;

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: [
        // Stats row
        _StatsRow(
          total: _notifications.length,
          unread: unread,
          read: read,
        ),
        const SizedBox(height: 14),

        // Permission prompt
        if (_shouldShowPermissionPrompt) ...[
          _PermissionCard(
            onAccept: _requestNotificationPermission,
            onDismiss: _dismissPermissionPrompt,
          ),
          const SizedBox(height: 14),
        ],

        // Content
        if (_isLoading)
          const _LoadingCard()
        else if (_errorMessage != null)
          _EmptyState(
            icon: Icons.error_outline_rounded,
            title: 'Gagal memuat notifikasi',
            message: _errorMessage!,
            actionLabel: 'Coba lagi',
            onPressed: _loadNotifications,
          )
        else if (_notifications.isEmpty)
          _EmptyState(
            icon: _searchController.text.trim().isNotEmpty
                ? Icons.search_off_rounded
                : Icons.notifications_off_outlined,
            title: _searchController.text.trim().isNotEmpty
                ? 'Notifikasi tidak ditemukan'
                : 'Belum ada notifikasi',
            message: _searchController.text.trim().isNotEmpty
                ? 'Coba kata kunci lain.'
                : 'Semua pembaruan dari sistem akan muncul di sini.',
          )
        else
          _buildGroupedList(),
      ],
    );
  }

  Widget _buildGroupedList() {
    final groups = _groupByDay(_notifications);
    final widgets = <Widget>[];

    // Track flat index for delete
    int flatIndex = 0;
    for (final entry in groups.entries) {
      widgets.add(_DayHeader(label: entry.key));
      widgets.add(const SizedBox(height: 10));
      for (int i = 0; i < entry.value.length; i++) {
        final item = entry.value[i];
        final currentFlatIndex = flatIndex;
        widgets.add(
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Dismissible(
              key: ValueKey(item.id),
              direction: DismissDirection.endToStart,
              background: _DismissBackground(),
              onDismissed: (_) => _deleteNotification(currentFlatIndex),
              child: _NotificationCard(
                notification: item,
                icon: _iconForType(item.type),
                iconColor: _colorForType(item.type),
                onTap: () => _openNotification(item),
              ),
            ),
          ),
        );
        flatIndex++;
      }
      widgets.add(const SizedBox(height: 6));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: widgets,
    );
  }

  // ══════════════════════════════════════════════════════════════════════════
  //  WIDE  (web / tablet)
  // ══════════════════════════════════════════════════════════════════════════
  Widget _buildWideLayout() {
    return Scaffold(
      backgroundColor: _kCreamBg,
      body: SafeArea(
        child: _isLocaleReady
            ? _buildWideBody()
            : const Center(child: CircularProgressIndicator()),
      ),
    );
  }

  Widget _buildWideBody() {
    final unread = _notifications.where((n) => !n.isRead).length;
    final read   = _notifications.length - unread;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── Top header bar ──────────────────────────────────────────────────
        Container(
          padding: const EdgeInsets.fromLTRB(32, 24, 32, 20),
          decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(bottom: BorderSide(color: _kBorder)),
          ),
          child: Row(
            children: [
              // Back
              Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () => Navigator.maybePop(context),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    width: 40, height: 40,
                    decoration: BoxDecoration(
                      border: Border.all(color: _kBorder),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.arrow_back_ios_new_rounded,
                        size: 16, color: _kInk),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Notifikasi',
                      style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w900,
                          color: _kInk)),
                  Text('Tetap update dengan informasi terbaru',
                      style: TextStyle(
                          fontSize: 13, color: _kMuted, fontWeight: FontWeight.w500)),
                ],
              ),
              const Spacer(),
              // Search field
              SizedBox(
                width: 280,
                height: 42,
                child: TextField(
                  controller: _searchController,
                  textInputAction: TextInputAction.search,
                  onSubmitted: _submitSearch,
                  style: const TextStyle(fontSize: 13.5, color: _kInk),
                  decoration: InputDecoration(
                    hintText: 'Cari notifikasi...',
                    hintStyle: const TextStyle(color: _kMuted, fontSize: 13.5),
                    prefixIcon: const Icon(Icons.search_rounded,
                        color: _kMuted, size: 18),
                    filled: true,
                    fillColor: _kCreamBg,
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 0),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: _kBorder),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: _kBorder),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide:
                          const BorderSide(color: _kBrownLight, width: 1.5),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              // Refresh
              Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: _refreshPage,
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    width: 42, height: 42,
                    decoration: BoxDecoration(
                      border: Border.all(color: _kBorder),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.refresh_rounded,
                        color: _kInk, size: 20),
                  ),
                ),
              ),
            ],
          ),
        ),

        // ── Body ────────────────────────────────────────────────────────────
        Expanded(
          child: RefreshIndicator(
            onRefresh: _refreshPage,
            color: _kBrown,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(32, 24, 32, 40),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Stats cards
                  Row(
                    children: [
                      _WideStatCard(
                        icon: Icons.notifications_rounded,
                        iconColor: _kBrown,
                        iconBg: _kCreamCard,
                        label: 'Total Notifikasi',
                        sublabel: 'Semua notifikasi yang masuk',
                        value: '${_notifications.length}',
                      ),
                      const SizedBox(width: 14),
                      _WideStatCard(
                        icon: Icons.mark_email_unread_rounded,
                        iconColor: const Color(0xFFD97706),
                        iconBg: const Color(0xFFFFF4DC),
                        label: 'Belum dibaca',
                        sublabel: 'Notifikasi yang belum dibaca',
                        value: '$unread',
                      ),
                      const SizedBox(width: 14),
                      _WideStatCard(
                        icon: Icons.check_circle_rounded,
                        iconColor: const Color(0xFF059669),
                        iconBg: const Color(0xFFE6F7F1),
                        label: 'Sudah dibaca',
                        sublabel: 'Notifikasi yang sudah dibaca',
                        value: '$read',
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),

                  // Permission prompt
                  if (_shouldShowPermissionPrompt) ...[
                    _WidePermissionCard(
                      onAccept: _requestNotificationPermission,
                      onDismiss: _dismissPermissionPrompt,
                    ),
                    const SizedBox(height: 22),
                  ],

                  // Content
                  if (_isLoading)
                    const _LoadingCard()
                  else if (_errorMessage != null)
                    _EmptyState(
                      icon: Icons.error_outline_rounded,
                      title: 'Gagal memuat notifikasi',
                      message: _errorMessage!,
                      actionLabel: 'Coba lagi',
                      onPressed: _loadNotifications,
                    )
                  else if (_notifications.isEmpty)
                    _EmptyState(
                      icon: _searchController.text.trim().isNotEmpty
                          ? Icons.search_off_rounded
                          : Icons.notifications_off_outlined,
                      title: _searchController.text.trim().isNotEmpty
                          ? 'Notifikasi tidak ditemukan'
                          : 'Belum ada notifikasi',
                      message: _searchController.text.trim().isNotEmpty
                          ? 'Coba kata kunci lain.'
                          : 'Semua pembaruan dari sistem akan muncul di sini.',
                    )
                  else
                    _buildWideGroupedList(),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildWideGroupedList() {
    final groups = _groupByDay(_notifications);
    final widgets = <Widget>[];

    int flatIndex = 0;
    for (final entry in groups.entries) {
      widgets.add(_DayHeader(label: entry.key, isWide: true));
      widgets.add(const SizedBox(height: 12));
      for (int i = 0; i < entry.value.length; i++) {
        final item = entry.value[i];
        final currentFlatIndex = flatIndex;
        widgets.add(
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Dismissible(
              key: ValueKey(item.id),
              direction: DismissDirection.endToStart,
              background: _DismissBackground(),
              onDismissed: (_) => _deleteNotification(currentFlatIndex),
              child: _NotificationCard(
                notification: item,
                icon: _iconForType(item.type),
                iconColor: _colorForType(item.type),
                onTap: () => _openNotification(item),
                isWide: true,
              ),
            ),
          ),
        );
        flatIndex++;
      }
      widgets.add(const SizedBox(height: 10));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: widgets,
    );
  }
}

// ─── Stats Row (mobile) ───────────────────────────────────────────────────────
class _StatsRow extends StatelessWidget {
  final int total;
  final int unread;
  final int read;

  const _StatsRow({
    required this.total,
    required this.unread,
    required this.read,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _StatPill(
            icon: Icons.notifications_rounded,
            iconColor: _kBrown,
            iconBg: _kCreamCard,
            label: 'Total',
            value: '$total',
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _StatPill(
            icon: Icons.mark_email_unread_rounded,
            iconColor: const Color(0xFFD97706),
            iconBg: const Color(0xFFFFF4DC),
            label: 'Belum dibaca',
            value: '$unread',
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _StatPill(
            icon: Icons.check_circle_rounded,
            iconColor: const Color(0xFF059669),
            iconBg: const Color(0xFFE6F7F1),
            label: 'Dibaca',
            value: '$read',
          ),
        ),
      ],
    );
  }
}

class _StatPill extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final String label;
  final String value;

  const _StatPill({
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _kBorder),
        boxShadow: const [
          BoxShadow(color: Color(0x0A000000), blurRadius: 10, offset: Offset(0, 4))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34, height: 34,
            decoration: BoxDecoration(
              color: iconBg, borderRadius: BorderRadius.circular(10)),
            child: Icon(icon, color: iconColor, size: 17),
          ),
          const SizedBox(height: 10),
          Text(value,
              style: const TextStyle(
                  fontSize: 22, fontWeight: FontWeight.w900, color: _kInk)),
          const SizedBox(height: 2),
          Text(label,
              style: const TextStyle(
                  fontSize: 11, fontWeight: FontWeight.w600, color: _kMuted)),
        ],
      ),
    );
  }
}

// ─── Wide stat card (web) ─────────────────────────────────────────────────────
class _WideStatCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final String label;
  final String sublabel;
  final String value;

  const _WideStatCard({
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.label,
    required this.sublabel,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: _kBorder),
          boxShadow: const [
            BoxShadow(
                color: Color(0x08000000), blurRadius: 12, offset: Offset(0, 4))
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 52, height: 52,
              decoration: BoxDecoration(
                color: iconBg, borderRadius: BorderRadius.circular(16)),
              child: Icon(icon, color: iconColor, size: 24),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(value,
                      style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w900,
                          color: _kInk)),
                  Text(label,
                      style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                          color: _kInk)),
                  const SizedBox(height: 2),
                  Text(sublabel,
                      style: const TextStyle(
                          fontSize: 11.5,
                          color: _kMuted,
                          fontWeight: FontWeight.w500)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Permission Card (mobile) ─────────────────────────────────────────────────
class _PermissionCard extends StatelessWidget {
  final VoidCallback onAccept;
  final VoidCallback onDismiss;

  const _PermissionCard({required this.onAccept, required this.onDismiss});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: _kBorder),
        boxShadow: const [
          BoxShadow(
              color: Color(0x0A000000), blurRadius: 14, offset: Offset(0, 5))
        ],
      ),
      child: Column(
        children: [
          Container(
            width: 62, height: 62,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: _kCreamCard,
              border: Border.all(color: _kBrownLight, width: 1.5),
            ),
            child: const Icon(Icons.notifications_active_rounded,
                color: _kBrown, size: 28),
          ),
          const SizedBox(height: 12),
          const Text('Aktifkan notifikasi aplikasi',
              textAlign: TextAlign.center,
              style: TextStyle(
                  fontSize: 16, fontWeight: FontWeight.w900, color: _kInk)),
          const SizedBox(height: 6),
          const Text(
            'Agar tidak ketinggalan update pesanan, konsultasi, survei, dan informasi platform.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12.5, height: 1.4, color: _kMuted),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: onDismiss,
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: _kBorder),
                    foregroundColor: _kMuted,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                  ),
                  child: const Text('Nanti',
                      style: TextStyle(fontWeight: FontWeight.w800)),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: ElevatedButton(
                  onPressed: onAccept,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _kBrown,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                  ),
                  child: const Text('Aktifkan Sekarang',
                      style: TextStyle(fontWeight: FontWeight.w800)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─── Permission Card (web wide) ───────────────────────────────────────────────
class _WidePermissionCard extends StatelessWidget {
  final VoidCallback onAccept;
  final VoidCallback onDismiss;

  const _WidePermissionCard(
      {required this.onAccept, required this.onDismiss});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFF0C97A)),
        boxShadow: const [
          BoxShadow(
              color: Color(0x08000000), blurRadius: 12, offset: Offset(0, 4))
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 56, height: 56,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: _kCreamCard,
              border: Border.all(color: _kBrownLight, width: 1.5),
            ),
            child: const Icon(Icons.notifications_active_rounded,
                color: _kBrown, size: 26),
          ),
          const SizedBox(width: 16),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Aktifkan notifikasi aplikasi',
                    style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w900,
                        color: _kInk)),
                SizedBox(height: 3),
                Text(
                  'Dapatkan update terbaru seputar pesanan, promo, chat, dan informasi penting lainnya.',
                  style: TextStyle(
                      fontSize: 12.5, color: _kMuted, height: 1.35),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          OutlinedButton(
            onPressed: onDismiss,
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: _kBorder),
              foregroundColor: _kMuted,
              padding:
                  const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text('Nanti',
                style: TextStyle(fontWeight: FontWeight.w700)),
          ),
          const SizedBox(width: 10),
          ElevatedButton(
            onPressed: onAccept,
            style: ElevatedButton.styleFrom(
              backgroundColor: _kBrown,
              foregroundColor: Colors.white,
              elevation: 0,
              padding:
                  const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text('Aktifkan Sekarang',
                style: TextStyle(fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }
}

// ─── Day Group Header ─────────────────────────────────────────────────────────
class _DayHeader extends StatelessWidget {
  final String label;
  final bool isWide;

  const _DayHeader({required this.label, this.isWide = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: isWide ? 0 : 4, bottom: 2),
      child: Row(
        children: [
          Text(label,
              style: TextStyle(
                fontSize: isWide ? 16 : 14,
                fontWeight: FontWeight.w900,
                color: _kInk,
              )),
          const SizedBox(width: 10),
          Expanded(
            child: Container(height: 1, color: _kBorder),
          ),
        ],
      ),
    );
  }
}

// ─── Notification Card ────────────────────────────────────────────────────────
class _NotificationCard extends StatelessWidget {
  final NotificationModel notification;
  final IconData icon;
  final Color iconColor;
  final VoidCallback onTap;
  final bool isWide;

  const _NotificationCard({
    required this.notification,
    required this.icon,
    required this.iconColor,
    required this.onTap,
    this.isWide = false,
  });

  @override
  Widget build(BuildContext context) {
    final isUnread = !notification.isRead;

    return Material(
      color: isUnread ? const Color(0xFFFFFAF4) : Colors.white,
      borderRadius: BorderRadius.circular(isWide ? 16 : 18),
      child: InkWell(
        borderRadius: BorderRadius.circular(isWide ? 16 : 18),
        onTap: onTap,
        child: Container(
          padding: EdgeInsets.all(isWide ? 16 : 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(isWide ? 16 : 18),
            border: Border.all(
              color: isUnread
                  ? const Color(0xFFF0C97A)
                  : _kBorder,
              width: isUnread ? 1.5 : 1,
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Avatar / icon
              Container(
                width: isWide ? 46 : 50,
                height: isWide ? 46 : 50,
                decoration: BoxDecoration(
                  color: iconColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(isWide ? 12 : 14),
                ),
                child: _NotificationAvatar(
                  notification: notification,
                  icon: icon,
                  iconColor: iconColor,
                ),
              ),
              SizedBox(width: isWide ? 14 : 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(notification.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontWeight: isUnread
                                    ? FontWeight.w900
                                    : FontWeight.w700,
                                fontSize: isWide ? 14.5 : 15,
                                color: _kInk,
                              )),
                        ),
                        if (isUnread)
                          Container(
                            width: 8, height: 8,
                            margin: const EdgeInsets.only(left: 8),
                            decoration: const BoxDecoration(
                              color: _kBrownLight,
                              shape: BoxShape.circle,
                            ),
                          ),
                        const SizedBox(width: 8),
                        Text(_shortDate(notification.createdAt),
                            style: const TextStyle(
                                fontSize: 11.5,
                                color: _kMuted,
                                fontWeight: FontWeight.w600)),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(notification.message,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontSize: 13,
                            height: 1.35,
                            color: _kMuted,
                            fontWeight: FontWeight.w500)),
                    if (isWide) ...[
                      const SizedBox(height: 6),
                      Text(formatNotificationDate(notification.createdAt),
                          style: const TextStyle(
                              fontSize: 11.5,
                              color: _kMuted,
                              fontWeight: FontWeight.w500)),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 4),
              Icon(Icons.chevron_right_rounded,
                  color: _kMuted.withOpacity(0.5), size: 20),
            ],
          ),
        ),
      ),
    );
  }
}

class _NotificationAvatar extends StatelessWidget {
  final NotificationModel notification;
  final IconData icon;
  final Color iconColor;

  const _NotificationAvatar({
    required this.notification,
    required this.icon,
    required this.iconColor,
  });

  String? _safeUrl(String? v) {
    final uri = Uri.tryParse(v ?? '');
    if (uri == null || !uri.hasScheme) return null;
    return (uri.scheme == 'http' || uri.scheme == 'https') ? v : null;
  }

  @override
  Widget build(BuildContext context) {
    final url = _safeUrl(notification.imageUrl);
    if (url != null && url.isNotEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Image.network(url,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) =>
                Icon(icon, color: iconColor, size: 22)),
      );
    }
    return Icon(icon, color: iconColor, size: 22);
  }
}

// ─── Dismiss background ───────────────────────────────────────────────────────
class _DismissBackground extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Align(
        alignment: Alignment.centerRight,
        child: Container(
          width: 80,
          decoration: BoxDecoration(
            color: _kRed,
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Center(
            child: Icon(Icons.delete_outline_rounded, color: Colors.white),
          ),
        ),
      ),
    );
  }
}

// ─── Loading card ─────────────────────────────────────────────────────────────
class _LoadingCard extends StatelessWidget {
  const _LoadingCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 36),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _kBorder),
      ),
      child: const Center(
          child: CircularProgressIndicator(color: _kBrown)),
    );
  }
}

// ─── Empty state ──────────────────────────────────────────────────────────────
class _EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onPressed;

  const _EmptyState({
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _kBorder),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 64, color: const Color(0xFFD4C4B0)),
          const SizedBox(height: 16),
          Text(title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: _kInk)),
          const SizedBox(height: 8),
          Text(message,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13.5, color: _kMuted)),
          if (actionLabel != null && onPressed != null) ...[
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: onPressed,
              style: ElevatedButton.styleFrom(
                backgroundColor: _kBrown,
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(
                    horizontal: 28, vertical: 12),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
              ),
              child: Text(actionLabel!,
                  style: const TextStyle(fontWeight: FontWeight.w800)),
            ),
          ],
        ],
      ),
    );
  }
}