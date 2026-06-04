import 'package:flutter/material.dart';
import 'dart:math' as math;

class SurveyRequestPage extends StatefulWidget {
  final int propertyId;
  final String propertyTitle;
  final String propertyImage;
  final String propertyLocation;
  final int buildingArea;
  final String priceLabel;

  const SurveyRequestPage({
    super.key,
    required this.propertyId,
    required this.propertyTitle,
    required this.propertyImage,
    required this.propertyLocation,
    required this.buildingArea,
    required this.priceLabel,
  });

  @override
  State<SurveyRequestPage> createState() => _SurveyRequestPageState();
}

enum DateAvailability { available, limited, full }

class _SurveyRequestPageState extends State<SurveyRequestPage> {
  DateTime _visibleMonth = DateTime.now();
  DateTime? _selectedDate;
  String? _selectedTime;

  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _visitorsCtrl = TextEditingController(text: '2');
  final _notesCtrl = TextEditingController();

  bool _isSubmitting = false;

  // demo availability generator: Sundays = full, 15th = limited, others available
  DateAvailability _availabilityFor(DateTime d) {
    if (d.weekday == DateTime.sunday) return DateAvailability.full;
    if (d.day == 15) return DateAvailability.limited;
    return DateAvailability.available;
  }

  void _prevMonth() {
    setState(() {
      _visibleMonth = DateTime(_visibleMonth.year, _visibleMonth.month - 1);
    });
  }

  void _nextMonth() {
    setState(() {
      _visibleMonth = DateTime(_visibleMonth.year, _visibleMonth.month + 1);
    });
  }

  List<String> get _timeSlots => ['09:00', '10:00', '11:00', '13:00', '14:00'];

  void _submit() async {
    if (_selectedDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Pilih tanggal survei')));
      return;
    }
    if (_selectedTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Pilih jam survei')));
      return;
    }
    if (_nameCtrl.text.trim().isEmpty || _phoneCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Nama dan Nomor Telepon wajib diisi')));
      return;
    }

    setState(() => _isSubmitting = true);
    await Future.delayed(const Duration(seconds: 1));
    setState(() => _isSubmitting = false);

    // show success dialog
    if (!mounted) return;
    showDialog<void>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Pengajuan Terkirim'),
        content: const Text('Permintaan survei Anda telah dikirim. Staf akan menghubungi Anda untuk konfirmasi.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: const Text('Tutup')),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _visitorsCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final primary = const Color(0xFF8F4E1E);
    final cream = const Color(0xFFFFF7ED);
    final gold = const Color(0xFFE0A05D);

    return Scaffold(
      backgroundColor: cream,
      body: SafeArea(
        bottom: true,
        child: Column(
          children: [
            // Header
            Container(
              height: 160,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [primary.withOpacity(0.95), primary.withOpacity(0.8)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(24),
                  bottomRight: Radius.circular(24),
                ),
              ),
              child: Stack(
                children: [
                  // Decorative property image (transparent overlay)
                  Positioned.fill(
                    child: Opacity(
                      opacity: 0.12,
                      child: Image.network(
                        widget.propertyImage,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    child: Row(
                      children: [
                        // back
                        InkWell(
                          onTap: () => Navigator.maybePop(context),
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.08),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.arrow_back, color: Colors.white),
                          ),
                        ),
                        const Spacer(),
                        // help / consult
                        InkWell(
                          onTap: () {},
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.08),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.help_outline, color: Colors.white),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Positioned(
                    left: 20,
                    bottom: 20,
                    right: 20,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Pengajuan Survei',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Jadwalkan kunjungan survei properti bersama staf kami',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.9),
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  )
                ],
              ),
            ),

            const SizedBox(height: 12),

            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                children: [
                  // Property card
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.06),
                          blurRadius: 12,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: Image.network(
                            widget.propertyImage,
                            width: 96,
                            height: 80,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Container(
                              width: 96,
                              height: 80,
                              color: cream,
                              child: const Icon(Icons.image_not_supported),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.propertyTitle,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w900,
                                  color: Color(0xFF33241A),
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                widget.propertyLocation,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF6D5540),
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Row(
                                children: [
                                  Text(
                                    '${widget.buildingArea} m²',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Color(0xFF6D5540),
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const Spacer(),
                                  Text(
                                    widget.priceLabel,
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w900,
                                      color: primary,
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

                  const SizedBox(height: 18),

                  // Calendar section
                  const Text('Pilih Tanggal Survei', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 12)],
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            IconButton(onPressed: _prevMonth, icon: const Icon(Icons.chevron_left)),
                            Expanded(
                              child: Center(
                                child: Text(
                                  '${_visibleMonth.year} - ${_visibleMonth.month.toString().padLeft(2, '0')}',
                                  style: const TextStyle(fontWeight: FontWeight.w800),
                                ),
                              ),
                            ),
                            IconButton(onPressed: _nextMonth, icon: const Icon(Icons.chevron_right)),
                          ],
                        ),
                        const SizedBox(height: 8),
                        _buildWeekDaysRow(),
                        const SizedBox(height: 6),
                        _buildCalendarGrid(),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            _legendDot(DateAvailability.available, 'Tersedia'),
                            const SizedBox(width: 8),
                            _legendDot(DateAvailability.limited, 'Terbatas'),
                            const SizedBox(width: 8),
                            _legendDot(DateAvailability.full, 'Penuh'),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 18),

                  // Time slots
                  const Text('Pilih Jam Survei', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _timeSlots.map((t) {
                      final selected = t == _selectedTime;
                      return ChoiceChip(
                        label: Text(t, style: TextStyle(color: selected ? Colors.white : primary)),
                        selected: selected,
                        onSelected: (_) => setState(() => _selectedTime = t),
                        backgroundColor: Colors.white,
                        selectedColor: gold,
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                      );
                    }).toList(),
                  ),

                  const SizedBox(height: 18),

                  // Data Pengaju
                  const Text('Data Pengaju', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 8)]),
                    child: Column(
                      children: [
                        _buildIconField(icon: Icons.person_rounded, label: 'Nama Buyer', controller: _nameCtrl),
                        const SizedBox(height: 8),
                        _buildIconField(icon: Icons.phone_rounded, label: 'Nomor Telepon', controller: _phoneCtrl, keyboard: TextInputType.phone),
                        const SizedBox(height: 8),
                        _buildIconField(icon: Icons.group_rounded, label: 'Jumlah Pengunjung', controller: _visitorsCtrl, keyboard: TextInputType.number),
                        const SizedBox(height: 8),
                        _buildIconField(icon: Icons.note_alt_rounded, label: 'Catatan Tambahan', controller: _notesCtrl, minLines: 3, maxLines: 5),
                      ],
                    ),
                  ),

                  const SizedBox(height: 18),

                  // Summary card
                  const Text('Ringkasan Survei', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 12)]),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _summaryRow('Properti', widget.propertyTitle),
                              const SizedBox(height: 8),
                              _summaryRow('Tanggal', _selectedDate == null ? '-' : '${_selectedDate!.day}/${_selectedDate!.month}/${_selectedDate!.year}'),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _summaryRow('Jam', _selectedTime ?? '-'),
                              const SizedBox(height: 8),
                              _summaryRow('Jumlah', _visitorsCtrl.text),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),

            // CTA
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: SizedBox(
                height: 56,
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _isSubmitting ? null : _submit,
                  icon: const Icon(Icons.calendar_today_rounded),
                  label: _isSubmitting ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)) : const Text('Ajukan Survei'),
                  style: ElevatedButton.styleFrom(
                    elevation: 12,
                    backgroundColor: gold,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                    textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWeekDaysRow() {
    final labels = ['Min', 'Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab'];
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: labels.map((l) => Expanded(child: Center(child: Text(l, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700))))).toList(),
    );
  }

  Widget _buildCalendarGrid() {
    final first = DateTime(_visibleMonth.year, _visibleMonth.month, 1);
    final daysInMonth = DateTime(_visibleMonth.year, _visibleMonth.month + 1, 0).day;
    final startWeekday = first.weekday % 7; // Sunday=0

    final totalCells = startWeekday + daysInMonth;
    final rows = (totalCells / 7).ceil();

    final cells = List<Widget>.generate(rows * 7, (idx) {
      final dayIndex = idx - startWeekday + 1;
      if (dayIndex < 1 || dayIndex > daysInMonth) return const Expanded(child: SizedBox.shrink());

      final date = DateTime(_visibleMonth.year, _visibleMonth.month, dayIndex);
      final avail = _availabilityFor(date);
      final isSelected = _selectedDate != null && _selectedDate!.year == date.year && _selectedDate!.month == date.month && _selectedDate!.day == date.day;

      Color bg;
      switch (avail) {
        case DateAvailability.full:
          bg = Colors.grey.shade300;
          break;
        case DateAvailability.limited:
          bg = const Color(0xFFFFE9C8);
          break;
        default:
          bg = Colors.white;
      }

      return Expanded(
        child: GestureDetector(
          onTap: avail == DateAvailability.full
              ? null
              : () {
                  setState(() => _selectedDate = date);
                },
          child: Container(
            margin: const EdgeInsets.all(4),
            padding: const EdgeInsets.symmetric(vertical: 8),
            decoration: BoxDecoration(
              color: isSelected ? const Color(0xFFE0A05D) : bg,
              borderRadius: BorderRadius.circular(12),
              border: isSelected ? Border.all(color: Colors.brown.shade700, width: 1.8) : null,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('${date.day}', style: TextStyle(fontWeight: FontWeight.w800, color: isSelected ? Colors.white : Colors.black)),
                const SizedBox(height: 4),
                _smallStatusDot(avail, isSelected),
              ],
            ),
          ),
        ),
      );
    });

    final rowsWidgets = <Widget>[];
    for (var r = 0; r < rows; r++) {
      final start = r * 7;
      rowsWidgets.add(Row(children: cells.sublist(start, start + 7)));
    }

    return Column(children: rowsWidgets);
  }

  Widget _smallStatusDot(DateAvailability a, bool selected) {
    Color c;
    switch (a) {
      case DateAvailability.full:
        c = Colors.grey;
        break;
      case DateAvailability.limited:
        c = const Color(0xFFF0A65A);
        break;
      default:
        c = const Color(0xFF65C18C);
    }
    return Container(width: 8, height: 8, decoration: BoxDecoration(color: selected ? Colors.white : c, shape: BoxShape.circle));
  }

  Widget _legendDot(DateAvailability a, String label) {
    Color c;
    switch (a) {
      case DateAvailability.full:
        c = Colors.grey;
        break;
      case DateAvailability.limited:
        c = const Color(0xFFF0A65A);
        break;
      default:
        c = const Color(0xFF65C18C);
    }
    return Row(children: [Container(width: 10, height: 10, decoration: BoxDecoration(color: c, shape: BoxShape.circle)), const SizedBox(width: 6), Text(label, style: const TextStyle(fontSize: 12))]);
  }

  Widget _buildIconField({required IconData icon, required String label, required TextEditingController controller, TextInputType keyboard = TextInputType.text, int minLines = 1, int maxLines = 1}) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(color: const Color(0xFFFFF7ED), borderRadius: BorderRadius.circular(12)),
          child: Icon(icon, color: const Color(0xFF8F4E1E)),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: TextField(
            controller: controller,
            keyboardType: keyboard,
            minLines: minLines,
            maxLines: maxLines,
            decoration: InputDecoration(hintText: label, border: InputBorder.none),
          ),
        ),
      ],
    );
  }

  Widget _summaryRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: Text(label, style: const TextStyle(fontSize: 12, color: Color(0xFF6D5540)))),
        Expanded(child: Text(value, textAlign: TextAlign.right, style: const TextStyle(fontWeight: FontWeight.w800))),
      ],
    );
  }
}
import 'package:flutter/material.dart';
import 'dart:math' as math;

class SurveyRequestPage extends StatefulWidget {
  final int propertyId;
  final String propertyTitle;
  final String propertyImage;
  final String propertyLocation;
  final int buildingArea;
  final String priceLabel;

  const SurveyRequestPage({
    super.key,
    required this.propertyId,
    required this.propertyTitle,
    required this.propertyImage,
    required this.propertyLocation,
    required this.buildingArea,
    required this.priceLabel,
  });

  @override
  State<SurveyRequestPage> createState() => _SurveyRequestPageState();
}

enum DateAvailability { available, limited, full }

class _SurveyRequestPageState extends State<SurveyRequestPage> {
  DateTime _visibleMonth = DateTime.now();
  DateTime? _selectedDate;
  String? _selectedTime;

  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _visitorsCtrl = TextEditingController(text: '2');
  final _notesCtrl = TextEditingController();

  bool _isSubmitting = false;

  // demo availability generator: Sundays = full, 15th = limited, others available
  DateAvailability _availabilityFor(DateTime d) {
    if (d.weekday == DateTime.sunday) return DateAvailability.full;
    if (d.day == 15) return DateAvailability.limited;
    return DateAvailability.available;
  }

  void _prevMonth() {
    setState(() {
      _visibleMonth = DateTime(_visibleMonth.year, _visibleMonth.month - 1);
    });
  }

  void _nextMonth() {
    setState(() {
      _visibleMonth = DateTime(_visibleMonth.year, _visibleMonth.month + 1);
    });
  }

  List<String> get _timeSlots => ['09:00', '10:00', '11:00', '13:00', '14:00'];

  void _submit() async {
    if (_selectedDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Pilih tanggal survei')));
      return;
    }
    if (_selectedTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Pilih jam survei')));
      return;
    }
    if (_nameCtrl.text.trim().isEmpty || _phoneCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Nama dan Nomor Telepon wajib diisi')));
      return;
    }

    setState(() => _isSubmitting = true);
    await Future.delayed(const Duration(seconds: 1));
    setState(() => _isSubmitting = false);

    // show success dialog
    if (!mounted) return;
    showDialog<void>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Pengajuan Terkirim'),
        content: const Text('Permintaan survei Anda telah dikirim. Staf akan menghubungi Anda untuk konfirmasi.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: const Text('Tutup')),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _visitorsCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final primary = const Color(0xFF8F4E1E);
    final cream = const Color(0xFFFFF7ED);
    final gold = const Color(0xFFE0A05D);

    return Scaffold(
      backgroundColor: cream,
      body: SafeArea(
        bottom: true,
        child: Column(
          children: [
            // Header
            Container(
              height: 160,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [primary.withOpacity(0.9), primary.withOpacity(0.95)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(24),
                  bottomRight: Radius.circular(24),
                ),
              ),
              child: Stack(
                children: [
                  // Decorative property image (transparent overlay)
                  Positioned.fill(
                    child: Opacity(
                      opacity: 0.12,
                      child: Image.network(
                        widget.propertyImage,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    child: Row(
                      children: [
                        // back
                        InkWell(
                          onTap: () => Navigator.maybePop(context),
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.08),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.arrow_back, color: Colors.white),
                          ),
                        ),
                        const Spacer(),
                        // help / consult
                        InkWell(
                          onTap: () {},
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.08),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.help_outline, color: Colors.white),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Positioned(
                    left: 20,
                    bottom: 20,
                    right: 20,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Pengajuan Survei',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Jadwalkan kunjungan survei properti bersama staf kami',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.95),
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  )
                ],
              ),
            ),

            const SizedBox(height: 12),

            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                children: [
                  // Property card
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.06),
                          blurRadius: 12,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: Image.network(
                            widget.propertyImage,
                            width: 96,
                            height: 80,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Container(
                              width: 96,
                              height: 80,
                              color: cream,
                              child: const Icon(Icons.image_not_supported),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.propertyTitle,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w900,
                                  color: Color(0xFF33241A),
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                widget.propertyLocation,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF6D5540),
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Row(
                                children: [
                                  Text(
                                    '${widget.buildingArea} m²',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Color(0xFF6D5540),
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const Spacer(),
                                  Text(
                                    widget.priceLabel,
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w900,
                                      color: primary,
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

                  const SizedBox(height: 18),

                  // Calendar section
                  const Text('Pilih Tanggal Survei', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 12)],
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            IconButton(onPressed: _prevMonth, icon: const Icon(Icons.chevron_left)),
                            Expanded(
                              child: Center(
                                child: Text(
                                  '${_visibleMonth.year} - ${_visibleMonth.month.toString().padLeft(2, '0')}',
                                  style: const TextStyle(fontWeight: FontWeight.w800),
                                ),
                              ),
                            ),
                            IconButton(onPressed: _nextMonth, icon: const Icon(Icons.chevron_right)),
                          ],
                        ),
                        const SizedBox(height: 8),
                        _buildWeekDaysRow(),
                        const SizedBox(height: 6),
                        _buildCalendarGrid(),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            _legendDot(DateAvailability.available, 'Tersedia'),
                            const SizedBox(width: 8),
                            _legendDot(DateAvailability.limited, 'Terbatas'),
                            const SizedBox(width: 8),
                            _legendDot(DateAvailability.full, 'Penuh'),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 18),

                  // Time slots
                  const Text('Pilih Jam Survei', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _timeSlots.map((t) {
                      final selected = t == _selectedTime;
                      return ChoiceChip(
                        label: Text(t, style: TextStyle(color: selected ? Colors.white : primary)),
                        selected: selected,
                        onSelected: (_) => setState(() => _selectedTime = t),
                        backgroundColor: Colors.white,
                        selectedColor: gold,
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                      );
                    }).toList(),
                  ),

                  const SizedBox(height: 18),

                  // Data Pengaju
                  const Text('Data Pengaju', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 8)]),
                    child: Column(
                      children: [
                        _buildIconField(icon: Icons.person_rounded, label: 'Nama Buyer', controller: _nameCtrl),
                        const SizedBox(height: 8),
                        _buildIconField(icon: Icons.phone_rounded, label: 'Nomor Telepon', controller: _phoneCtrl, keyboard: TextInputType.phone),
                        const SizedBox(height: 8),
                        _buildIconField(icon: Icons.group_rounded, label: 'Jumlah Pengunjung', controller: _visitorsCtrl, keyboard: TextInputType.number),
                        const SizedBox(height: 8),
                        _buildIconField(icon: Icons.note_alt_rounded, label: 'Catatan Tambahan', controller: _notesCtrl, minLines: 3, maxLines: 5),
                      ],
                    ),
                  ),

                  const SizedBox(height: 18),

                  // Summary card
                  const Text('Ringkasan Survei', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 12)]),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _summaryRow('Properti', widget.propertyTitle),
                              const SizedBox(height: 8),
                              _summaryRow('Tanggal', _selectedDate == null ? '-' : '${_selectedDate!.day}/${_selectedDate!.month}/${_selectedDate!.year}'),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _summaryRow('Jam', _selectedTime ?? '-'),
                              const SizedBox(height: 8),
                              _summaryRow('Jumlah', _visitorsCtrl.text),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),

            // CTA
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: SizedBox(
                height: 56,
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _isSubmitting ? null : _submit,
                  icon: const Icon(Icons.calendar_today_rounded),
                  label: _isSubmitting ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)) : const Text('Ajukan Survei'),
                  style: ElevatedButton.styleFrom(
                    elevation: 12,
                    backgroundColor: gold,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                    textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWeekDaysRow() {
    final labels = ['Min', 'Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab'];
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: labels.map((l) => Expanded(child: Center(child: Text(l, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700))))).toList(),
    );
  }

  Widget _buildCalendarGrid() {
    final first = DateTime(_visibleMonth.year, _visibleMonth.month, 1);
    final daysInMonth = DateTime(_visibleMonth.year, _visibleMonth.month + 1, 0).day;
    final startWeekday = first.weekday % 7; // Sunday=0

    final totalCells = startWeekday + daysInMonth;
    final rows = (totalCells / 7).ceil();

    final cells = List<Widget>.generate(rows * 7, (idx) {
      final dayIndex = idx - startWeekday + 1;
      if (dayIndex < 1 || dayIndex > daysInMonth) return Expanded(child: SizedBox.shrink());

      final date = DateTime(_visibleMonth.year, _visibleMonth.month, dayIndex);
      final avail = _availabilityFor(date);
      final isSelected = _selectedDate != null && _selectedDate!.year == date.year && _selectedDate!.month == date.month && _selectedDate!.day == date.day;

      Color bg;
      switch (avail) {
        case DateAvailability.full:
          bg = Colors.grey.shade300;
          break;
        case DateAvailability.limited:
          bg = const Color(0xFFFFE9C8);
          break;
        default:
          bg = Colors.white;
      }

      return Expanded(
        child: GestureDetector(
          onTap: avail == DateAvailability.full
              ? null
              : () {
                  setState(() => _selectedDate = date);
                },
          child: Container(
            margin: const EdgeInsets.all(4),
            padding: const EdgeInsets.symmetric(vertical: 8),
            decoration: BoxDecoration(
              color: isSelected ? const Color(0xFFE0A05D) : bg,
              borderRadius: BorderRadius.circular(12),
              border: isSelected ? Border.all(color: Colors.brown.shade700, width: 1.8) : null,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('${date.day}', style: TextStyle(fontWeight: FontWeight.w800, color: isSelected ? Colors.white : Colors.black)),
                const SizedBox(height: 4),
                _smallStatusDot(avail, isSelected),
              ],
            ),
          ),
        ),
      );
    });

    final rowsWidgets = <Widget>[];
    for (var r = 0; r < rows; r++) {
      final start = r * 7;
      rowsWidgets.add(Row(children: cells.sublist(start, start + 7)));
    }

    return Column(children: rowsWidgets);
  }

  Widget _smallStatusDot(DateAvailability a, bool selected) {
    Color c;
    switch (a) {
      case DateAvailability.full:
        c = Colors.grey;
        break;
      case DateAvailability.limited:
        c = const Color(0xFFF0A65A);
        break;
      default:
        c = const Color(0xFF65C18C);
    }
    return Container(width: 8, height: 8, decoration: BoxDecoration(color: selected ? Colors.white : c, shape: BoxShape.circle));
  }

  Widget _legendDot(DateAvailability a, String label) {
    Color c;
    switch (a) {
      case DateAvailability.full:
        c = Colors.grey;
        break;
      case DateAvailability.limited:
        c = const Color(0xFFF0A65A);
        break;
      default:
        c = const Color(0xFF65C18C);
    }
    return Row(children: [Container(width: 10, height: 10, decoration: BoxDecoration(color: c, shape: BoxShape.circle)), const SizedBox(width: 6), Text(label, style: const TextStyle(fontSize: 12))]);
  }

  Widget _buildIconField({required IconData icon, required String label, required TextEditingController controller, TextInputType keyboard = TextInputType.text, int minLines = 1, int maxLines = 1}) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(color: const Color(0xFFFFF7ED), borderRadius: BorderRadius.circular(12)),
          child: Icon(icon, color: const Color(0xFF8F4E1E)),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: TextField(
            controller: controller,
            keyboardType: keyboard,
            minLines: minLines,
            maxLines: maxLines,
            decoration: InputDecoration(hintText: label, border: InputBorder.none),
          ),
        ),
      ],
    );
  }

  Widget _summaryRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: Text(label, style: const TextStyle(fontSize: 12, color: Color(0xFF6D5540)))),
        Expanded(child: Text(value, textAlign: TextAlign.right, style: const TextStyle(fontWeight: FontWeight.w800))),
      ],
    );
  }
}
