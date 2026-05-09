import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';

import '../../services/survey_service.dart';

const Color _surveyCream = Color(0xFFFDD096);
const Color _surveyBrown = Color(0xFF8B4F1F);
const Color _surveyDeepBrown = Color(0xFF5E3210);
const Color _surveyInk = Color(0xFF2E2A26);
const Color _surveySurface = Color(0xFFFFFBF6);

class SurveyFormPage extends StatefulWidget {
  const SurveyFormPage({
    super.key,
    required this.propertyId,
    required this.propertyTitle,
  });

  final int propertyId;
  final String propertyTitle;

  @override
  State<SurveyFormPage> createState() => _SurveyFormPageState();
}

class _SurveyFormPageState extends State<SurveyFormPage> {
  final SurveyService _surveyService = SurveyService();
  final TextEditingController _notesController = TextEditingController();

  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;
  bool _isSubmitting = false;
  bool _isLocaleReady = false;
  String? _dateError;

  @override
  void initState() {
    super.initState();
    _prepareLocale();
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _prepareLocale() async {
    await initializeDateFormatting('id_ID');
    if (!mounted) return;
    setState(() => _isLocaleReady = true);
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final tomorrow = DateTime(now.year, now.month, now.day + 1);
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? tomorrow,
      firstDate: tomorrow,
      lastDate: DateTime(now.year, now.month + 6, now.day),
      helpText: 'Pilih tanggal survei',
      cancelText: 'Batal',
      confirmText: 'Pilih',
    );

    if (picked == null || !mounted) return;
    setState(() {
      _selectedDate = picked;
      _dateError = null;
    });
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime ?? const TimeOfDay(hour: 10, minute: 0),
      helpText: 'Pilih jam survei',
      cancelText: 'Batal',
      confirmText: 'Pilih',
    );

    if (picked == null || !mounted) return;
    setState(() => _selectedTime = picked);
  }

  Future<void> _submitSurvey() async {
    if (_selectedDate == null) {
      setState(() => _dateError = 'Tanggal survei wajib dipilih');
      return;
    }

    setState(() => _isSubmitting = true);

    final response = await _surveyService.createSurveyRequest(
      propertyId: widget.propertyId,
      requestedDate: DateFormat('yyyy-MM-dd').format(_selectedDate!),
      requestedTime: _formatTimeForApi(_selectedTime),
      notes: _notesController.text.trim().isEmpty
          ? null
          : _notesController.text.trim(),
    );

    if (!mounted) return;

    setState(() => _isSubmitting = false);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(_surveyService.parseMessage(response.body))),
    );

    if (response.statusCode >= 200 && response.statusCode < 300) {
      Navigator.pushReplacementNamed(context, '/buyer-survey-requests');
    }
  }

  String _formatDisplayDate(DateTime? value) {
    if (value == null) return 'Pilih tanggal survei';
    if (!_isLocaleReady) return DateFormat('yyyy-MM-dd').format(value);
    return DateFormat('EEEE, d MMMM y', 'id_ID').format(value);
  }

  String _formatDisplayTime(TimeOfDay? value) {
    if (value == null) return 'Opsional, bisa dikosongkan';
    return '${value.hour.toString().padLeft(2, '0')}:${value.minute.toString().padLeft(2, '0')}';
  }

  String? _formatTimeForApi(TimeOfDay? value) {
    if (value == null) return null;
    return '${value.hour.toString().padLeft(2, '0')}:${value.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _surveySurface,
      appBar: AppBar(
        title: const Text('Ajukan Jadwal Survei'),
        backgroundColor: _surveySurface,
        elevation: 0,
      ),
      body: Stack(
        children: [
          const _SurveyBackground(),
          SafeArea(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _SurveyHeroCard(propertyTitle: widget.propertyTitle),
                  const SizedBox(height: 14),
                  _SurveySectionCard(
                    title: 'Tanggal Survei',
                    subtitle:
                        'Pilih tanggal kunjungan yang paling nyaman untuk Anda.',
                    child: _PickerTile(
                      icon: Icons.calendar_month_rounded,
                      title: 'Tanggal survei',
                      value: _formatDisplayDate(_selectedDate),
                      hasValue: _selectedDate != null,
                      errorText: _dateError,
                      onTap: _pickDate,
                    ),
                  ),
                  const SizedBox(height: 14),
                  _SurveySectionCard(
                    title: 'Jam Survei',
                    subtitle:
                        'Tambahkan jam jika Anda sudah punya preferensi waktu.',
                    child: Column(
                      children: [
                        _PickerTile(
                          icon: Icons.access_time_rounded,
                          title: 'Jam survei',
                          value: _formatDisplayTime(_selectedTime),
                          hasValue: _selectedTime != null,
                          onTap: _pickTime,
                        ),
                        if (_selectedTime != null) ...[
                          const SizedBox(height: 8),
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton.icon(
                              onPressed: () =>
                                  setState(() => _selectedTime = null),
                              icon: const Icon(Icons.close_rounded, size: 18),
                              label: const Text('Hapus jam'),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  _SurveySectionCard(
                    title: 'Catatan Tambahan',
                    subtitle:
                        'Sampaikan kebutuhan khusus agar staf pemasaran bisa menyiapkan survei dengan baik.',
                    child: TextField(
                      controller: _notesController,
                      minLines: 4,
                      maxLines: 6,
                      maxLength: 500,
                      decoration: InputDecoration(
                        hintText:
                            'Contoh: Saya ingin datang bersama keluarga dan cek akses parkir.',
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(18),
                          borderSide: const BorderSide(
                            color: Color(0xFFE9D7BF),
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(18),
                          borderSide: const BorderSide(
                            color: _surveyCream,
                            width: 2,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    height: 54,
                    child: ElevatedButton(
                      onPressed: _isSubmitting ? null : _submitSurvey,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _surveyCream,
                        foregroundColor: _surveyDeepBrown,
                        disabledBackgroundColor: const Color(0xFFE6D8C7),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                        elevation: 0,
                      ),
                      child: _isSubmitting
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.4,
                              ),
                            )
                          : const Text(
                              'Ajukan Survei',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextButton(
                    onPressed: () =>
                        Navigator.pushNamed(context, '/buyer-survey-requests'),
                    child: const Text('Lihat riwayat survei saya'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SurveyBackground extends StatelessWidget {
  const _SurveyBackground();

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned(
          top: -80,
          right: -70,
          child: Container(
            width: 180,
            height: 180,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: _surveyCream.withOpacity(0.28),
            ),
          ),
        ),
        Positioned(
          bottom: 120,
          left: -80,
          child: Container(
            width: 180,
            height: 180,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: _surveyBrown.withOpacity(0.08),
            ),
          ),
        ),
      ],
    );
  }
}

class _SurveyHeroCard extends StatelessWidget {
  const _SurveyHeroCard({required this.propertyTitle});

  final String propertyTitle;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF7A3F14), Color(0xFFB9742A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(28),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1A5E3210),
            blurRadius: 18,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.18),
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Icon(
              Icons.calendar_month_rounded,
              color: Colors.white,
              size: 28,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Survei Properti',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  propertyTitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    height: 1.15,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SurveySectionCard extends StatelessWidget {
  const _SurveySectionCard({
    required this.title,
    required this.subtitle,
    required this.child,
  });

  final String title;
  final String subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFE9D7BF)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D000000),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w900,
              color: _surveyInk,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: const TextStyle(
              fontSize: 13,
              color: Color(0xFF7A6552),
              height: 1.35,
            ),
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}

class _PickerTile extends StatelessWidget {
  const _PickerTile({
    required this.icon,
    required this.title,
    required this.value,
    required this.hasValue,
    required this.onTap,
    this.errorText,
  });

  final IconData icon;
  final String title;
  final String value;
  final bool hasValue;
  final VoidCallback onTap;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final hasError = errorText != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Material(
          color: hasError ? const Color(0xFFFFF1F0) : const Color(0xFFFFF8EF),
          borderRadius: BorderRadius.circular(18),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(18),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: hasError
                      ? const Color(0xFFE06A5F)
                      : const Color(0xFFE9D7BF),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: _surveyCream.withOpacity(0.45),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(icon, color: _surveyDeepBrown, size: 22),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFF8A6A48),
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          value,
                          style: TextStyle(
                            fontSize: 14,
                            color: hasValue
                                ? _surveyInk
                                : const Color(0xFF8A7A68),
                            fontWeight: hasValue
                                ? FontWeight.w800
                                : FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right_rounded,
                    color: Color(0xFF8A6A48),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (hasError) ...[
          const SizedBox(height: 6),
          Text(
            errorText!,
            style: const TextStyle(
              fontSize: 12,
              color: Color(0xFFC0392B),
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ],
    );
  }
}
