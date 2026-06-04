import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../models/property_model.dart';
import '../../services/property_service.dart';

// ─────────────────────────────────────────────────────────────────
// DATA MODEL LOKAL: STATUS KETERSEDIAAN
// ─────────────────────────────────────────────────────────────────
enum _AvailabilityStatus { tersedia, hampirHabis, tidakTersedia }

extension _AvailabilityStatusExt on _AvailabilityStatus {
  String get label {
    switch (this) {
      case _AvailabilityStatus.tersedia:
        return 'Tersedia';
      case _AvailabilityStatus.hampirHabis:
        return 'Hampir Habis';
      case _AvailabilityStatus.tidakTersedia:
        return 'Tidak Tersedia';
    }
  }

  Color get badgeBg {
    switch (this) {
      case _AvailabilityStatus.tersedia:
        return const Color(0xFFDFF7E6);
      case _AvailabilityStatus.hampirHabis:
        return const Color(0xFFFFF3D9);
      case _AvailabilityStatus.tidakTersedia:
        return const Color(0xFFFCE8E6);
    }
  }

  Color get badgeFg {
    switch (this) {
      case _AvailabilityStatus.tersedia:
        return const Color(0xFF1F7A45);
      case _AvailabilityStatus.hampirHabis:
        return const Color(0xFF9A6700);
      case _AvailabilityStatus.tidakTersedia:
        return const Color(0xFFC0392B);
    }
  }

  Color get dotColor {
    switch (this) {
      case _AvailabilityStatus.tersedia:
        return const Color(0xFF3DAA6E);
      case _AvailabilityStatus.hampirHabis:
        return const Color(0xFFE9A800);
      case _AvailabilityStatus.tidakTersedia:
        return const Color(0xFFD94F3D);
    }
  }
}

// Menentukan status berdasarkan stok unit (simulasi logika backend)
_AvailabilityStatus _resolveStatus(PropertyModel p) {
  // Simulasi stok unit — ganti dengan p.availableUnits jika field tersedia di PropertyModel Anda
  final units = _simulateUnits(p);
  if (units == 0) return _AvailabilityStatus.tidakTersedia;
  if (units <= 2) return _AvailabilityStatus.hampirHabis;
  return _AvailabilityStatus.tersedia;
}

int _simulateUnits(PropertyModel p) {
  // Simulasi stok dari hash ID agar konsisten
  return (p.id % 7);
}

int _getUnits(PropertyModel p) {
  return _simulateUnits(p);
}

// ─────────────────────────────────────────────────────────────────
// HALAMAN UTAMA
// ─────────────────────────────────────────────────────────────────
class MarketingPropertyAvailabilityPage extends StatefulWidget {
  const MarketingPropertyAvailabilityPage({super.key});

  @override
  State<MarketingPropertyAvailabilityPage> createState() =>
      _MarketingPropertyAvailabilityPageState();
}

class _MarketingPropertyAvailabilityPageState
    extends State<MarketingPropertyAvailabilityPage> {
  final PropertyService _propertyService = PropertyService();
  final TextEditingController _searchController = TextEditingController();

  bool _isLoading = true;
  String? _errorMessage;
  List<PropertyModel> _allProperties = const [];
  String _activeFilter = 'semua'; // 'semua' | 'tersedia' | 'hampirHabis' | 'tidakTersedia'
  String _searchQuery = '';

  // Pagination
  int _currentPage = 1;
  int _perPage = 10;

  @override
  void initState() {
    super.initState();
    _loadProperties();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadProperties() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final response = await _propertyService.getProperties();
    if (!mounted) return;

    if (response.statusCode < 200 || response.statusCode >= 300) {
      setState(() {
        _errorMessage = _propertyService.parseMessage(response.body);
        _isLoading = false;
      });
      return;
    }

    setState(() {
      _allProperties = _propertyService.parseProperties(response.body);
      _isLoading = false;
      _currentPage = 1;
    });
  }

  List<PropertyModel> get _filteredProperties {
    var list = _allProperties.where((p) {
      // Filter status
      if (_activeFilter != 'semua') {
        final status = _resolveStatus(p);
        if (_activeFilter == 'tersedia' && status != _AvailabilityStatus.tersedia) return false;
        if (_activeFilter == 'hampirHabis' && status != _AvailabilityStatus.hampirHabis) return false;
        if (_activeFilter == 'tidakTersedia' && status != _AvailabilityStatus.tidakTersedia) return false;
      }
      // Filter pencarian
      if (_searchQuery.trim().isNotEmpty) {
        final q = _searchQuery.toLowerCase();
        return p.title.toLowerCase().contains(q) ||
            p.location.toLowerCase().contains(q);
      }
      return true;
    }).toList();
    return list;
  }

  int get _totalPages => (_filteredProperties.length / _perPage).ceil().clamp(1, 9999);

  List<PropertyModel> get _pagedProperties {
    final all = _filteredProperties;
    final start = (_currentPage - 1) * _perPage;
    final end = (start + _perPage).clamp(0, all.length);
    if (start >= all.length) return const [];
    return all.sublist(start, end);
  }

  int _countByFilter(String filter) {
    if (filter == 'semua') return _allProperties.length;
    return _allProperties.where((p) {
      final status = _resolveStatus(p);
      if (filter == 'tersedia') return status == _AvailabilityStatus.tersedia;
      if (filter == 'hampirHabis') return status == _AvailabilityStatus.hampirHabis;
      if (filter == 'tidakTersedia') return status == _AvailabilityStatus.tidakTersedia;
      return true;
    }).length;
  }

  void _setFilter(String filter) {
    if (_activeFilter == filter) return;
    setState(() {
      _activeFilter = filter;
      _currentPage = 1;
    });
  }

  void _setPage(int page) {
    setState(() => _currentPage = page);
  }

  // Dialog ubah status properti
  Future<void> _showUbahStatusDialog(PropertyModel property) async {
    _AvailabilityStatus? selected = _resolveStatus(property);

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Ubah Status Ketersediaan',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 4),
              Text(
                property.title,
                style: const TextStyle(fontSize: 13, color: Color(0xFF7A6552), fontWeight: FontWeight.w600),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: _AvailabilityStatus.values.map((status) {
              final isSelected = selected == status;
              return GestureDetector(
                onTap: () => setDialogState(() => selected = status),
                child: Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isSelected ? status.badgeBg : const Color(0xFFFAF5EF),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isSelected ? status.dotColor : const Color(0xFFE9D7BF),
                      width: isSelected ? 1.5 : 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: status.dotColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        status.label,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: isSelected ? status.badgeFg : const Color(0xFF3A2B1F),
                        ),
                      ),
                      const Spacer(),
                      if (isSelected)
                        Icon(Icons.check_circle_rounded, color: status.dotColor, size: 18),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Batal'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: const Color(0xFF8F4E1E)),
              onPressed: () {
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Status "${property.title}" diubah ke ${selected?.label}'),
                    backgroundColor: const Color(0xFF3DAA6E),
                  ),
                );
                // TODO: Panggil API update status di sini
              },
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F3EC),
      body: Column(
        children: [
          _buildHeader(context),
          if (!_isLoading && _errorMessage == null) ...[
            _buildSummaryStats(),
            _buildFilterAndSearch(),
          ],
          Expanded(
            child: RefreshIndicator(
              color: const Color(0xFF8F4E1E),
              onRefresh: _loadProperties,
              child: _buildBody(),
            ),
          ),
          if (!_isLoading && _errorMessage == null && _filteredProperties.isNotEmpty)
            _buildPaginationBar(),
        ],
      ),
    );
  }

  // ── HEADER GRADIENT ────────────────────────────────────────────
  Widget _buildHeader(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.fromLTRB(16, 16, 16, 4),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: const LinearGradient(
            colors: [Color(0xFF3B1000), Color(0xFF8F4E1E)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF5C1E04).withOpacity(0.15),
              blurRadius: 14,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Stack(
          children: [
            // Lingkaran dekoratif kanan atas
            Positioned(
              right: -20,
              top: -20,
              child: Container(
                width: 150,
                height: 150,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withOpacity(0.05),
                ),
              ),
            ),
            Positioned(
              right: 28,
              top: 24,
              child: Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withOpacity(0.07),
                ),
              ),
            ),
            // Ikon dekoratif kanan
            const Positioned(
              right: 20,
              top: 0,
              bottom: 0,
              child: Center(
                child: Row(
                  children: [
                    Icon(Icons.home_work_outlined, size: 72, color: Colors.white10),
                    SizedBox(width: 8),
                    Icon(Icons.checklist_rounded, size: 60, color: Colors.white10),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 18),
                      onPressed: () {
                        if (Navigator.canPop(context)) {
                          Navigator.pop(context);
                        } else {
                          Navigator.pushReplacementNamed(context, '/home', arguments: {'selectedIndex': 3});
                        }
                      },
                      padding: const EdgeInsets.all(10),
                      constraints: const BoxConstraints(),
                    ),
                  ),
                  const SizedBox(width: 16),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Konfirmasi Ketersediaan Properti',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                            height: 1.15,
                          ),
                        ),
                        SizedBox(height: 6),
                        Text(
                          'Kelola dan konfirmasi ketersediaan unit properti Anda',
                          style: TextStyle(fontSize: 13, color: Colors.white70, height: 1.4),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── SUMMARY STATS (4 KOLOM) ────────────────────────────────────
  Widget _buildSummaryStats() {
    final total = _allProperties.length;
    final tersedia = _countByFilter('tersedia');
    final hampirHabis = _countByFilter('hampirHabis');
    final tidakTersedia = _countByFilter('tidakTersedia');

    final stats = [
      _StatItem(
        icon: Icons.home_rounded,
        iconBg: const Color(0xFFFFF0E0),
        iconColor: const Color(0xFFCB7D2A),
        count: total,
        label: 'Total Properti',
        sublabel: 'Semua properti terdaftar',
      ),
      _StatItem(
        icon: Icons.check_circle_rounded,
        iconBg: const Color(0xFFE6F7EE),
        iconColor: const Color(0xFF3DAA6E),
        count: tersedia,
        label: 'Tersedia',
        sublabel: 'Unit siap untuk dijual',
      ),
      _StatItem(
        icon: Icons.hourglass_bottom_rounded,
        iconBg: const Color(0xFFFFF3D9),
        iconColor: const Color(0xFFE9A800),
        count: hampirHabis,
        label: 'Hampir Habis',
        sublabel: 'Stok unit terbatas',
      ),
      _StatItem(
        icon: Icons.cancel_rounded,
        iconBg: const Color(0xFFFCE8E6),
        iconColor: const Color(0xFFD94F3D),
        count: tidakTersedia,
        label: 'Tidak Tersedia',
        sublabel: 'Unit sudah habis',
      ),
    ];

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE9D7BF)),
        boxShadow: const [
          BoxShadow(color: Color(0x06000000), blurRadius: 10, offset: Offset(0, 3)),
        ],
      ),
      child: Row(
        children: stats.map((stat) {
          return Expanded(
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: stat.iconBg,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(stat.icon, color: stat.iconColor, size: 20),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${stat.count}',
                        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Color(0xFF2A1A0E)),
                      ),
                      Text(
                        stat.label,
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Color(0xFF2A1A0E)),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        stat.sublabel,
                        style: const TextStyle(fontSize: 10, color: Color(0xFF9A8070)),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  // ── FILTER TAB + SEARCH ────────────────────────────────────────
  Widget _buildFilterAndSearch() {
    final filters = [
      ('semua', 'Semua', _countByFilter('semua')),
      ('tersedia', 'Tersedia', _countByFilter('tersedia')),
      ('hampirHabis', 'Hampir Habis', _countByFilter('hampirHabis')),
      ('tidakTersedia', 'Tidak Tersedia', _countByFilter('tidakTersedia')),
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
      child: Row(
        children: [
          // Filter chips
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              child: Row(
                children: filters.map((f) {
                  final key = f.$1;
                  final label = f.$2;
                  final count = f.$3;
                  final isActive = _activeFilter == key;

                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: GestureDetector(
                      onTap: () => _setFilter(key),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 160),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                        decoration: BoxDecoration(
                          color: isActive ? const Color(0xFF8F4E1E) : Colors.white,
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: isActive ? const Color(0xFF8F4E1E) : const Color(0xFFE0CCBA),
                          ),
                          boxShadow: isActive
                              ? [const BoxShadow(color: Color(0x228F4E1E), blurRadius: 8, offset: Offset(0, 2))]
                              : [],
                        ),
                        child: Row(
                          children: [
                            Text(
                              label,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: isActive ? Colors.white : const Color(0xFF5A3A22),
                              ),
                            ),
                            if (count > 0) ...[
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                                decoration: BoxDecoration(
                                  color: isActive ? Colors.white.withOpacity(0.25) : const Color(0xFFE7CCAE),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  '$count',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                    color: isActive ? Colors.white : const Color(0xFF8F4E1E),
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          const SizedBox(width: 8),
          // Search bar
          Container(
            width: 220,
            height: 40,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: const Color(0xFFE0CCBA)),
            ),
            child: TextField(
              controller: _searchController,
              onChanged: (v) => setState(() {
                _searchQuery = v;
                _currentPage = 1;
              }),
              style: const TextStyle(fontSize: 13, color: Color(0xFF3A2B1F)),
              decoration: const InputDecoration(
                hintText: 'Cari nama properti atau lokasi...',
                hintStyle: TextStyle(fontSize: 12, color: Color(0xFFBBA899)),
                prefixIcon: Icon(Icons.search_rounded, size: 18, color: Color(0xFF9A8070)),
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(vertical: 10),
                isDense: true,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── BODY ───────────────────────────────────────────────────────
  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator(color: Color(0xFF8F4E1E)));
    }

    if (_errorMessage != null) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(24),
        children: [
          _MessageCard(
            icon: Icons.cloud_off_rounded,
            iconColor: const Color(0xFFD94F3D),
            iconBg: const Color(0xFFFCE8E6),
            title: 'Gagal memuat properti',
            message: _errorMessage!,
            action: FilledButton.icon(
              style: FilledButton.styleFrom(backgroundColor: const Color(0xFF8F4E1E)),
              onPressed: _loadProperties,
              icon: const Icon(Icons.refresh_rounded, size: 16),
              label: const Text('Coba lagi'),
            ),
          ),
        ],
      );
    }

    if (_filteredProperties.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(24),
        children: [
          _MessageCard(
            icon: Icons.home_work_rounded,
            iconColor: const Color(0xFF8F4E1E),
            iconBg: const Color(0xFFFFF0E0),
            title: _searchQuery.isNotEmpty || _activeFilter != 'semua'
                ? 'Tidak ada properti ditemukan'
                : 'Belum ada properti tersedia',
            message: _searchQuery.isNotEmpty || _activeFilter != 'semua'
                ? 'Coba ubah filter atau kata kunci pencarian Anda.'
                : 'Data properti aktif akan muncul di sini.',
          ),
        ],
      );
    }

    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      itemCount: _pagedProperties.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final property = _pagedProperties[index];
        return _PropertyCard(
          property: property,
          status: _resolveStatus(property),
          units: _getUnits(property),
          onDetail: () => Navigator.pushNamed(context, '/property-detail', arguments: property.id),
          onUbahStatus: () => _showUbahStatusDialog(property),
        );
      },
    );
  }

  // ── PAGINATION ─────────────────────────────────────────────────
  Widget _buildPaginationBar() {
    final total = _filteredProperties.length;
    final startItem = ((_currentPage - 1) * _perPage) + 1;
    final endItem = (_currentPage * _perPage).clamp(0, total);

    // Buat daftar halaman yang ditampilkan (maks 5 tombol + ellipsis)
    List<int?> pages = _buildPageList(_currentPage, _totalPages);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFEDE0CF))),
      ),
      child: Row(
        children: [
          Text(
            'Menampilkan $startItem – $endItem dari $total properti',
            style: const TextStyle(fontSize: 12, color: Color(0xFF7A6552), fontWeight: FontWeight.w600),
          ),
          const Spacer(),
          // Tombol prev
          _PageBtn(
            icon: Icons.chevron_left_rounded,
            enabled: _currentPage > 1,
            onTap: () => _setPage(_currentPage - 1),
          ),
          const SizedBox(width: 4),
          // Tombol halaman
          ...pages.map((p) {
            if (p == null) {
              return const Padding(
                padding: EdgeInsets.symmetric(horizontal: 4),
                child: Text('...', style: TextStyle(color: Color(0xFF9A8070), fontWeight: FontWeight.w700)),
              );
            }
            final isActive = p == _currentPage;
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: GestureDetector(
                onTap: () => _setPage(p),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 140),
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: isActive ? const Color(0xFF8F4E1E) : Colors.transparent,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: isActive ? const Color(0xFF8F4E1E) : const Color(0xFFE0CCBA),
                    ),
                  ),
                  child: Center(
                    child: Text(
                      '$p',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: isActive ? Colors.white : const Color(0xFF5A3A22),
                      ),
                    ),
                  ),
                ),
              ),
            );
          }),
          const SizedBox(width: 4),
          // Tombol next
          _PageBtn(
            icon: Icons.chevron_right_rounded,
            enabled: _currentPage < _totalPages,
            onTap: () => _setPage(_currentPage + 1),
          ),
          const SizedBox(width: 12),
          // Per page selector
          _PerPageSelector(
            value: _perPage,
            onChanged: (v) => setState(() {
              _perPage = v;
              _currentPage = 1;
            }),
          ),
        ],
      ),
    );
  }

  List<int?> _buildPageList(int current, int total) {
    if (total <= 7) return List.generate(total, (i) => i + 1);
    final pages = <int?>[1];
    if (current > 3) pages.add(null);
    for (int i = (current - 1).clamp(2, total - 1); i <= (current + 1).clamp(2, total - 1); i++) {
      pages.add(i);
    }
    if (current < total - 2) pages.add(null);
    if (total > 1) pages.add(total);
    return pages;
  }
}

// ─────────────────────────────────────────────────────────────────
// KARTU PROPERTI
// ─────────────────────────────────────────────────────────────────
class _PropertyCard extends StatelessWidget {
  final PropertyModel property;
  final _AvailabilityStatus status;
  final int units;
  final VoidCallback onDetail;
  final VoidCallback onUbahStatus;

  const _PropertyCard({
    required this.property,
    required this.status,
    required this.units,
    required this.onDetail,
    required this.onUbahStatus,
  });

  String get _imageUrl {
    if (property.gallery.isNotEmpty && property.gallery.first.imageUrl.isNotEmpty) {
      return property.gallery.first.imageUrl;
    }
    return property.thumbnailUrl;
  }

  String _formatLastUpdated() {
    // Simulasi: tampilkan tanggal saat ini sebagai placeholder
    final now = DateTime.now();
    final formatter = DateFormat('dd MMM yyyy, HH:mm');
    return '${formatter.format(now)} WIB';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE9D7BF)),
        boxShadow: const [
          BoxShadow(color: Color(0x07000000), blurRadius: 10, offset: Offset(0, 3)),
        ],
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ── FOTO PROPERTI ──────────────────────────────────
            ClipRRect(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(18),
                bottomLeft: Radius.circular(18),
              ),
              child: SizedBox(
                width: 140,
                child: _imageUrl.isNotEmpty
                    ? Image.network(
                        _imageUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => _PhotoPlaceholder(),
                      )
                    : _PhotoPlaceholder(),
              ),
            ),

            // ── KONTEN TENGAH ──────────────────────────────────
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Judul
                    Text(
                      property.title,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF2A1A0E),
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 3),
                    // Lokasi
                    Row(
                      children: [
                        const Icon(Icons.location_on_outlined, size: 13, color: Color(0xFF8A6A48)),
                        const SizedBox(width: 3),
                        Expanded(
                          child: Text(
                            property.location,
                            style: const TextStyle(fontSize: 12, color: Color(0xFF8A6A48)),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    // Spesifikasi chips — sesuaikan dengan field di PropertyModel Anda
                    // Contoh: tambahkan property.type, property.landArea, dst.
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        if (property.category.isNotEmpty)
                          _SpecChip(label: property.category),
                      ],
                    ),
                    const SizedBox(height: 10),
                    // Deskripsi singkat
                    Text(
                      'Deskripsi',
                      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: Color(0xFFCB7D2A)),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      property.shortDescription,
                      style: const TextStyle(fontSize: 12, color: Color(0xFF5A4535), height: 1.4),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ),

            // ── DIVIDER ────────────────────────────────────────
            Container(width: 1, color: const Color(0xFFEEDDCC)),

            // ── PANEL KANAN: STATUS + AKSI ─────────────────────
            SizedBox(
              width: 180,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header panel kanan
                    Row(
                      children: [
                        const Text(
                          'Status',
                          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Color(0xFF9A8070)),
                        ),
                        const Spacer(),
                        GestureDetector(
                          onTap: onUbahStatus,
                          child: const Icon(Icons.more_vert_rounded, size: 18, color: Color(0xFF9A8070)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    // Badge status
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: status.badgeBg,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 7,
                            height: 7,
                            decoration: BoxDecoration(color: status.dotColor, shape: BoxShape.circle),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            status.label,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: status.badgeFg,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    // Stok unit
                    const Text(
                      'Stok Unit',
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Color(0xFF9A8070)),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$units unit',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        color: units == 0
                            ? const Color(0xFFD94F3D)
                            : units <= 2
                                ? const Color(0xFFE9A800)
                                : const Color(0xFF2A1A0E),
                      ),
                    ),
                    const SizedBox(height: 12),
                    // Terakhir diperbarui
                    const Text(
                      'Terakhir Diperbarui',
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Color(0xFF9A8070)),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _formatLastUpdated(),
                      style: const TextStyle(fontSize: 11, color: Color(0xFF5A4535), fontWeight: FontWeight.w600),
                    ),
                    const Spacer(),
                    // Tombol aksi
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: onDetail,
                        icon: const Icon(Icons.visibility_outlined, size: 14),
                        label: const Text('Lihat Detail', style: TextStyle(fontSize: 12)),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFF8F4E1E),
                          side: const BorderSide(color: Color(0xFF8F4E1E)),
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: onUbahStatus,
                        icon: const Icon(Icons.edit_outlined, size: 14),
                        label: const Text('Ubah Status', style: TextStyle(fontSize: 12)),
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFF8F4E1E),
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────
// KOMPONEN PENDUKUNG
// ─────────────────────────────────────────────────────────────────

class _StatItem {
  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final int count;
  final String label;
  final String sublabel;
  const _StatItem({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.count,
    required this.label,
    required this.sublabel,
  });
}

class _PhotoPlaceholder extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFF5EAD8),
      child: const Center(
        child: Icon(Icons.home_work_outlined, size: 36, color: Color(0xFFCB9A6A)),
      ),
    );
  }
}

class _SpecChip extends StatelessWidget {
  final String label;
  const _SpecChip({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: const Color(0xFFF5ECD8),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Color(0xFF7A5230)),
      ),
    );
  }
}

class _MessageCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final String title;
  final String message;
  final Widget? action;

  const _MessageCard({
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.title,
    required this.message,
    this.action,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE9D7BF)),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: iconBg, shape: BoxShape.circle),
            child: Icon(icon, size: 36, color: iconColor),
          ),
          const SizedBox(height: 14),
          Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          Text(message, textAlign: TextAlign.center, style: const TextStyle(fontSize: 13, color: Color(0xFF6D5540))),
          if (action != null) ...[
            const SizedBox(height: 16),
            action!,
          ],
        ],
      ),
    );
  }
}

class _PageBtn extends StatelessWidget {
  final IconData icon;
  final bool enabled;
  final VoidCallback onTap;

  const _PageBtn({required this.icon, required this.enabled, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: const Color(0xFFE0CCBA)),
        ),
        child: Icon(icon, size: 20, color: enabled ? const Color(0xFF5A3A22) : const Color(0xFFCCBBAA)),
      ),
    );
  }
}

class _PerPageSelector extends StatelessWidget {
  final int value;
  final ValueChanged<int> onChanged;

  const _PerPageSelector({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE0CCBA)),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<int>(
          value: value,
          isDense: true,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFF3A2B1F)),
          items: [5, 10, 20, 50].map((v) => DropdownMenuItem(
            value: v,
            child: Text('$v / halaman'),
          )).toList(),
          onChanged: (v) { if (v != null) onChanged(v); },
        ),
      ),
    );
  }
}