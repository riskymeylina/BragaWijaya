import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';

import '../../models/consultation_request_model.dart';
import '../../services/consultation_service.dart';

class ManageConsultationsPage extends StatefulWidget {
  const ManageConsultationsPage({super.key});

  @override
  State<ManageConsultationsPage> createState() =>
      _ManageConsultationsPageState();
}

class _ManageConsultationsPageState extends State<ManageConsultationsPage> {
  final ConsultationService _consultationService = ConsultationService();
  final TextEditingController _searchController = TextEditingController();

  bool _isLoading = true;
  bool _isLocaleReady = false;
  bool _isSubmitting = false;
  String _selectedFilter = 'all';
  String _searchQuery = '';
  String? _errorMessage;
  List<ConsultationRequestModel> _consultations = const [];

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

    _searchController.addListener(() {
      if (!mounted) return;
      setState(() {
        _searchQuery = _searchController.text.trim().toLowerCase();
      });
    });

    setState(() => _isLocaleReady = true);
    await _loadConsultations();
  }

  Future<void> _loadConsultations() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final response = await _consultationService.getStaffConsultationRequests();
    if (!mounted) return;

    if (response.statusCode >= 200 && response.statusCode < 300) {
      setState(() {
        _consultations = _consultationService.parseConsultations(response.body);
        _isLoading = false;
      });
      return;
    }

    setState(() {
      _errorMessage = _consultationService.parseMessage(response.body);
      _isLoading = false;
    });
  }

  Future<void> _markResolved(ConsultationRequestModel consultation) async {
    setState(() => _isSubmitting = true);
    final response = await _consultationService.updateConsultationStatus(
      consultationId: consultation.id,
      status: 'resolved',
      staffNotes: consultation.staffNotes ?? 'Konsultasi diselesaikan staf.',
    );
    if (!mounted) return;
    setState(() => _isSubmitting = false);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(_consultationService.parseMessage(response.body))),
    );

    if (response.statusCode >= 200 && response.statusCode < 300) {
      await _loadConsultations();
    }
  }

  List<ConsultationRequestModel> get _visibleConsultations {
    final filtered = _consultations.where((consultation) {
      final matchesFilter = switch (_selectedFilter) {
        'unread' => consultation.unreadCount > 0,
        'read' => consultation.unreadCount == 0,
        'active' =>
          consultation.status != 'resolved' &&
              consultation.status != 'rejected',
        'resolved' => consultation.status == 'resolved',
        _ => true,
      };

      if (!matchesFilter) return false;
      if (_searchQuery.isEmpty) return true;

      final searchable = [
        consultation.buyerName,
        consultation.propertyTitle ?? '',
        consultation.topic,
        consultation.message,
        consultation.lastMessage ?? '',
      ].join(' ').toLowerCase();
      return searchable.contains(_searchQuery);
    }).toList();

    filtered.sort((a, b) => _sortDate(b).compareTo(_sortDate(a)));
    return filtered;
  }

  DateTime _sortDate(ConsultationRequestModel consultation) {
    return DateTime.tryParse(
          consultation.lastMessageAt ??
              consultation.updatedAt ??
              consultation.createdAt ??
              '',
        )?.toLocal() ??
        DateTime.fromMillisecondsSinceEpoch(0);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F3EC),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 18, 8),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.maybePop(context),
                    icon: const Icon(Icons.arrow_back_rounded),
                  ),
                  const SizedBox(width: 4),
                  const Expanded(
                    child: Text(
                      'Chat Konsultasi Konsumen',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF2F2318),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 4, 18, 10),
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'Cari nama konsumen...',
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: _searchQuery.isEmpty
                      ? null
                      : IconButton(
                          onPressed: _searchController.clear,
                          icon: const Icon(Icons.close_rounded),
                        ),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(999),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(18, 0, 18, 10),
              child: Row(
                children: [
                  _buildFilterChip('all', 'Semua'),
                  _buildFilterChip('unread', 'Belum dibaca'),
                  _buildFilterChip('read', 'Sudah dibaca'),
                  _buildFilterChip('active', 'Aktif'),
                  _buildFilterChip('resolved', 'Selesai'),
                ],
              ),
            ),
            if (_isSubmitting) const LinearProgressIndicator(minHeight: 2),
            Expanded(
              child: RefreshIndicator(
                onRefresh: _loadConsultations,
                child: _buildBody(),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF8F4E1E),
        foregroundColor: Colors.white,
        onPressed: _loadConsultations,
        child: const Icon(Icons.refresh_rounded),
      ),
    );
  }

  Widget _buildFilterChip(String value, String label) {
    final isActive = _selectedFilter == value;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilledButton.tonal(
        onPressed: () => setState(() => _selectedFilter = value),
        style: FilledButton.styleFrom(
          backgroundColor: isActive ? const Color(0xFF8F4E1E) : Colors.white,
          foregroundColor: isActive ? Colors.white : const Color(0xFF6C4A2F),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
        ),
        child: Text(label),
      ),
    );
  }

  Widget _buildBody() {
    if (!_isLocaleReady || _isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(24),
        children: [
          _MessageCard(
            title: 'Gagal memuat chat konsultasi',
            message: _errorMessage!,
            actionLabel: 'Coba lagi',
            onPressed: _loadConsultations,
          ),
        ],
      );
    }

    final consultations = _visibleConsultations;
    if (consultations.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(24),
        children: const [_EmptyCard()],
      );
    }

    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(18, 8, 18, 96),
      itemCount: consultations.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final consultation = consultations[index];
        return _StaffConsultationChatTile(
          consultation: consultation,
          onOpenDetail: () => Navigator.pushNamed(
            context,
            '/consultation-detail',
            arguments: consultation.id,
          ).then((_) => _loadConsultations()),
          onMarkResolved: () => _markResolved(consultation),
        );
      },
    );
  }
}

class _StaffConsultationChatTile extends StatelessWidget {
  final ConsultationRequestModel consultation;
  final VoidCallback onOpenDetail;
  final VoidCallback onMarkResolved;

  const _StaffConsultationChatTile({
    required this.consultation,
    required this.onOpenDetail,
    required this.onMarkResolved,
  });

  @override
  Widget build(BuildContext context) {
    final title = consultation.buyerName.trim().isEmpty
        ? 'Konsumen'
        : consultation.buyerName.trim();
    final subtitle = consultation.propertyTitle ?? 'Konsultasi umum';
    final preview = (consultation.lastMessage ?? consultation.message).trim();
    final hasUnread = consultation.unreadCount > 0;
    final isResolved = consultation.status == 'resolved';
    final lastTime =
        consultation.lastMessageAt ??
        consultation.updatedAt ??
        consultation.createdAt;

    return InkWell(
      onTap: onOpenDetail,
      borderRadius: BorderRadius.circular(22),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: hasUnread
                ? const Color(0xFFB16B33)
                : const Color(0xFFE9D7BF),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.035),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          children: [
            Stack(
              children: [
                CircleAvatar(
                  radius: 26,
                  backgroundColor: const Color(0xFFE0A05D),
                  child: Text(
                    title[0].toUpperCase(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                      fontSize: 18,
                    ),
                  ),
                ),
                if (hasUnread)
                  Positioned(
                    right: 0,
                    top: 0,
                    child: Container(
                      width: 13,
                      height: 13,
                      decoration: BoxDecoration(
                        color: const Color(0xFF8F4E1E),
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                    ),
                  ),
              ],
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
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: hasUnread
                                ? FontWeight.w900
                                : FontWeight.w800,
                            color: const Color(0xFF2F2318),
                          ),
                        ),
                      ),
                      Text(
                        _compactTime(lastTime),
                        style: TextStyle(
                          color: hasUnread
                              ? const Color(0xFF8F4E1E)
                              : const Color(0xFFB1A49A),
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Color(0xFF8A6A48),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(
                        hasUnread
                            ? Icons.mark_chat_unread_rounded
                            : Icons.done_all_rounded,
                        size: 16,
                        color: hasUnread
                            ? const Color(0xFF8F4E1E)
                            : const Color(0xFF0284C7),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          preview.isEmpty ? 'Belum ada pesan.' : preview,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: hasUnread
                                ? const Color(0xFF2F2318)
                                : const Color(0xFF7A6552),
                            fontWeight: hasUnread
                                ? FontWeight.w900
                                : FontWeight.w600,
                          ),
                        ),
                      ),
                      if (hasUnread) ...[
                        const SizedBox(width: 8),
                        _UnreadBadge(count: consultation.unreadCount),
                      ],
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      _StatusPill(
                        label: hasUnread ? 'Belum dibaca' : 'Sudah dibaca',
                        unread: hasUnread,
                      ),
                      const SizedBox(width: 8),
                      _StatusPill(
                        label: isResolved ? 'Selesai' : 'Aktif',
                        resolved: isResolved,
                      ),
                      const Spacer(),
                      if (!isResolved)
                        TextButton(
                          onPressed: onMarkResolved,
                          child: const Text('Selesai'),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _compactTime(String? value) {
    final parsed = DateTime.tryParse(value ?? '')?.toLocal();
    if (parsed == null) return '-';
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final date = DateTime(parsed.year, parsed.month, parsed.day);
    final diff = today.difference(date).inDays;
    if (diff == 0) return DateFormat('HH:mm', 'id_ID').format(parsed);
    if (diff == 1) return 'Kemarin';
    return DateFormat('dd/MM/yy', 'id_ID').format(parsed);
  }
}

class _StatusPill extends StatelessWidget {
  final String label;
  final bool unread;
  final bool resolved;

  const _StatusPill({
    required this.label,
    this.unread = false,
    this.resolved = false,
  });

  @override
  Widget build(BuildContext context) {
    final background = unread
        ? const Color(0xFFFFF2D8)
        : resolved
        ? const Color(0xFFE7F7ED)
        : const Color(0xFFE8F0FF);
    final foreground = unread
        ? const Color(0xFF9A5A00)
        : resolved
        ? const Color(0xFF1F7A3D)
        : const Color(0xFF1E4E8C);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: foreground,
          fontWeight: FontWeight.w800,
          fontSize: 11,
        ),
      ),
    );
  }
}

class _UnreadBadge extends StatelessWidget {
  final int count;

  const _UnreadBadge({required this.count});

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minWidth: 22),
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: const Color(0xFF8F4E1E),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        count > 99 ? '99+' : '$count',
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 11,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}

class _MessageCard extends StatelessWidget {
  final String title;
  final String message;
  final String actionLabel;
  final VoidCallback onPressed;

  const _MessageCard({
    required this.title,
    required this.message,
    required this.actionLabel,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFE9D7BF)),
      ),
      child: Column(
        children: [
          const Icon(Icons.forum_rounded, size: 42, color: Color(0xFF8F4E1E)),
          const SizedBox(height: 14),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w900,
              color: Color(0xFF3A2B1F),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Color(0xFF7A6552), height: 1.4),
          ),
          const SizedBox(height: 16),
          FilledButton(onPressed: onPressed, child: Text(actionLabel)),
        ],
      ),
    );
  }
}

class _EmptyCard extends StatelessWidget {
  const _EmptyCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFE9D7BF)),
      ),
      child: const Column(
        children: [
          Icon(
            Icons.mark_chat_unread_rounded,
            size: 42,
            color: Color(0xFF8F4E1E),
          ),
          SizedBox(height: 14),
          Text(
            'Chat tidak ditemukan',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w900,
              color: Color(0xFF3A2B1F),
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Coba ubah filter atau kata kunci pencarian konsumen.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Color(0xFF7A6552), height: 1.4),
          ),
        ],
      ),
    );
  }
}
