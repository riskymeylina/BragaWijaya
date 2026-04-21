import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';

import '../../models/survey_request_model.dart';
import '../../services/survey_service.dart';

class MarketingSurveyRequestsPage extends StatefulWidget {
  const MarketingSurveyRequestsPage({super.key});

  @override
  State<MarketingSurveyRequestsPage> createState() => _MarketingSurveyRequestsPageState();
}

class _MarketingSurveyRequestsPageState extends State<MarketingSurveyRequestsPage> {
  final SurveyService _surveyService = SurveyService();

  bool _isLoading = true;
  bool _isLocaleReady = false;
  bool _isSubmitting = false;
  String _selectedStatus = 'all';
  String? _errorMessage;
  List<SurveyRequestModel> _surveys = const [];

  @override
  void initState() {
    super.initState();
    _preparePage();
  }

  Future<void> _preparePage() async {
    await initializeDateFormatting('id_ID');
    if (!mounted) {
      return;
    }

    setState(() {
      _isLocaleReady = true;
    });

    await _loadSurveys();
  }

  Future<void> _loadSurveys() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final response = await _surveyService.getMarketingSurveyRequests(
      status: _selectedStatus == 'all' ? null : _selectedStatus,
    );
    if (!mounted) {
      return;
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      setState(() {
        _surveys = _surveyService.parseSurveys(response.body);
        _isLoading = false;
      });
      return;
    }

    setState(() {
      _errorMessage = _surveyService.parseMessage(response.body);
      _isLoading = false;
    });
  }

  String _formatDate(String? value) {
    final raw = value?.trim();
    if (raw == null || raw.isEmpty) {
      return '-';
    }

    try {
      return DateFormat('EEEE, d MMMM y', 'id_ID').format(DateTime.parse(raw));
    } catch (_) {
      return raw;
    }
  }

  String _formatTime(String? value) {
    final raw = value?.trim();
    if (raw == null || raw.isEmpty) {
      return '-';
    }

    final normalized = raw.length == 5 ? '$raw:00' : raw;

    try {
      return DateFormat('HH:mm').format(DateFormat('HH:mm:ss').parseStrict(normalized));
    } catch (_) {
      return raw;
    }
  }

  Future<void> _approveSurvey(SurveyRequestModel survey) async {
    final dateController = TextEditingController(text: survey.requestedDate);
    final timeController = TextEditingController(text: survey.requestedTime ?? '10:00:00');
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Setujui survei'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: dateController,
              decoration: const InputDecoration(labelText: 'Tanggal final (YYYY-MM-DD)'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: timeController,
              decoration: const InputDecoration(labelText: 'Jam final (HH:MM atau HH:MM:SS)'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Simpan')),
        ],
      ),
    );

    if (confirmed != true || !mounted) {
      return;
    }

    await _submitStatusUpdate(
      surveyId: survey.id,
      status: 'approved',
      approvedScheduleDate: dateController.text.trim(),
      approvedScheduleTime: timeController.text.trim(),
    );
  }

  Future<void> _rejectSurvey(SurveyRequestModel survey) async {
    final reasonController = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Tolak survei'),
        content: TextField(
          controller: reasonController,
          maxLines: 3,
          decoration: const InputDecoration(labelText: 'Alasan penolakan'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Simpan')),
        ],
      ),
    );

    if (confirmed != true || !mounted) {
      return;
    }

    await _submitStatusUpdate(
      surveyId: survey.id,
      status: 'rejected',
      rejectionReason: reasonController.text.trim(),
    );
  }

  Future<void> _submitStatusUpdate({
    required int surveyId,
    required String status,
    String? approvedScheduleDate,
    String? approvedScheduleTime,
    String? rejectionReason,
  }) async {
    setState(() {
      _isSubmitting = true;
    });

    final response = await _surveyService.updateSurveyStatus(
      surveyId: surveyId,
      status: status,
      approvedScheduleDate: approvedScheduleDate,
      approvedScheduleTime: approvedScheduleTime,
      rejectionReason: rejectionReason,
    );

    if (!mounted) {
      return;
    }

    setState(() {
      _isSubmitting = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(_surveyService.parseMessage(response.body))),
    );

    if (response.statusCode >= 200 && response.statusCode < 300) {
      await _loadSurveys();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F3EC),
      appBar: AppBar(
        title: const Text('Permintaan Jadwal Survei'),
        backgroundColor: const Color(0xFFF8F3EC),
        elevation: 0,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Row(
              children: [
                Expanded(child: _buildFilterChip('all', 'Semua')),
                const SizedBox(width: 8),
                Expanded(child: _buildFilterChip('pending', 'Pending')),
                const SizedBox(width: 8),
                Expanded(child: _buildFilterChip('approved', 'Disetujui')),
                const SizedBox(width: 8),
                Expanded(child: _buildFilterChip('rejected', 'Ditolak')),
              ],
            ),
          ),
          if (_isSubmitting) const LinearProgressIndicator(minHeight: 2),
          Expanded(
            child: RefreshIndicator(
              onRefresh: _loadSurveys,
              child: _buildBody(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String value, String label) {
    final isActive = _selectedStatus == value;
    return FilledButton.tonal(
      onPressed: () {
        if (_selectedStatus == value) {
          return;
        }
        setState(() {
          _selectedStatus = value;
        });
        _loadSurveys();
      },
      style: FilledButton.styleFrom(
        backgroundColor: isActive ? const Color(0xFF8F4E1E) : Colors.white,
        foregroundColor: isActive ? Colors.white : const Color(0xFF6C4A2F),
      ),
      child: Text(label, overflow: TextOverflow.ellipsis),
    );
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
            child: _MarketingMessageCard(
              title: 'Gagal memuat permintaan survei',
              message: _errorMessage!,
              actionLabel: 'Coba lagi',
              onPressed: _loadSurveys,
            ),
          ),
        ],
      );
    }

    if (_surveys.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: const [
          Padding(
            padding: EdgeInsets.all(24),
            child: _MarketingEmptyCard(
              title: 'Belum ada request survei',
              message: 'Pengajuan buyer yang masuk dari backend akan tampil di halaman ini.',
            ),
          ),
        ],
      );
    }

    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      itemCount: _surveys.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final survey = _surveys[index];
        final badge = _badgeStyle(survey.status);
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
                          survey.propertyTitle,
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Color(0xFF3A2B1F)),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          survey.propertyLocation,
                          style: const TextStyle(fontSize: 13, color: Color(0xFF7A6552)),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(color: badge.background, borderRadius: BorderRadius.circular(999)),
                    child: Text(
                      badge.label,
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: badge.foreground),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _InfoRow(label: 'Buyer', value: survey.buyerName),
              _InfoRow(label: 'Tanggal diajukan', value: _formatDate(survey.requestedDate)),
              _InfoRow(label: 'Jam diajukan', value: _formatTime(survey.requestedTime)),
              if ((survey.notes ?? '').isNotEmpty) _InfoRow(label: 'Catatan', value: survey.notes!),
              if (survey.isApproved) ...[
                _InfoRow(label: 'Jadwal final', value: _formatDate(survey.approvedScheduleDate)),
                _InfoRow(label: 'Jam final', value: _formatTime(survey.approvedScheduleTime)),
              ],
              if (survey.isRejected) _InfoRow(label: 'Alasan ditolak', value: survey.rejectionReason ?? '-'),
              if (survey.isPending) ...[
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _isSubmitting ? null : () => _rejectSurvey(survey),
                        child: const Text('Tolak'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: FilledButton(
                        onPressed: _isSubmitting ? null : () => _approveSurvey(survey),
                        child: const Text('Setujui'),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _MarketingMessageCard extends StatelessWidget {
  final String title;
  final String message;
  final String actionLabel;
  final VoidCallback onPressed;

  const _MarketingMessageCard({
    required this.title,
    required this.message,
    required this.actionLabel,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE9D7BF)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          Text(message, style: const TextStyle(fontSize: 14, color: Color(0xFF6D5540))),
          const SizedBox(height: 16),
          FilledButton(onPressed: onPressed, child: Text(actionLabel)),
        ],
      ),
    );
  }
}

class _MarketingEmptyCard extends StatelessWidget {
  final String title;
  final String message;

  const _MarketingEmptyCard({required this.title, required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE9D7BF)),
      ),
      child: Column(
        children: [
          const Icon(Icons.event_available_rounded, size: 46, color: Color(0xFF8F4E1E)),
          const SizedBox(height: 12),
          Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          Text(message, textAlign: TextAlign.center, style: const TextStyle(fontSize: 14, color: Color(0xFF6D5540))),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFF8A6A48))),
          const SizedBox(height: 3),
          Text(value, style: const TextStyle(fontSize: 14, color: Color(0xFF4E3B2C), height: 1.35)),
        ],
      ),
    );
  }
}

class _BadgeStyle {
  final String label;
  final Color background;
  final Color foreground;

  const _BadgeStyle({required this.label, required this.background, required this.foreground});
}

_BadgeStyle _badgeStyle(String status) {
  switch (status) {
    case 'approved':
      return const _BadgeStyle(
        label: 'Disetujui',
        background: Color(0xFFE6F6EC),
        foreground: Color(0xFF1F7A45),
      );
    case 'rejected':
      return const _BadgeStyle(
        label: 'Ditolak',
        background: Color(0xFFFCE8E6),
        foreground: Color(0xFFC0392B),
      );
    default:
      return const _BadgeStyle(
        label: 'Pending',
        background: Color(0xFFFFF3D9),
        foreground: Color(0xFF9A6700),
      );
  }
}
