import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';

import '../../models/survey_request_model.dart';
import '../../services/survey_service.dart';

class BuyerSurveyRequestsPage extends StatefulWidget {
  const BuyerSurveyRequestsPage({super.key});

  @override
  State<BuyerSurveyRequestsPage> createState() =>
      _BuyerSurveyRequestsPageState();
}

class _BuyerSurveyRequestsPageState extends State<BuyerSurveyRequestsPage> {
  final SurveyService _surveyService = SurveyService();

  bool _isLoading = true;
  bool _isLocaleReady = false;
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

    final response = await _surveyService.getMySurveyRequests();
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
      return DateFormat(
        'HH:mm',
      ).format(DateFormat('HH:mm:ss').parseStrict(normalized));
    } catch (_) {
      return raw;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F3EC),
      appBar: AppBar(
        title: const Text('Jadwal Survei'),
        backgroundColor: const Color(0xFFF8F3EC),
        elevation: 0,
      ),
      body: RefreshIndicator(onRefresh: _loadSurveys, child: _buildBody()),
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
            child: _MessageCard(
              title: 'Gagal memuat jadwal survei',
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
            child: _EmptyStateCard(
              title: 'Belum ada pengajuan survei',
              message:
                  'Belum ada pengajuan survei. Buka detail properti lalu tekan tombol Survei untuk mengajukan jadwal.',
            ),
          ),
        ],
      );
    }

    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      itemCount: _surveys.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) => _SurveyCard(
        survey: _surveys[index],
        formatDate: _formatDate,
        formatTime: _formatTime,
      ),
    );
  }
}

class _SurveyCard extends StatelessWidget {
  final SurveyRequestModel survey;
  final String Function(String?) formatDate;
  final String Function(String?) formatTime;

  const _SurveyCard({
    required this.survey,
    required this.formatDate,
    required this.formatTime,
  });

  @override
  Widget build(BuildContext context) {
    final badge = _statusBadge(survey.status);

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
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF3A2B1F),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      survey.propertyLocation,
                      style: const TextStyle(
                        fontSize: 13,
                        color: Color(0xFF7A6552),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: badge.background,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  badge.label,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: badge.foreground,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _DetailRow(
            label: 'Tanggal diajukan',
            value: formatDate(survey.requestedDate),
          ),
          _DetailRow(
            label: 'Jam diajukan',
            value: formatTime(survey.requestedTime),
          ),
          if ((survey.notes ?? '').isNotEmpty)
            _DetailRow(label: 'Catatan', value: survey.notes!),
          if (survey.isApproved || survey.isCompleted) ...[
            _DetailRow(
              label: 'Jadwal final',
              value: formatDate(survey.approvedScheduleDate),
            ),
            _DetailRow(
              label: 'Jam final',
              value: formatTime(survey.approvedScheduleTime),
            ),
          ],
          if (survey.isRejected)
            _DetailRow(
              label: 'Alasan ditolak',
              value: survey.rejectionReason ?? '-',
            ),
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
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE9D7BF)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          Text(
            message,
            style: const TextStyle(fontSize: 14, color: Color(0xFF6D5540)),
          ),
          const SizedBox(height: 16),
          FilledButton(onPressed: onPressed, child: Text(actionLabel)),
        ],
      ),
    );
  }
}

class _EmptyStateCard extends StatelessWidget {
  final String title;
  final String message;

  const _EmptyStateCard({required this.title, required this.message});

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
          const Icon(
            Icons.event_note_rounded,
            size: 46,
            color: Color(0xFF8F4E1E),
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 14, color: Color(0xFF6D5540)),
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
    case 'approved':
      return const _StatusBadgeStyle(
        label: 'Disetujui',
        background: Color(0xFFE6F6EC),
        foreground: Color(0xFF1F7A45),
      );
    case 'completed':
      return const _StatusBadgeStyle(
        label: 'Selesai',
        background: Color(0xFFE7F7ED),
        foreground: Color(0xFF1F7A3D),
      );
    case 'rejected':
      return const _StatusBadgeStyle(
        label: 'Ditolak',
        background: Color(0xFFFCE8E6),
        foreground: Color(0xFFC0392B),
      );
    default:
      return const _StatusBadgeStyle(
        label: 'Pending',
        background: Color(0xFFFFF3D9),
        foreground: Color(0xFF9A6700),
      );
  }
}
