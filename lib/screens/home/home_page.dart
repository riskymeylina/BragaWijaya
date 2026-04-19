import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../models/property_model.dart';
import '../../services/auth_service.dart';
import '../../services/property_service.dart';
import '../../widgets/bottom_nav_section.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final AuthService _authService = AuthService();
  final PropertyService _propertyService = PropertyService();
  final ImagePicker _imagePicker = ImagePicker();
  final PageController _promoController = PageController(viewportFraction: 0.87);
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  Timer? _promoTimer;

  int _selectedNavIndex = 0;
  int _activePromoIndex = 0;
  int _activeCategoryIndex = 0;
  String _userName = 'Pengguna';
  String _userRole = UserRoles.buyer;
  String _userLocation = 'Mendeteksi lokasi...';
  String? _profilePhotoPath;
  Uint8List? _profilePhotoBytes;
  bool _isUploadingProfilePhoto = false;
  bool _isLoadingProperties = true;
  String? _propertyErrorMessage;
  List<PropertyModel> _featuredProperties = const [];
  List<PropertyModel> _properties = const [];

  final List<String> _brands = ['Astana', 'Griya', 'Prime', 'Urban', 'Vista'];
  final List<String> _sizes = ['Kecil', 'Sedang', 'Besar', 'XL', '2XL'];

  List<PropertyModel> get _quickRecommendationProperties => _properties.take(4).toList();

  List<PropertyModel> get _selectedCategoryProperties {
    final selectedCategory = _categories[_activeCategoryIndex].label.toLowerCase();
    final filtered = _quickRecommendationProperties
        .where((property) => property.category.toLowerCase() == selectedCategory)
        .toList();
    return filtered.isNotEmpty ? filtered : _quickRecommendationProperties;
  }

  void _openPropertyDetail(PropertyModel property) {
    Navigator.pushNamed(context, '/property-detail', arguments: property.id);
  }

  Future<void> _loadProperties() async {
    if (mounted) {
      setState(() {
        _isLoadingProperties = true;
        _propertyErrorMessage = null;
      });
    }

    final responses = await Future.wait([
      _propertyService.getProperties(featuredOnly: true),
      _propertyService.getProperties(),
    ]);

    final featuredResponse = responses[0];
    final listResponse = responses[1];

    if (featuredResponse.statusCode < 200 || featuredResponse.statusCode >= 300) {
      if (!mounted) return;
      setState(() {
        _propertyErrorMessage = _propertyService.parseMessage(featuredResponse.body);
        _isLoadingProperties = false;
      });
      return;
    }

    if (listResponse.statusCode < 200 || listResponse.statusCode >= 300) {
      if (!mounted) return;
      setState(() {
        _propertyErrorMessage = _propertyService.parseMessage(listResponse.body);
        _isLoadingProperties = false;
      });
      return;
    }

    final featuredProperties = _propertyService.parseProperties(featuredResponse.body);
    final properties = _propertyService.parseProperties(listResponse.body);

    if (!mounted) return;
    setState(() {
      _featuredProperties = featuredProperties;
      _properties = properties;
      _activePromoIndex = 0;
      _isLoadingProperties = false;
    });
  }


  static const List<_OfficeBranch> _branches = [
    _OfficeBranch(
      name: 'Kantor Pusat Bandung',
      address: 'Jl. Asia Afrika No. 120, Bandung',
      mapQuery: 'Jl. Asia Afrika No. 120 Bandung',
      phone: '(022) 423-1001',
    ),
    _OfficeBranch(
      name: 'Cabang Cimahi',
      address: 'Jl. Amir Machmud No. 302, Cimahi',
      mapQuery: 'Jl. Amir Machmud No. 302 Cimahi',
      phone: '(022) 665-7712',
    ),
    _OfficeBranch(
      name: 'Cabang Sumedang',
      address: 'Jl. Prabu Gajah Agung No. 15, Sumedang',
      mapQuery: 'Jl. Prabu Gajah Agung No. 15 Sumedang',
      phone: '(0261) 205-443',
    ),
    _OfficeBranch(
      name: 'Cabang Garut',
      address: 'Jl. Cimanuk No. 88, Garut',
      mapQuery: 'Jl. Cimanuk No. 88 Garut',
      phone: '(0262) 334-908',
    ),
  ];

  static const List<_CategoryData> _categories = [
    _CategoryData(
      icon: Icons.house_rounded,
      label: 'Rumah',
      subtitle: 'Hunian keluarga',
      accent: Color(0xFFCC7A2E),
    ),
    _CategoryData(
      icon: Icons.apartment_rounded,
      label: 'Kos',
      subtitle: 'Sewa harian-bulanan',
      accent: Color(0xFFB56A23),
    ),
    _CategoryData(
      icon: Icons.storefront_rounded,
      label: 'Ruko',
      subtitle: 'Untuk usaha',
      accent: Color(0xFFA65A18),
    ),
    _CategoryData(
      icon: Icons.villa_rounded,
      label: 'Villa',
      subtitle: 'Liburan premium',
      accent: Color(0xFF8E4E16),
    ),
  ];

  @override
  void initState() {
    super.initState();
    _checkSessionAndLoadUser();
    _loadCurrentLocation();
    _loadProperties();
    _startPromoAutoScroll();
  }

  @override
  void dispose() {
    _promoTimer?.cancel();
    _promoController.dispose();
    super.dispose();
  }

  void _startPromoAutoScroll() {
    _promoTimer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!mounted || !_promoController.hasClients || _featuredProperties.length < 2) {
        return;
      }

      final next = (_activePromoIndex + 1) % _featuredProperties.length;
      _promoController.animateToPage(
        next,
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeOutCubic,
      );
    });
  }

  Future<void> _loadCurrentLocation() async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        if (!mounted) return;
        setState(() => _userLocation = 'Layanan lokasi nonaktif');
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied) {
        if (!mounted) return;
        setState(() => _userLocation = 'Izin lokasi ditolak');
        return;
      }

      if (permission == LocationPermission.deniedForever) {
        if (!mounted) return;
        setState(() => _userLocation = 'Izin lokasi ditolak permanen');
        return;
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
        ),
      );

      final resolvedLocation = await _resolveLocationLabel(position);

      if (!mounted) return;
      setState(() => _userLocation = resolvedLocation);
    } catch (_) {
      if (!mounted) return;
      setState(() => _userLocation = 'Lokasi tidak tersedia');
    }
  }

  Future<String> _resolveLocationLabel(Position position) async {
    try {
      final placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );

      if (placemarks.isNotEmpty) {
        final place = placemarks.first;
        final area = (place.subLocality ?? place.locality ?? '').trim();
        final city = (place.locality ?? place.subAdministrativeArea ?? '').trim();
        final province = (place.administrativeArea ?? '').trim();

        final parts = <String>[];
        if (area.isNotEmpty) parts.add(area);
        if (city.isNotEmpty && city != area) parts.add(city);
        if (province.isNotEmpty && province != city) parts.add(province);

        if (parts.isNotEmpty) {
          return parts.join(', ');
        }
      }
    } catch (_) {
      if (!kIsWeb) {
        return 'Lokasi pengguna';
      }
    }

    if (kIsWeb) {
      final osmLocation = await _resolveLocationFromOpenStreetMap(position);
      if (osmLocation != null) {
        return osmLocation;
      }

      return 'Koordinat ${position.latitude.toStringAsFixed(5)}, ${position.longitude.toStringAsFixed(5)}';
    }

    return 'Lokasi pengguna';
  }

  Future<String?> _resolveLocationFromOpenStreetMap(Position position) async {
    try {
      final uri = Uri.https('nominatim.openstreetmap.org', '/reverse', {
        'format': 'jsonv2',
        'lat': position.latitude.toString(),
        'lon': position.longitude.toString(),
        'zoom': '10',
        'addressdetails': '1',
      });

      final response = await http.get(
        uri,
        headers: {
          'Accept': 'application/json',
        },
      );

      if (response.statusCode < 200 || response.statusCode >= 300) {
        return null;
      }

      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) {
        return null;
      }

      final address = decoded['address'];
      if (address is! Map) {
        return null;
      }

      final normalizedAddress = Map<String, dynamic>.from(address);
      final city = (
        normalizedAddress['city'] ??
        normalizedAddress['town'] ??
        normalizedAddress['municipality'] ??
        normalizedAddress['county'] ??
        normalizedAddress['state_district'] ??
        ''
      ).toString().trim();
      final province = (normalizedAddress['state'] ?? '').toString().trim();

      final parts = <String>[];
      if (city.isNotEmpty) parts.add(city);
      if (province.isNotEmpty && province != city) parts.add(province);

      if (parts.isEmpty) {
        return null;
      }

      return parts.join(', ');
    } catch (_) {
      return null;
    }
  }

  Future<void> _retryLoadLocation() async {
    if (!mounted) return;
    setState(() => _userLocation = 'Mendeteksi lokasi...');
    await _loadCurrentLocation();
  }

  Future<void> _openBrowserLocationSettings() async {
    if (!kIsWeb) return;

    final settingsUri = Uri.parse('chrome://settings/content/location');
    final launched = await launchUrl(settingsUri);
    if (!launched && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Izinkan akses lokasi pada browser lalu coba lagi.')),
      );
    }
  }

  void _handleLocationTap() {
    if (_userLocation == 'Izin lokasi ditolak' || _userLocation == 'Izin lokasi ditolak permanen') {
      _openBrowserLocationSettings();
      return;
    }

    _retryLoadLocation();
  }

  String get _locationHintText {
    if (_userLocation == 'Izin lokasi ditolak' || _userLocation == 'Izin lokasi ditolak permanen') {
      return kIsWeb
          ? '$_userLocation • Tap untuk cek izin browser'
          : '$_userLocation • Tap untuk coba lagi';
    }

    return _userLocation;
  }

  Color get _locationHintColor {
    if (_userLocation == 'Izin lokasi ditolak' || _userLocation == 'Izin lokasi ditolak permanen') {
      return const Color(0xFF9C3F1C);
    }

    return const Color(0xFF6D5540);
  }

  FontWeight get _locationHintWeight {
    if (_userLocation == 'Izin lokasi ditolak' || _userLocation == 'Izin lokasi ditolak permanen') {
      return FontWeight.w700;
    }

    return FontWeight.w500;
  }

  TextDecoration get _locationHintDecoration {
    if (_userLocation == 'Izin lokasi ditolak' || _userLocation == 'Izin lokasi ditolak permanen') {
      return TextDecoration.underline;
    }

    return TextDecoration.none;
  }

  MouseCursor get _locationCursor => SystemMouseCursors.click;

  Future<void> _checkSessionAndLoadUser() async {
    final session = await _authService.restoreSession();

    if (session == null || (session['token'] ?? '').toString().isEmpty) {
      if (!mounted) return;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Silakan login atau daftar terlebih dahulu.'),
            behavior: SnackBarBehavior.floating,
          ),
        );
        Navigator.pushReplacementNamed(context, '/login');
      });
      return;
    }

    if (!mounted) return;
    setState(() {
      _userName = (session['name'] ?? 'Pengguna').toString();
      _userRole = UserRoles.normalize(session['role']?.toString());
      _profilePhotoPath = session['profilePhotoPath']?.toString();
    });
  }

  Future<void> _uploadProfilePhoto(XFile picked) async {
    final previousBytes = _profilePhotoBytes;

    if (!mounted) return;
    setState(() => _isUploadingProfilePhoto = true);

    try {
      final response = await _authService.uploadProfilePhoto(picked);
      final body = jsonDecode(response.body) as Map<String, dynamic>;

      if (response.statusCode < 200 || response.statusCode >= 300) {
        if (!mounted) return;
        setState(() => _profilePhotoBytes = previousBytes);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text((body['message'] ?? 'Upload foto profil gagal').toString())),
        );
        return;
      }

      final session = _authService.getSession();
      if (!mounted) return;
      setState(() {
        _profilePhotoPath = session?['profilePhotoPath']?.toString();
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Foto profil berhasil diperbarui.')),
      );
    } catch (_) {
      if (!mounted) return;
      setState(() => _profilePhotoBytes = previousBytes);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal mengunggah foto profil. Coba lagi.')),
      );
    } finally {
      if (mounted) {
        setState(() => _isUploadingProfilePhoto = false);
      }
    }
  }

  Widget _buildProfileAvatar() {
    final profilePhotoUrl = _authService.resolveProfilePhotoUrl(_profilePhotoPath);

    if (_profilePhotoBytes != null) {
      return Image.memory(_profilePhotoBytes!, fit: BoxFit.cover);
    }

    if (profilePhotoUrl != null) {
      return Image.network(
        profilePhotoUrl,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => Image.asset(
          'assets/images/logo.jpg',
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => const Icon(
            Icons.person_rounded,
            size: 42,
            color: Colors.white,
          ),
        ),
      );
    }

    return Image.asset(
      'assets/images/logo.jpg',
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => const Icon(
        Icons.person_rounded,
        size: 42,
        color: Colors.white,
      ),
    );
  }

  bool get _canChangeProfilePhoto => !_isUploadingProfilePhoto;

  bool get _isMarketing => _userRole == UserRoles.marketing;
  bool get _isAdmin => _userRole == UserRoles.admin;

  void _goToRoute(String route) {
    if (route == '/home') {
      setState(() => _selectedNavIndex = 0);
      return;
    }
    Navigator.pushNamed(context, route);
  }

  void _openSideMenu() {
    _scaffoldKey.currentState?.openDrawer();
  }

  Future<void> _handleDrawerTap(String key) async {
    Navigator.pop(context);

    if (!mounted) return;

    switch (key) {
      case 'beranda':
        setState(() => _selectedNavIndex = 0);
        return;
      case 'promo':
        _goToRoute('/promo-properti');
        return;
      case 'profile':
        setState(() => _selectedNavIndex = 4);
        return;
      case 'lokasi':
        setState(() => _selectedNavIndex = 1);
        return;
      case 'simpan':
        setState(() => _selectedNavIndex = 2);
        return;
      case 'konsultasi':
        setState(() => _selectedNavIndex = 3);
        return;
      case 'notification':
        _goToRoute('/notifications');
        return;
      case 'pengaturan':
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Menu Pengaturan akan segera tersedia.')),
        );
        return;
      case 'help':
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Hubungi admin untuk bantuan.')),
        );
        return;
      case 'logout':
        await _authService.clearSession();
        if (!mounted) return;
        Navigator.pushReplacementNamed(context, '/login');
        return;
    }
  }

  Future<void> _openBranchMap(_OfficeBranch branch) async {
    final encoded = Uri.encodeComponent(branch.mapQuery);
    final uri = Uri.parse('https://www.google.com/maps/search/?api=1&query=$encoded');

    final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!launched && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Tidak bisa membuka maps untuk ${branch.name}')),
      );
    }
  }

  Future<void> _pickProfilePhoto(ImageSource source) async {
    try {
      final picked = await _imagePicker.pickImage(
        source: source,
        imageQuality: 85,
        maxWidth: 1200,
      );

      if (picked == null) return;

      final bytes = await picked.readAsBytes();
      if (!mounted) return;

      setState(() => _profilePhotoBytes = bytes);
      await _uploadProfilePhoto(picked);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal mengambil foto. Coba lagi.')),
      );
    }
  }

  void _logout() async {
    await _authService.clearSession();
    if (!mounted) return;
    Navigator.pushReplacementNamed(context, '/login');
  }

  void _showPhotoSourceSheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Ubah Foto Profil',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 12),
                ListTile(
                  leading: const Icon(Icons.photo_library_rounded),
                  title: const Text('Pilih dari Galeri'),
                  onTap: () {
                    Navigator.pop(context);
                    _pickProfilePhoto(ImageSource.gallery);
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.photo_camera_rounded),
                  title: const Text('Ambil dari Kamera'),
                  onTap: () {
                    Navigator.pop(context);
                    _pickProfilePhoto(ImageSource.camera);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showFilterSheet() {
    List<String> selectedBrands = ['Astana'];
    List<String> selectedSizes = ['Kecil'];
    double selectedPrice = 80;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            Widget buildChipGroup({
              required String title,
              required List<String> items,
              required List<String> selected,
            }) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      TextButton(
                        onPressed: () {},
                        child: const Text('See All', style: TextStyle(color: Colors.redAccent)),
                      ),
                    ],
                  ),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: items.map((item) {
                      final isSelected = selected.contains(item);
                      return InkWell(
                        onTap: () {
                          setModalState(() {
                            selected
                              ..clear()
                              ..add(item);
                          });
                        },
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                          decoration: BoxDecoration(
                            color: isSelected ? const Color(0xFFF9A825) : const Color(0xFFF2F2F2),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: isSelected ? Colors.transparent : Colors.black26),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (isSelected) ...[
                                const Icon(Icons.check, size: 14, color: Colors.black),
                                const SizedBox(width: 6),
                              ],
                              Text(
                                item,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                  color: isSelected ? Colors.white : Colors.black87,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 14),
                ],
              );
            }

            return Container(
              padding: EdgeInsets.fromLTRB(16, 16, 16, MediaQuery.of(context).padding.bottom + 10),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Filters', style: TextStyle(fontSize: 34, fontWeight: FontWeight.w800)),
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(Icons.close, size: 28),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    buildChipGroup(title: 'Brands', items: _brands, selected: selectedBrands),
                    buildChipGroup(title: 'Size', items: _sizes, selected: selectedSizes),
                    const Text('Price:', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                    SliderTheme(
                      data: SliderTheme.of(context).copyWith(
                        thumbColor: Colors.red,
                        activeTrackColor: Colors.red,
                        inactiveTrackColor: Colors.red.withValues(alpha:0.2),
                      ),
                      child: Slider(
                        value: selectedPrice,
                        min: 0,
                        max: 100,
                        onChanged: (value) => setModalState(() => selectedPrice = value),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () {
                              setModalState(() {
                                selectedBrands = ['Astana'];
                                selectedSizes = ['Kecil'];
                                selectedPrice = 80;
                              });
                            },
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size.fromHeight(52),
                              shape: const StadiumBorder(),
                              side: const BorderSide(color: Colors.black12),
                            ),
                            child: const Text('Reset', style: TextStyle(color: Colors.black87, fontSize: 18)),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () {
                              Navigator.pop(context);
                              ScaffoldMessenger.of(this.context).showSnackBar(
                                const SnackBar(content: Text('Filter diterapkan')),
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              minimumSize: const Size.fromHeight(52),
                              shape: const StadiumBorder(),
                              backgroundColor: const Color(0xFFF9A825),
                              foregroundColor: Colors.black,
                            ),
                            child: const Text('Apply', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: const Color(0xFFFFF6EC),
      drawer: _buildSideMenuDrawer(),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFFFFF8EF),
              Color(0xFFFFEED4),
              Color(0xFFFFF6EA),
            ],
            stops: [0.0, 0.4, 1.0],
          ),
        ),
        child: SafeArea(child: _buildCurrentTabBody()),
      ),
      bottomNavigationBar: BottomNavSection(
        currentIndex: _selectedNavIndex,
        onTap: (index) => setState(() => _selectedNavIndex = index),
      ),
    );
  }

  Widget _buildCurrentTabBody() {
    switch (_selectedNavIndex) {
      case 0:
        return _buildHomeTab();
      case 1:
        return _buildExploreTab();
      case 2:
        return _buildRoleTabTwo();
      case 3:
        return _buildRoleTabThree();
      case 4:
        return _buildProfileTab();
      default:
        return _buildHomeTab();
    }
  }

  Widget _buildHomeTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildTopHeader(),
          const SizedBox(height: 12),
          _buildSearchBar(),
          const SizedBox(height: 12),
          _buildHeroBanner(),
          const SizedBox(height: 14),
          const Text(
            'Kategori Properti',
            style: TextStyle(fontSize: 26, fontWeight: FontWeight.w700, color: Color(0xFF3A2B1F)),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 116,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _categories.length,
              separatorBuilder: (_, __) => const SizedBox(width: 10),
              itemBuilder: (context, index) {
                final item = _categories[index];
                return _CategoryItem(
                  icon: item.icon,
                  label: item.label,
                  subtitle: item.subtitle,
                  accent: item.accent,
                  selected: _activeCategoryIndex == index,
                  onTap: () {
                    setState(() => _activeCategoryIndex = index);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Kategori ${item.label} dipilih'),
                        duration: const Duration(milliseconds: 700),
                      ),
                    );
                  },
                );
              },
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'Properti Unggulan',
            style: TextStyle(fontSize: 26, fontWeight: FontWeight.w700, color: Color(0xFF3A2B1F)),
          ),
          const SizedBox(height: 10),
          if (_isLoadingProperties)
            const SizedBox(
              height: 220,
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_propertyErrorMessage != null)
            _PropertyStateCard(
              message: _propertyErrorMessage!,
              buttonLabel: 'Coba Lagi',
              onPressed: _loadProperties,
            )
          else if (_featuredProperties.isEmpty)
            _PropertyStateCard(
              message: 'Belum ada properti unggulan dari backend.',
              buttonLabel: 'Muat Ulang',
              onPressed: _loadProperties,
            )
          else ...[
            SizedBox(
              height: 220,
              child: PageView.builder(
                controller: _promoController,
                itemCount: _featuredProperties.length,
                onPageChanged: (index) => setState(() => _activePromoIndex = index),
                itemBuilder: (context, index) {
                  final promo = _featuredProperties[index];
                  return _PromoCard(
                    property: promo,
                    priceLabel: _propertyService.formatPrice(promo.price),
                    onTap: () => _openPropertyDetail(promo),
                  );
                },
              ),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(_featuredProperties.length, (index) {
                final selected = _activePromoIndex == index;
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  width: selected ? 22 : 8,
                  height: 8,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    color: selected ? const Color(0xFFB6651E) : const Color(0xFFD9C3A8),
                  ),
                );
              }),
            ),
          ],
          const SizedBox(height: 14),
          const Text(
            'Cabang Kantor',
            style: TextStyle(fontSize: 26, fontWeight: FontWeight.w700, color: Color(0xFF3A2B1F)),
          ),
          const SizedBox(height: 8),
          const Text(
            'Pilih kantor terdekat untuk lihat alamat lengkap dan buka di maps.',
            style: TextStyle(fontSize: 13.5, color: Color(0xFF6D5540)),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 186,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _branches.length,
              separatorBuilder: (_, __) => const SizedBox(width: 10),
              itemBuilder: (context, index) {
                final branch = _branches[index];
                return _OfficeBranchCard(
                  branch: branch,
                  onOpenMap: () => _openBranchMap(branch),
                );
              },
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'Rekomendasi Cepat',
            style: TextStyle(fontSize: 26, fontWeight: FontWeight.w700, color: Color(0xFF3A2B1F)),
          ),
          const SizedBox(height: 10),
          if (_isLoadingProperties)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 18),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_propertyErrorMessage != null)
            _PropertyStateCard(
              message: _propertyErrorMessage!,
              buttonLabel: 'Coba Lagi',
              onPressed: _loadProperties,
            )
          else if (_selectedCategoryProperties.isEmpty)
            _PropertyStateCard(
              message: 'Belum ada properti dari backend untuk kategori ini.',
              buttonLabel: 'Muat Ulang',
              onPressed: _loadProperties,
            )
          else
            _PropertyGrid(
              properties: _selectedCategoryProperties,
              propertyService: _propertyService,
              onTap: _openPropertyDetail,
            ),
        ],
      ),
    );
  }

  Widget _buildRoleTabTwo() {
    if (_isAdmin) {
      return _SimpleTabView(
        title: 'Data Tersimpan',
        subtitle: 'Akses data properti, pengguna, dan transaksi yang sudah tersimpan.',
        icon: Icons.bookmark_rounded,
        buttonLabel: 'Buka Data',
        onPressed: () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Pusat data tersimpan akan dibuat berikutnya.')),
          );
        },
      );
    }

    if (_isMarketing) {
      return _SimpleTabView(
        title: 'Lead Tersimpan',
        subtitle: 'Lihat daftar calon pembeli dan pemesanan yang sedang Anda tangani.',
        icon: Icons.bookmark_rounded,
        buttonLabel: 'Buka Lead',
        onPressed: () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Daftar lead tersimpan akan dibuat berikutnya.')),
          );
        },
      );
    }

    return _SimpleTabView(
      title: 'Properti Tersimpan',
      subtitle: 'Simpan listing favorit Anda untuk dilihat lagi kapan saja.',
      icon: Icons.bookmark_rounded,
      buttonLabel: 'Lihat Simpanan',
      onPressed: () {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Belum ada properti tersimpan.')),
        );
      },
    );
  }

  Widget _buildRoleTabThree() {
    if (_isAdmin) {
      return _SimpleTabView(
        title: 'Laporan Global',
        subtitle: 'Buat laporan penjualan, pemesanan, ketersediaan, serta invoice.',
        icon: Icons.analytics_rounded,
        buttonLabel: 'Buat Laporan',
        onPressed: () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Generator laporan akan dibuat berikutnya.')),
          );
        },
      );
    }

    if (_isMarketing) {
      return _SimpleTabView(
        title: 'Konfirmasi Survei',
        subtitle: 'Setujui jadwal survei dan tindak lanjut konsultasi pelanggan.',
        icon: Icons.event_available_rounded,
        buttonLabel: 'Atur Jadwal',
        onPressed: () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Modul jadwal survei akan dibuat berikutnya.')),
          );
        },
      );
    }

    return _SimpleTabView(
      title: 'Konsultasi',
      subtitle: 'Hubungi tim kami untuk bantuan pembelian atau penjualan.',
      icon: Icons.chat_bubble_rounded,
      buttonLabel: 'Mulai Konsultasi',
      onPressed: () {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Tim konsultasi akan segera menghubungi Anda.')),
        );
      },
    );
  }

  Widget _buildTopHeader() {
    return Row(
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: const Color(0xFF8B4F1F),
            borderRadius: BorderRadius.circular(10),
            boxShadow: const [
              BoxShadow(
                color: Color(0x338B4F1F),
                blurRadius: 8,
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: IconButton(
            onPressed: _openSideMenu,
            icon: const Icon(Icons.menu_rounded, size: 20, color: Colors.white),
            padding: EdgeInsets.zero,
            splashRadius: 20,
          ),
        ),
        const SizedBox(width: 8),
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: const Color(0xFFD8B88A)),
          ),
          child: ClipOval(
            child: Image.asset(
              'assets/images/logo.jpg',
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => const Icon(Icons.home_work_rounded),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'PT ASTANA KARYA BANDAWASA',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF3A2B1F),
                ),
              ),
              const SizedBox(height: 2),
              Row(
                children: [
                  const Icon(Icons.place_rounded, size: 14, color: Color(0xFF6D5540)),
                  const SizedBox(width: 4),
                  Expanded(
                    child: MouseRegion(
                      cursor: _locationCursor,
                      child: GestureDetector(
                        onTap: _handleLocationTap,
                        child: Text(
                          _locationHintText,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            color: _locationHintColor,
                            fontWeight: _locationHintWeight,
                            decoration: _locationHintDecoration,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        IconButton(
          onPressed: () => _goToRoute('/notifications'),
          icon: const Icon(Icons.notifications_none_outlined, color: Color(0xFF3A2B1F)),
        ),
      ],
    );
  }

  Widget _buildSideMenuDrawer() {
    return Drawer(
      width: 252,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topRight: Radius.circular(24),
          bottomRight: Radius.circular(24),
        ),
      ),
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFA5622A),
              Color(0xFF8F4E1E),
              Color(0xFF6F3913),
            ],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 18, 16, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Menu',
                  style: TextStyle(
                    color: Color(0xFFFFEEDB),
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 16),
                _MenuDrawerItem(
                  icon: Icons.home_rounded,
                  label: 'Beranda',
                  active: _selectedNavIndex == 0,
                  onTap: () => _handleDrawerTap('beranda'),
                ),
                _MenuDrawerItem(
                  icon: Icons.local_offer_rounded,
                  label: 'Promo Properti Saat Ini',
                  onTap: () => _handleDrawerTap('promo'),
                ),
                _MenuDrawerItem(
                  icon: Icons.place_rounded,
                  label: 'Lokasi',
                  active: _selectedNavIndex == 1,
                  onTap: () => _handleDrawerTap('lokasi'),
                ),
                _MenuDrawerItem(
                  icon: Icons.bookmark_rounded,
                  label: 'Simpan',
                  active: _selectedNavIndex == 2,
                  onTap: () => _handleDrawerTap('simpan'),
                ),
                _MenuDrawerItem(
                  icon: Icons.notifications_rounded,
                  label: 'Notifikasi',
                  onTap: () => _handleDrawerTap('notification'),
                ),
                _MenuDrawerItem(
                  icon: Icons.forum_rounded,
                  label: 'Konsultasi',
                  active: _selectedNavIndex == 3,
                  onTap: () => _handleDrawerTap('konsultasi'),
                ),
                _MenuDrawerItem(
                  icon: Icons.person_rounded,
                  label: 'Profile',
                  active: _selectedNavIndex == 4,
                  onTap: () => _handleDrawerTap('profile'),
                ),
                const SizedBox(height: 10),
                Container(
                  height: 1,
                  color: Colors.white.withValues(alpha:0.22),
                ),
                const SizedBox(height: 10),
                _MenuDrawerItem(
                  icon: Icons.settings_rounded,
                  label: 'Pengaturan',
                  onTap: () => _handleDrawerTap('pengaturan'),
                ),
                _MenuDrawerItem(
                  icon: Icons.help_rounded,
                  label: 'Help',
                  onTap: () => _handleDrawerTap('help'),
                ),
                const Spacer(),
                _MenuDrawerItem(
                  icon: Icons.logout_rounded,
                  label: 'Logout',
                  onTap: () => _handleDrawerTap('logout'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF3DE),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFD8B88A)),
      ),
      child: Row(
        children: [
          const Icon(Icons.search, color: Color(0xFF6D5540)),
          const SizedBox(width: 8),
          const Expanded(
            child: Text(
              'Cari properti, lokasi, atau harga',
              style: TextStyle(fontSize: 14.5, color: Color(0xFF6D5540)),
            ),
          ),
          InkWell(
            onTap: _showFilterSheet,
            borderRadius: BorderRadius.circular(20),
            child: const Padding(
              padding: EdgeInsets.all(4),
              child: Icon(Icons.tune_rounded, size: 20, color: Color(0xFF6D5540)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeroBanner() {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.95, end: 1),
      duration: const Duration(milliseconds: 700),
      curve: Curves.easeOutBack,
      builder: (context, value, child) {
        return Transform.scale(scale: value, child: child);
      },
      child: Container(
        height: 198,
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          color: const Color(0xFF8D4E18),
          image: const DecorationImage(
            image: AssetImage('assets/images/home.jpg'),
            fit: BoxFit.contain,
            alignment: Alignment.centerRight,
          ),
          boxShadow: const [
            BoxShadow(color: Color(0x33000000), blurRadius: 16, offset: Offset(0, 8)),
          ],
        ),
        child: Stack(
          children: [
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xBE6D350E),
                    Color(0x9EC66B1B),
                    Color(0xA3D78829),
                  ],
                ),
              ),
            ),
            Positioned(
              right: -24,
              top: -18,
              child: Container(
                width: 130,
                height: 130,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha:0.16),
                  shape: BoxShape.circle,
                ),
              ),
            ),
            Positioned(
              left: -26,
              bottom: -45,
              child: Container(
                width: 180,
                height: 180,
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha:0.08),
                  shape: BoxShape.circle,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Halo, $_userName',
                    style: const TextStyle(
                      fontSize: 27,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Waktu yang tepat untuk cari properti impian.\nPantau promo terbaru dan cabang terdekat.',
                    style: TextStyle(
                      fontSize: 13.5,
                      height: 1.35,
                      color: Color(0xFFFFF4E4),
                    ),
                  ),
                  const Spacer(),
                  Row(
                    children: [
                      ElevatedButton.icon(
                        onPressed: () => _goToRoute('/promo-properti'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: const Color(0xFF8D4E18),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                        ),
                        icon: const Icon(Icons.local_offer_rounded, size: 18),
                        label: const Text('Promo Properti Saat Ini'),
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

  Widget _buildProfileTab() {
    final session = _authService.getSession();
    final email = (session?['email'] ?? '-').toString();

    final roleSections = _buildRoleProfileSections();

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              image: const DecorationImage(
                image: AssetImage('assets/images/2.jpg'),
                fit: BoxFit.cover,
              ),
              boxShadow: const [
                BoxShadow(color: Color(0x26000000), blurRadius: 12, offset: Offset(0, 5)),
              ],
            ),
            child: Container(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0x7F000000), Color(0xD13E230F)],
                ),
              ),
              child: Row(
                children: [
                  Stack(
                    children: [
                      Container(
                        width: 82,
                        height: 82,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2.6),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x40000000),
                              blurRadius: 8,
                              offset: Offset(0, 3),
                            ),
                          ],
                        ),
                        child: ClipOval(
                          child: _buildProfileAvatar(),
                        ),
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: InkWell(
                          onTap: _canChangeProfilePhoto ? _showPhotoSourceSheet : null,
                          borderRadius: BorderRadius.circular(14),
                          child: Container(
                            width: 28,
                            height: 28,
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFE2B7),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: Colors.white, width: 1.8),
                            ),
                            child: const Icon(Icons.edit_rounded, size: 16, color: Color(0xFF70411A)),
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
                        Text(
                          _userName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 23,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          email,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 13.4, color: Color(0xFFEFE3D8)),
                        ),
                        const SizedBox(height: 5),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha:0.22),
                            borderRadius: BorderRadius.circular(30),
                            border: Border.all(color: Colors.white.withValues(alpha:0.34)),
                          ),
                          child: Text(
                            UserRoles.label(_userRole),
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          ...roleSections.map(
            (section) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _ProfileMenuCard(
                title: section.title,
                icon: section.icon,
                items: section.items,
              ),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton.icon(
              onPressed: _logout,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF8C4E1F),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              icon: const Icon(Icons.logout_rounded),
              label: const Text(
                'Logout',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<_ProfileSectionData> _buildRoleProfileSections() {
    if (_isAdmin) {
      return const [
        _ProfileSectionData(
          title: 'Administrasi Sistem',
          icon: Icons.admin_panel_settings_rounded,
          items: [
            _ProfileMenuItem(label: 'Kelola Data Properti', icon: Icons.apartment_rounded),
            _ProfileMenuItem(label: 'Kelola Data Calon Pembeli', icon: Icons.person_add_alt_rounded),
            _ProfileMenuItem(label: 'Kelola Data Staf Pemasaran', icon: Icons.group_add_rounded),
          ],
        ),
        _ProfileSectionData(
          title: 'Operasional Global',
          icon: Icons.analytics_rounded,
          items: [
            _ProfileMenuItem(label: 'Laporan Penjualan Properti', icon: Icons.bar_chart_rounded),
            _ProfileMenuItem(label: 'Laporan Pemesanan', icon: Icons.assignment_rounded),
            _ProfileMenuItem(label: 'Laporan Ketersediaan Properti', icon: Icons.domain_rounded),
            _ProfileMenuItem(label: 'Cetak Invoice / Data Transaksi', icon: Icons.receipt_long_rounded),
          ],
        ),
      ];
    }

    if (_isMarketing) {
      return const [
        _ProfileSectionData(
          title: 'Manajemen Pemasaran',
          icon: Icons.campaign_rounded,
          items: [
            _ProfileMenuItem(label: 'Data Pemesanan Saya', icon: Icons.bookmark_rounded),
            _ProfileMenuItem(label: 'Permintaan Konsultasi', icon: Icons.forum_rounded),
            _ProfileMenuItem(label: 'Permintaan Jadwal Survei', icon: Icons.event_available_rounded),
          ],
        ),
        _ProfileSectionData(
          title: 'Verifikasi & Konfirmasi',
          icon: Icons.fact_check_rounded,
          items: [
            _ProfileMenuItem(label: 'Verifikasi Bukti Transaksi', icon: Icons.verified_user_rounded),
            _ProfileMenuItem(label: 'Konfirmasi Ketersediaan Properti', icon: Icons.home_work_rounded),
            _ProfileMenuItem(label: 'Rekap Data Transaksi Saya', icon: Icons.summarize_rounded),
          ],
        ),
      ];
    }

    return const [
      _ProfileSectionData(
        title: 'Akun & Data Diri',
        icon: Icons.person_rounded,
        items: [
          _ProfileMenuItem(label: 'Data Administrasi Diri', icon: Icons.badge_rounded),
          _ProfileMenuItem(label: 'Alamat & Kontak', icon: Icons.place_rounded),
          _ProfileMenuItem(label: 'Preferensi Properti (Rumah/Kos/Villa)', icon: Icons.house_rounded),
        ],
      ),
      _ProfileSectionData(
        title: 'Aktivitas Pembelian',
        icon: Icons.shopping_bag_rounded,
        items: [
          _ProfileMenuItem(label: 'Jadwal Survei Disetujui', icon: Icons.event_note_rounded),
          _ProfileMenuItem(label: 'Status Pemesanan & Konfirmasi', icon: Icons.assignment_turned_in_rounded),
          _ProfileMenuItem(label: 'Upload Bukti Transaksi Uang Muka', icon: Icons.upload_file_rounded),
        ],
      ),
    ];
  }

  Widget _buildExploreTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF0DA),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFFD8B88A)),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Jelajah Cabang Perusahaan',
                  style: TextStyle(fontSize: 23, fontWeight: FontWeight.w800, color: Color(0xFF3A2B1F)),
                ),
                SizedBox(height: 6),
                Text(
                  'Scroll atas-bawah untuk daftar cabang.\nSetiap cabang punya tombol arah ke maps.',
                  style: TextStyle(fontSize: 13, color: Color(0xFF6D5540), height: 1.35),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _branches.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final branch = _branches[index];
              return _OfficeBranchCard(
                branch: branch,
                onOpenMap: () => _openBranchMap(branch),
                expanded: true,
              );
            },
          ),
        ],
      ),
    );
  }
}

class _SimpleTabView extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final String buttonLabel;
  final VoidCallback? onPressed;

  const _SimpleTabView({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.buttonLabel,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: Colors.black12),
            boxShadow: const [
              BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, 4)),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 56, color: Colors.black87),
              const SizedBox(height: 14),
              Text(title, style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w800)),
              const SizedBox(height: 10),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16, color: Colors.black54, height: 1.35),
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: onPressed ?? () {},
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFDD096),
                    foregroundColor: Colors.black,
                    shape: const StadiumBorder(),
                  ),
                  child: Text(buttonLabel, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfileSectionData {
  final String title;
  final IconData icon;
  final List<_ProfileMenuItem> items;

  const _ProfileSectionData({
    required this.title,
    required this.icon,
    required this.items,
  });
}

class _ProfileMenuItem {
  final String label;
  final IconData icon;

  const _ProfileMenuItem({required this.label, required this.icon});
}

class _ProfileMenuCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<_ProfileMenuItem> items;

  const _ProfileMenuCard({
    required this.title,
    required this.icon,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE7CCAE)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFE9C9),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Icon(icon, size: 18, color: const Color(0xFF8E4E16)),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF3A2B1F),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ...items.asMap().entries.map(
            (entry) {
              final index = entry.key;
              final item = entry.value;
              return Column(
                children: [
                  ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 2),
                    minLeadingWidth: 24,
                    leading: Icon(item.icon, size: 18, color: const Color(0xFF8A5525)),
                    title: Text(
                      item.label,
                      style: const TextStyle(
                        fontSize: 13.8,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF574332),
                      ),
                    ),
                    trailing: const Icon(Icons.chevron_right_rounded, color: Color(0xFFB88D65)),
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('${item.label} akan dibuat bertahap.')),
                      );
                    },
                  ),
                  if (index != items.length - 1)
                    const Divider(height: 1, color: Color(0xFFF0E1CF)),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _CategoryItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String subtitle;
  final Color accent;
  final bool selected;
  final VoidCallback onTap;

  const _CategoryItem({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.accent,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        width: 170,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: selected ? accent : const Color(0xFFFFF0D8),
          border: Border.all(
            color: selected ? Colors.transparent : const Color(0xFFD8B88A),
            width: 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: selected ? accent.withValues(alpha:0.35) : const Color(0x1A000000),
              blurRadius: selected ? 14 : 8,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Row(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: selected ? Colors.white.withValues(alpha:0.22) : Colors.white,
              ),
              child: Icon(
                icon,
                size: 24,
                color: selected ? Colors.white : const Color(0xFF6D5540),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: selected ? Colors.white : const Color(0xFF3A2B1F),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11.8,
                      color: selected ? const Color(0xFFFEE7C7) : const Color(0xFF81624A),
                      fontWeight: FontWeight.w600,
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
}

class _CategoryData {
  final IconData icon;
  final String label;
  final String subtitle;
  final Color accent;

  const _CategoryData({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.accent,
  });
}

class _OfficeBranchCard extends StatelessWidget {
  final _OfficeBranch branch;
  final VoidCallback onOpenMap;
  final bool expanded;

  const _OfficeBranchCard({
    required this.branch,
    required this.onOpenMap,
    this.expanded = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: expanded ? double.infinity : 250,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE8CFB0)),
        boxShadow: const [
          BoxShadow(color: Color(0x18000000), blurRadius: 10, offset: Offset(0, 5)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFE8C9),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.apartment_rounded, color: Color(0xFF8C4D14)),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  branch.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Color(0xFF3A2B1F)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.place_rounded, size: 16, color: Color(0xFF8C4D14)),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  branch.address,
                  style: const TextStyle(fontSize: 12.8, color: Color(0xFF6D5540), height: 1.3),
                ),
              ),
            ],
          ),
          const SizedBox(height: 7),
          Row(
            children: [
              const Icon(Icons.phone_rounded, size: 16, color: Color(0xFF8C4D14)),
              const SizedBox(width: 6),
              Text(
                branch.phone,
                style: const TextStyle(fontSize: 12.8, color: Color(0xFF6D5540), fontWeight: FontWeight.w600),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: onOpenMap,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFF2A642),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 10),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              icon: const Icon(Icons.map_rounded, size: 18),
              label: const Text('Buka di Maps', style: TextStyle(fontWeight: FontWeight.w700)),
            ),
          ),
        ],
      ),
    );
  }
}

class _PromoCard extends StatelessWidget {
  final PropertyModel property;
  final String priceLabel;
  final VoidCallback onTap;

  const _PromoCard({
    required this.property,
    required this.priceLabel,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            boxShadow: const [
              BoxShadow(color: Color(0x26000000), blurRadius: 12, offset: Offset(0, 6)),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.network(
                  property.thumbnailUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(color: const Color(0xFFF0DCC0)),
                ),
                Container(color: Colors.black.withValues(alpha: 0.28)),
                Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(
                        property.title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 19,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        property.promoBadge?.isNotEmpty == true
                            ? property.promoBadge!
                            : property.shortDescription,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: Color(0xFFF7E6CF), fontSize: 13),
                      ),
                      const SizedBox(height: 7),
                      Row(
                        children: [
                          const Icon(Icons.place_rounded, size: 14, color: Colors.white),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              property.location,
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                            ),
                          ),
                          Text(
                            priceLabel,
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800),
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
      ),
    );
  }
}

class _PropertyGrid extends StatelessWidget {
  final List<PropertyModel> properties;
  final PropertyService propertyService;
  final ValueChanged<PropertyModel> onTap;

  const _PropertyGrid({
    required this.properties,
    required this.propertyService,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      itemCount: properties.length,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: 0.82,
      ),
      itemBuilder: (context, index) {
        final property = properties[index];
        return InkWell(
          onTap: () => onTap(property),
          borderRadius: BorderRadius.circular(14),
          child: Container(
            decoration: BoxDecoration(
              color: const Color(0xFFFFF6E8),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFD8B88A)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(13)),
                    child: Image.network(
                      property.thumbnailUrl,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        color: const Color(0xFFFFE8C5),
                        child: const Center(
                          child: Icon(Icons.image_not_supported_rounded, color: Color(0xFF8E4E16)),
                        ),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(10, 10, 10, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        property.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Color(0xFF3A2B1F),
                          fontWeight: FontWeight.w800,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        property.location,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Color(0xFF6D5540),
                          fontWeight: FontWeight.w600,
                          fontSize: 12.5,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        propertyService.formatPrice(property.price),
                        style: const TextStyle(
                          color: Color(0xFF8E4E16),
                          fontWeight: FontWeight.w800,
                          fontSize: 13,
                        ),
                      ),
                    ],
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

class _PropertyStateCard extends StatelessWidget {
  final String message;
  final String buttonLabel;
  final VoidCallback onPressed;

  const _PropertyStateCard({
    required this.message,
    required this.buttonLabel,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE8CFB0)),
      ),
      child: Column(
        children: [
          const Icon(Icons.home_work_rounded, size: 40, color: Color(0xFF8E4E16)),
          const SizedBox(height: 10),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Color(0xFF574332),
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: onPressed,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1E2B5B),
              foregroundColor: Colors.white,
            ),
            child: Text(buttonLabel),
          ),
        ],
      ),
    );
  }
}

class _MenuDrawerItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _MenuDrawerItem({
    required this.icon,
    required this.label,
    required this.onTap,
    this.active = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: active ? const Color(0xFFFFF2E2) : Colors.transparent,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Row(
            children: [
              Icon(
                icon,
                size: 18,
                color: active ? const Color(0xFF8F4E1E) : const Color(0xFFFFE8CC),
              ),
              const SizedBox(width: 12),
              Text(
                label,
                style: TextStyle(
                  color: active ? const Color(0xFF8B4F1F) : const Color(0xFFFFE8CC),
                  fontSize: 14.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OfficeBranch {
  final String name;
  final String address;
  final String mapQuery;
  final String phone;

  const _OfficeBranch({
    required this.name,
    required this.address,
    required this.mapQuery,
    required this.phone,
  });
}

