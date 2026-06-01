import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../models/notification_model.dart';
import '../../services/notification_service.dart';

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  final NotificationService _notificationService = NotificationService();
  final TextEditingController _searchController = TextEditingController();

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
    super.dispose();
  }

  Future<void> _preparePage() async {
    await initializeDateFormatting('id_ID');
    if (!mounted) return;

    setState(() {
      _isLocaleReady = true;
    });

    await _loadNotificationPermissionStatus();
    await _loadNotifications();
  }

  Future<void> _loadNotificationPermissionStatus() async {
    final status = await Permission.notification.status;
    if (!mounted) return;

    setState(() {
      _notificationPermissionStatus = status;
      if (status.isGranted) {
        _dismissedPermissionPrompt = false;
      }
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
        _notifications = _notificationService.parseNotifications(response.body);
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

    final response = await _notificationService.deleteNotification(
      notification.id,
    );
    if (!mounted) return;

    if (response.statusCode >= 200 && response.statusCode < 300) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('${notification.title} dihapus')));
      return;
    }

    setState(() {
      _notifications = List<NotificationModel>.from(_notifications)
        ..insert(index, notification);
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(_notificationService.parseMessage(response.body))),
    );
  }

  Future<void> _openNotification(NotificationModel notification) async {
    var selected = notification;
    final response = await _notificationService.markAsRead(notification.id);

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
    final status = _notificationPermissionStatus;
    if (_dismissedPermissionPrompt) return false;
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
      messenger.showSnackBar(
        const SnackBar(content: Text('Izin notifikasi aktif')),
      );
      return;
    }

    if (status.isPermanentlyDenied) {
      messenger.showSnackBar(
        SnackBar(
          content: const Text(
            'Izin notifikasi diblokir. Buka pengaturan aplikasi untuk mengaktifkannya.',
          ),
          action: SnackBarAction(label: 'Settings', onPressed: openAppSettings),
        ),
      );
      return;
    }

    messenger.showSnackBar(
      const SnackBar(content: Text('Izin notifikasi belum diberikan')),
    );
  }

  void _dismissPermissionPrompt() {
    setState(() {
      _dismissedPermissionPrompt = true;
    });
  }

  void _submitSearch(String value) {
    _loadNotifications(search: value);
  }

  void _toggleSearch() {
    setState(() {
      _isSearching = !_isSearching;
      if (!_isSearching) {
        _searchController.clear();
      }
    });

    if (!_isSearching) {
      _loadNotifications(search: '');
    }
  }

  String _formatDate(String? value) {
    return formatNotificationDate(value);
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

  void _showNotificationDetail(NotificationModel notification) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    showModalBottomSheet(
      context: context,
      backgroundColor: isDark ? Colors.grey[900] : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: const Color(0xFFFDD096).withValues(alpha: 0.45),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(
                        _iconForType(notification.type),
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        notification.title,
                        style: TextStyle(
                          fontFamily: 'TomatoGrotesk',
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: isDark ? Colors.white : Colors.black,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  _formatDate(notification.createdAt),
                  style: TextStyle(
                    fontFamily: 'TomatoGrotesk',
                    color: isDark ? Colors.grey[400] : Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  notification.message,
                  style: TextStyle(
                    fontFamily: 'TomatoGrotesk',
                    fontSize: 15,
                    height: 1.45,
                    color: isDark ? Colors.grey[100] : Colors.black87,
                  ),
                ),
                if (notification.actionUrl != null) ...[
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(ctx);
                        _handleActionUrl(notification.actionUrl!);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFDD096),
                        foregroundColor: Colors.black,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: const Text(
                        'Lihat Detail',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  void _handleActionUrl(String actionUrl) {
    final route = switch (actionUrl) {
      '/consultations' => '/consultation',
      '/surveys' => '/buyer-survey-requests',
      '/purchases' => '/purchase-status',
      _ => actionUrl,
    };
    final knownRoutes = <String>{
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
      const SnackBar(content: Text('Detail notifikasi sudah dibuka')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark
          ? const Color(0xFF1F1A15)
          : const Color(0xFFFFF6EC),
      appBar: AppBar(
        backgroundColor: isDark
            ? const Color(0xFF1F1A15)
            : const Color(0xFFFFF6EC),
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            _isSearching ? Icons.close : Icons.arrow_back_ios_new,
            color: isDark ? Colors.white : Colors.black,
          ),
          onPressed: _isSearching
              ? _toggleSearch
              : () => Navigator.pop(context),
        ),
        title: _isSearching
            ? TextField(
                controller: _searchController,
                autofocus: true,
                textInputAction: TextInputAction.search,
                onSubmitted: _submitSearch,
                style: TextStyle(
                  fontFamily: 'TomatoGrotesk',
                  color: isDark ? Colors.white : Colors.black,
                ),
                decoration: InputDecoration(
                  hintText: 'Cari notifikasi...',
                  hintStyle: TextStyle(
                    color: isDark ? Colors.grey[500] : Colors.grey[500],
                  ),
                  border: InputBorder.none,
                ),
              )
            : Text(
                'Notifikasi',
                style: TextStyle(
                  fontFamily: 'TomatoGrotesk',
                  color: isDark ? Colors.white : Colors.black,
                  fontWeight: FontWeight.w600,
                  fontSize: 20,
                ),
              ),
        centerTitle: !_isSearching,
        actions: [
          IconButton(
            icon: Icon(
              _isSearching ? Icons.search : Icons.search,
              color: isDark ? Colors.white : Colors.black,
            ),
            onPressed: _isSearching
                ? () => _submitSearch(_searchController.text)
                : _toggleSearch,
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refreshPage,
        child: Stack(
          children: [
            const Positioned.fill(child: _NotificationsBackground()),
            _buildBody(isDark),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(bool isDark) {
    if (!_isLocaleReady) {
      return const Center(child: CircularProgressIndicator());
    }

    final unreadCount = _notifications.where((item) => !item.isRead).length;

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
      children: [
        _NotificationsHeroCard(
          totalCount: _notifications.length,
          unreadCount: unreadCount,
          isDark: isDark,
        ),
        const SizedBox(height: 14),
        if (_shouldShowPermissionPrompt) ...[
          _PermissionPromptCard(
            isDark: isDark,
            onAccept: _requestNotificationPermission,
            onDismiss: _dismissPermissionPrompt,
          ),
          const SizedBox(height: 14),
        ],
        if (_isLoading)
          const _InlineLoadingCard()
        else if (_errorMessage != null)
          _EmptyState(
            icon: Icons.error_outline,
            title: 'Gagal memuat notifikasi',
            message: _errorMessage!,
            isDark: isDark,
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
            isDark: isDark,
          )
        else ...[
          _SectionHeader(
            title: 'Terbaru',
            subtitle: unreadCount == 0
                ? 'Semua notifikasi sudah dibaca'
                : '$unreadCount belum dibaca',
          ),
          const SizedBox(height: 10),
          ..._buildNotificationCards(isDark),
        ],
      ],
    );
  }

  List<Widget> _buildNotificationCards(bool isDark) {
    return List<Widget>.generate(_notifications.length, (index) {
      final item = _notifications[index];
      final isLast = index == _notifications.length - 1;

      return Padding(
        padding: EdgeInsets.only(bottom: isLast ? 0 : 12),
        child: Dismissible(
          key: ValueKey(item.id),
          direction: DismissDirection.endToStart,
          background: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Align(
              alignment: Alignment.centerRight,
              child: Container(
                width: 88,
                decoration: BoxDecoration(
                  color: const Color(0xFFE96868),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: const Center(
                  child: Icon(
                    Icons.delete_outline_rounded,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
          onDismissed: (_) => _deleteNotification(index),
          child: _NotificationCard(
            notification: item,
            isDark: isDark,
            icon: _iconForType(item.type),
            onTap: () => _openNotification(item),
          ),
        ),
      );
    });
  }
}

class _NotificationAvatar extends StatelessWidget {
  final NotificationModel notification;
  final bool isDark;
  final IconData icon;

  const _NotificationAvatar({
    required this.notification,
    required this.isDark,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final imageUrl = _safeImageUrl(notification.imageUrl);

    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          color: isDark ? Colors.grey[800] : Colors.grey[200],
        ),
        child: imageUrl != null && imageUrl.isNotEmpty
            ? Image.network(
                imageUrl,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) =>
                    _FallbackIcon(isDark: isDark, icon: icon),
              )
            : _FallbackIcon(isDark: isDark, icon: icon),
      ),
    );
  }

  String? _safeImageUrl(String? value) {
    final uri = Uri.tryParse(value ?? '');
    if (uri == null || !uri.hasScheme) {
      return null;
    }
    return uri.scheme == 'http' || uri.scheme == 'https'
        ? uri.toString()
        : null;
  }
}

class _NotificationsBackground extends StatelessWidget {
  const _NotificationsBackground();

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFFFF7EF), Color(0xFFFFF3E5)],
          ),
        ),
        child: Stack(
          children: [
            Positioned(
              top: -40,
              right: -26,
              child: Container(
                width: 140,
                height: 140,
                decoration: BoxDecoration(
                  color: const Color(0xFFFDD096).withValues(alpha: 0.18),
                  shape: BoxShape.circle,
                ),
              ),
            ),
            Positioned(
              top: 160,
              left: -50,
              child: Container(
                width: 160,
                height: 160,
                decoration: BoxDecoration(
                  color: const Color(0xFF8B4F1F).withValues(alpha: 0.08),
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NotificationsHeroCard extends StatelessWidget {
  final int totalCount;
  final int unreadCount;
  final bool isDark;

  const _NotificationsHeroCard({
    required this.totalCount,
    required this.unreadCount,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final titleColor = isDark ? Colors.white : const Color(0xFF1F1A15);
    final subtitleColor = isDark ? Colors.grey[300] : const Color(0xFF6A5948);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF2D241D) : Colors.white,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(
          color: isDark ? const Color(0xFF47392E) : const Color(0xFFE7D9C8),
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0F8C4E1F),
            blurRadius: 20,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF1DD),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: const Icon(
                  Icons.notifications_rounded,
                  color: Color(0xFF8C4E1F),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Notifikasi',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        color: titleColor,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Pembaruan pesanan, konsultasi, survei, dan promosi.',
                      style: TextStyle(
                        fontSize: 12.8,
                        height: 1.35,
                        color: subtitleColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _StatPill(label: 'Total', value: '$totalCount'),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _StatPill(label: 'Belum dibaca', value: '$unreadCount'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PermissionPromptCard extends StatelessWidget {
  final bool isDark;
  final VoidCallback onAccept;
  final VoidCallback onDismiss;

  const _PermissionPromptCard({
    required this.isDark,
    required this.onAccept,
    required this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    final titleColor = isDark ? Colors.white : const Color(0xFF1F1A15);
    final subtitleColor = isDark ? Colors.grey[300] : const Color(0xFF6A5948);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF2D241D) : Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isDark ? const Color(0xFF47392E) : const Color(0xFFE7D9C8),
        ),
      ),
      child: Column(
        children: [
          Container(
            width: 68,
            height: 68,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFFFFF1DD),
              border: Border.all(color: const Color(0xFFF0A23A), width: 1.5),
            ),
            child: const Icon(
              Icons.notifications_active_rounded,
              color: Color(0xFF8C4E1F),
              size: 32,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Aktifkan notifikasi aplikasi',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'TomatoGrotesk',
              fontSize: 18,
              fontWeight: FontWeight.w900,
              color: titleColor,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Agar Anda tidak ketinggalan update pesanan, konsultasi, survei, dan informasi platform.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'TomatoGrotesk',
              fontSize: 13.5,
              height: 1.4,
              color: subtitleColor,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: onAccept,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFDD096),
                foregroundColor: Colors.black,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: const Text(
                'Aktifkan Sekarang',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            height: 46,
            child: OutlinedButton(
              onPressed: onDismiss,
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Color(0xFFE2D1BD)),
                foregroundColor: const Color(0xFF6A5948),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: const Text(
                'Nanti',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

String formatNotificationDate(String? value) {
  final raw = value?.trim();
  if (raw == null || raw.isEmpty) return '-';

  try {
    return DateFormat('d MMMM y, HH:mm', 'id_ID').format(DateTime.parse(raw));
  } catch (_) {
    return raw;
  }
}

class _StatPill extends StatelessWidget {
  final String label;
  final String value;

  const _StatPill({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF7EE),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFEBD7BE)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w900,
              color: Color(0xFF1F1A15),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: Color(0xFF6A5948),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final String subtitle;

  const _SectionHeader({required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF1F1A15),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF6A5948),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 48),
        ],
      ),
    );
  }
}

class _NotificationCard extends StatelessWidget {
  final NotificationModel notification;
  final bool isDark;
  final IconData icon;
  final VoidCallback onTap;

  const _NotificationCard({
    required this.notification,
    required this.isDark,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isDark ? const Color(0xFF2D241D) : Colors.white,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: isDark ? const Color(0xFF47392E) : const Color(0xFFE7D9C8),
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _NotificationAvatar(
                notification: notification,
                isDark: isDark,
                icon: icon,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            notification.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: 'TomatoGrotesk',
                              fontWeight: notification.isRead
                                  ? FontWeight.w600
                                  : FontWeight.w900,
                              fontSize: 15.5,
                              color: isDark ? Colors.white : Colors.black,
                            ),
                          ),
                        ),
                        if (!notification.isRead)
                          Container(
                            width: 8,
                            height: 8,
                            margin: const EdgeInsets.only(left: 8),
                            decoration: const BoxDecoration(
                              color: Color(0xFFF0A23A),
                              shape: BoxShape.circle,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      notification.message,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: 'TomatoGrotesk',
                        fontSize: 13.3,
                        height: 1.35,
                        color: isDark
                            ? Colors.grey[300]
                            : const Color(0xFF6A5948),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(
                          Icons.schedule_rounded,
                          size: 14,
                          color: isDark ? Colors.grey[500] : Colors.grey[500],
                        ),
                        const SizedBox(width: 4),
                        Text(
                          formatNotificationDate(notification.createdAt),
                          style: TextStyle(
                            fontFamily: 'TomatoGrotesk',
                            color: isDark ? Colors.grey[500] : Colors.grey[600],
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const Spacer(),
                        Icon(
                          Icons.chevron_right_rounded,
                          color: isDark ? Colors.grey[600] : Colors.grey[400],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InlineLoadingCard extends StatelessWidget {
  const _InlineLoadingCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 28),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFE7D9C8)),
      ),
      child: const Center(child: CircularProgressIndicator()),
    );
  }
}

class _FallbackIcon extends StatelessWidget {
  final bool isDark;
  final IconData icon;

  const _FallbackIcon({required this.isDark, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Icon(
      icon,
      color: isDark ? Colors.grey[600] : Colors.grey[500],
      size: 28,
    );
  }
}

class _EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  final bool isDark;
  final String? actionLabel;
  final VoidCallback? onPressed;

  const _EmptyState({
    required this.icon,
    required this.title,
    required this.message,
    required this.isDark,
    this.actionLabel,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 80,
              color: isDark ? Colors.grey[600] : Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: TextStyle(
                fontFamily: 'TomatoGrotesk',
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: isDark ? Colors.grey[400] : Colors.grey[600],
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              message,
              style: TextStyle(
                fontFamily: 'TomatoGrotesk',
                fontSize: 14,
                color: isDark ? Colors.grey[500] : Colors.grey[500],
              ),
              textAlign: TextAlign.center,
            ),
            if (actionLabel != null && onPressed != null) ...[
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: onPressed,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFDD096),
                  foregroundColor: Colors.black,
                ),
                child: Text(actionLabel!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
