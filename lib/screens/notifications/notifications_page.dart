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

  bool _permissionShown = false;
  bool _isLoading = true;
  bool _isLocaleReady = false;
  bool _isSearching = false;
  String? _errorMessage;
  List<NotificationModel> _notifications = const [];

  @override
  void initState() {
    super.initState();
    _preparePage();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _showPermissionSheetIfNeeded();
    });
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

    await _loadNotifications();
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

  Future<void> _showPermissionSheetIfNeeded() async {
    if (_permissionShown) return;

    final status = await Permission.notification.status;
    if (!mounted || status.isGranted) return;

    _permissionShown = true;
    _showPermissionSheet(context);
  }

  Future<void> _requestNotificationPermission(BuildContext sheetContext) async {
    final status = await Permission.notification.request();
    if (!mounted) return;

    Navigator.pop(sheetContext);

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
    final raw = value?.trim();
    if (raw == null || raw.isEmpty) return '-';

    try {
      return DateFormat('d MMMM y, HH:mm', 'id_ID').format(DateTime.parse(raw));
    } catch (_) {
      return raw;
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
      backgroundColor: isDark ? Colors.grey[900] : Colors.white,
      appBar: AppBar(
        backgroundColor: isDark ? Colors.grey[900] : Colors.white,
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
                'Notifications',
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
        onRefresh: _loadNotifications,
        child: _buildBody(isDark),
      ),
    );
  }

  Widget _buildBody(bool isDark) {
    if (!_isLocaleReady || _isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          const SizedBox(height: 120),
          _EmptyState(
            icon: Icons.error_outline,
            title: 'Gagal memuat notifikasi',
            message: _errorMessage!,
            isDark: isDark,
            actionLabel: 'Coba lagi',
            onPressed: _loadNotifications,
          ),
        ],
      );
    }

    if (_notifications.isEmpty) {
      final hasSearch = _searchController.text.trim().isNotEmpty;
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          const SizedBox(height: 120),
          _EmptyState(
            icon: hasSearch
                ? Icons.search_off
                : Icons.notifications_off_outlined,
            title: hasSearch
                ? 'Notifikasi tidak ditemukan'
                : 'No Notifications',
            message: hasSearch
                ? 'Coba kata kunci lain.'
                : 'You\'re all caught up!',
            isDark: isDark,
          ),
        ],
      );
    }

    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: _notifications.length,
      separatorBuilder: (context, index) => Divider(
        height: 1,
        thickness: 1,
        color: isDark ? Colors.grey[800] : Colors.grey[200],
        indent: 88,
      ),
      itemBuilder: (context, index) {
        final item = _notifications[index];
        return Dismissible(
          key: ValueKey(item.id),
          direction: DismissDirection.endToStart,
          background: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Align(
              alignment: Alignment.centerRight,
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.black,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.delete_outline,
                  color: Colors.white,
                  size: 24,
                ),
              ),
            ),
          ),
          onDismissed: (_) => _deleteNotification(index),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 8,
            ),
            leading: _NotificationAvatar(
              notification: item,
              isDark: isDark,
              icon: _iconForType(item.type),
            ),
            title: Row(
              children: [
                Expanded(
                  child: Text(
                    item.title,
                    style: TextStyle(
                      fontFamily: 'TomatoGrotesk',
                      fontWeight: item.isRead
                          ? FontWeight.w500
                          : FontWeight.w800,
                      fontSize: 16,
                      color: isDark ? Colors.white : Colors.black,
                    ),
                  ),
                ),
                if (!item.isRead)
                  Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: Color(0xFFF0A23A),
                      shape: BoxShape.circle,
                    ),
                  ),
              ],
            ),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                _formatDate(item.createdAt),
                style: TextStyle(
                  fontFamily: 'TomatoGrotesk',
                  color: isDark ? Colors.grey[400] : Colors.grey[600],
                  fontSize: 13,
                ),
              ),
            ),
            trailing: Icon(
              Icons.chevron_right,
              color: isDark ? Colors.grey[600] : Colors.grey[400],
            ),
            onTap: () => _openNotification(item),
          ),
        );
      },
    );
  }

  void _showPermissionSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      isScrollControlled: false,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Align(
                  alignment: Alignment.centerRight,
                  child: IconButton(
                    visualDensity: VisualDensity.compact,
                    icon: const Icon(Icons.close, color: Colors.black),
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ),
                Container(
                  width: 76,
                  height: 76,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.red.shade400, width: 2),
                  ),
                  child: Icon(
                    Icons.notifications_none,
                    size: 38,
                    color: Colors.red.shade400,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Push Notifications',
                  style: TextStyle(fontSize: 21, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8),
                  child: Text(
                    'Stay informed with order updates, promotional offers, and platform communications.',
                    style: TextStyle(
                      color: Colors.black87,
                      fontSize: 14,
                      height: 1.3,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 46,
                  child: ElevatedButton(
                    onPressed: () => _requestNotificationPermission(ctx),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFFDD096),
                      foregroundColor: Colors.black,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Give Permission',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  height: 46,
                  child: OutlinedButton(
                    onPressed: () {
                      Navigator.pop(ctx);
                      Navigator.pop(context);
                    },
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Colors.black12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      foregroundColor: Colors.black,
                    ),
                    child: const Text(
                      'Later, Take Me Back',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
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
