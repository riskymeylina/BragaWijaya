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
import '../../services/liked_properties_store.dart';
import '../../services/property_service.dart';
import '../like/liked_properties_section.dart';
import '../../widgets/bottom_nav_section.dart';
import '../../widgets/home/home_cards.dart';
import '../../widgets/home/home_category_item.dart';
import '../../widgets/home/home_menu_widgets.dart';
import '../../widgets/home/home_models.dart';

class HomePage extends StatefulWidget {
  final int initialIndex;

  const HomePage({super.key, this.initialIndex = 0});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final AuthService _authService = AuthService();
  final PropertyService _propertyService = PropertyService();
  final LikedPropertiesStore _likedPropertiesStore =
      LikedPropertiesStore.instance;
  final ImagePicker _imagePicker = ImagePicker();
  final PageController _promoController = PageController(
    viewportFraction: 0.87,
  );
  final TextEditingController _homeSearchController = TextEditingController();
  final TextEditingController _exploreSearchController =
      TextEditingController();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  Timer? _promoTimer;
  bool _isPromoUserInteracting = false;

  late int _selectedNavIndex = widget.initialIndex;
  int _activePromoIndex = 0;
  int _activeCategoryIndex = 0;
  String _userName = 'Pengguna';
  String _userRole = UserRoles.pembeli;
  String _userLocation = 'Mendeteksi lokasi...';
  String? _profilePhotoPath;
  Uint8List? _profilePhotoBytes;
  bool _isUploadingProfilePhoto = false;
  bool _isSessionVerified = false;
  bool _isLoadingProperties = true;
  String? _propertyErrorMessage;
  List<PropertyModel> _featuredProperties = const [];
  List<PropertyModel> _properties = const [];
  List<String> _brands = const [];
  List<String> _sizes = const [];

  List<PropertyModel> get _quickRecommendationProperties =>
      _properties.take(4).toList();

  List<PropertyModel> get _selectedCategoryProperties {
    final selectedCategory = _categories[_activeCategoryIndex].label
        .toLowerCase();
    final filtered = _quickRecommendationProperties
        .where(
          (property) => property.category.toLowerCase() == selectedCategory,
        )
        .toList();
    return filtered.isNotEmpty ? filtered : _quickRecommendationProperties;
  }

  void _openPropertyDetail(PropertyModel property) {
    Navigator.pushNamed(context, '/property-detail', arguments: property.id);
  }

  Future<void> _loadProperties() async {
    _stopPromoAutoScroll();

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

    if (featuredResponse.statusCode < 200 ||
        featuredResponse.statusCode >= 300) {
      if (!mounted) return;
      setState(() {
        _propertyErrorMessage = _propertyService.parseMessage(
          featuredResponse.body,
        );
        _isLoadingProperties = false;
      });
      return;
    }

    if (listResponse.statusCode < 200 || listResponse.statusCode >= 300) {
      if (!mounted) return;
      setState(() {
        _propertyErrorMessage = _propertyService.parseMessage(
          listResponse.body,
        );
        _isLoadingProperties = false;
      });
      return;
    }

    final featuredProperties = _propertyService.parseProperties(
      featuredResponse.body,
    );
    final properties = _propertyService.parseProperties(listResponse.body);

    if (!mounted) return;
    setState(() {
      _featuredProperties = featuredProperties;
      _properties = properties;
      _activePromoIndex = 0;
      _isLoadingProperties = false;
    });
    _syncPromoAutoScroll();
  }

  Future<void> _loadPropertyFilters() async {
    final response = await _propertyService.getPropertyFilters();
    if (!mounted || response.statusCode < 200 || response.statusCode >= 300) {
      return;
    }

    final filters = _propertyService.parsePropertyFilters(response.body);
    setState(() {
      _brands = filters.brands;
      _sizes = filters.sizes;
    });
  }

  void _openPropertySearch({
    String? query,
    String? brand,
    String? size,
    int? minPrice,
    int? maxPrice,
    bool featuredOnly = false,
    String title = 'Cari Properti',
  }) {
    Navigator.pushNamed(
      context,
      '/property-search',
      arguments: {
        if (query != null && query.trim().isNotEmpty) 'query': query.trim(),
        if (brand != null && brand.trim().isNotEmpty) 'brand': brand.trim(),
        if (size != null && size.trim().isNotEmpty) 'size': size.trim(),
        if (minPrice != null) 'minPrice': minPrice,
        if (maxPrice != null) 'maxPrice': maxPrice,
        'featuredOnly': featuredOnly,
        'title': title,
      },
    );
  }

  bool get _shouldAutoScrollPromo =>
      mounted &&
      _selectedNavIndex == 0 &&
      !_isPromoUserInteracting &&
      _featuredProperties.length > 1;

  void _stopPromoAutoScroll() {
    _promoTimer?.cancel();
    _promoTimer = null;
  }

  void _syncPromoAutoScroll() {
    _stopPromoAutoScroll();
    if (!_shouldAutoScrollPromo) {
      return;
    }
    _startPromoAutoScroll();
  }

  void _setPromoUserInteracting(bool value) {
    if (_isPromoUserInteracting == value) {
      return;
    }
    _isPromoUserInteracting = value;
    _syncPromoAutoScroll();
  }

  void _handleBottomNavTap(int index) {
    if (!mounted) {
      return;
    }

    if (index == 3) {
      Navigator.pushNamed(context, '/consultation');
      return;
    }

    setState(() => _selectedNavIndex = index);
    _syncPromoAutoScroll();
  }

  void _handlePromoPageChanged(int index) {
    if (!mounted) {
      return;
    }
    final safeIndex = _featuredProperties.isEmpty
        ? 0
        : index % _featuredProperties.length;
    setState(() => _activePromoIndex = safeIndex);
  }

  bool _handlePromoScrollNotification(ScrollNotification notification) {
    if (notification is ScrollStartNotification &&
        notification.dragDetails != null) {
      _setPromoUserInteracting(true);
    } else if (notification is ScrollEndNotification) {
      _setPromoUserInteracting(false);
    }
    return false;
  }

  void _advancePromoPage() {
    if (!mounted ||
        !_promoController.hasClients ||
        _featuredProperties.length < 2) {
      return;
    }

    if (_activePromoIndex >= _featuredProperties.length) {
      _activePromoIndex = 0;
    }

    final next = (_activePromoIndex + 1) % _featuredProperties.length;
    _promoController.animateToPage(
      next,
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeOutCubic,
    );
  }

  void _startPromoAutoScroll() {
    _promoTimer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!_shouldAutoScrollPromo || !_promoController.hasClients) {
        return;
      }
      _advancePromoPage();
    });
  }

  static const List<HomeOfficeBranch> _branches = [
    HomeOfficeBranch(
      name: 'Kantor Pusat Bandung',
      address: 'Jl. Asia Afrika No. 120, Bandung',
      mapQuery: 'Jl. Asia Afrika No. 120 Bandung',
      phone: '(022) 423-1001',
    ),
    HomeOfficeBranch(
      name: 'Cabang Cimahi',
      address: 'Jl. Amir Machmud No. 302, Cimahi',
      mapQuery: 'Jl. Amir Machmud No. 302 Cimahi',
      phone: '(022) 665-7712',
    ),
    HomeOfficeBranch(
      name: 'Cabang Sumedang',
      address: 'Jl. Prabu Gajah Agung No. 15, Sumedang',
      mapQuery: 'Jl. Prabu Gajah Agung No. 15 Sumedang',
      phone: '(0261) 205-443',
    ),
    HomeOfficeBranch(
      name: 'Cabang Garut',
      address: 'Jl. Cimanuk No. 88, Garut',
      mapQuery: 'Jl. Cimanuk No. 88 Garut',
      phone: '(0262) 334-908',
    ),
  ];

  static const List<HomeCategoryData> _categories = [
    HomeCategoryData(
      icon: Icons.house_rounded,
      label: 'Rumah',
      subtitle: 'Hunian keluarga',
      accent: Color(0xFFCC7A2E),
    ),
    HomeCategoryData(
      icon: Icons.apartment_rounded,
      label: 'Kos',
      subtitle: 'Aset investasi',
      accent: Color(0xFFB56A23),
    ),
    HomeCategoryData(
      icon: Icons.storefront_rounded,
      label: 'Ruko',
      subtitle: 'Untuk usaha',
      accent: Color(0xFFA65A18),
    ),
    HomeCategoryData(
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
    _loadPropertyFilters();
  }

  @override
  void dispose() {
    _stopPromoAutoScroll();
    _homeSearchController.dispose();
    _exploreSearchController.dispose();
    _promoController.dispose();
    super.dispose();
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
        final city = (place.locality ?? place.subAdministrativeArea ?? '')
            .trim();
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
        headers: {'Accept': 'application/json'},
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
      final city =
          (normalizedAddress['city'] ??
                  normalizedAddress['town'] ??
                  normalizedAddress['municipality'] ??
                  normalizedAddress['county'] ??
                  normalizedAddress['state_district'] ??
                  '')
              .toString()
              .trim();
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
        const SnackBar(
          content: Text('Izinkan akses lokasi pada browser lalu coba lagi.'),
        ),
      );
    }
  }

  void _handleLocationTap() {
    if (_userLocation == 'Izin lokasi ditolak' ||
        _userLocation == 'Izin lokasi ditolak permanen') {
      _openBrowserLocationSettings();
      return;
    }

    _retryLoadLocation();
  }

  String get _locationHintText {
    if (_userLocation == 'Izin lokasi ditolak' ||
        _userLocation == 'Izin lokasi ditolak permanen') {
      return kIsWeb
          ? '$_userLocation • Tap untuk cek izin browser'
          : '$_userLocation • Tap untuk coba lagi';
    }

    return _userLocation;
  }

  Color get _locationHintColor {
    if (_userLocation == 'Izin lokasi ditolak' ||
        _userLocation == 'Izin lokasi ditolak permanen') {
      return const Color(0xFF9C3F1C);
    }

    return const Color(0xFF6D5540);
  }

  FontWeight get _locationHintWeight {
    if (_userLocation == 'Izin lokasi ditolak' ||
        _userLocation == 'Izin lokasi ditolak permanen') {
      return FontWeight.w700;
    }

    return FontWeight.w500;
  }

  TextDecoration get _locationHintDecoration {
    if (_userLocation == 'Izin lokasi ditolak' ||
        _userLocation == 'Izin lokasi ditolak permanen') {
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
      _isSessionVerified =
          (session['sessionState'] ?? '').toString() == SessionState.verified;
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
          SnackBar(
            content: Text(
              (body['message'] ?? 'Upload foto profil gagal').toString(),
            ),
          ),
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
        const SnackBar(
          content: Text('Gagal mengunggah foto profil. Coba lagi.'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isUploadingProfilePhoto = false);
      }
    }
  }

  Widget _buildProfileAvatar() {
    final profilePhotoUrl = _authService.resolveProfilePhotoUrl(
      _profilePhotoPath,
    );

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
          errorBuilder: (_, __, ___) =>
              const Icon(Icons.person_rounded, size: 42, color: Colors.white),
        ),
      );
    }

    return Image.asset(
      'assets/images/logo.jpg',
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) =>
          const Icon(Icons.person_rounded, size: 42, color: Colors.white),
    );
  }

  bool get _canChangeProfilePhoto =>
      !_isUploadingProfilePhoto && _isSessionVerified;

  bool get _isMarketing => _userRole == UserRoles.staf;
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
      case 'suka':
      case 'simpan':
        setState(() => _selectedNavIndex = 2);
        return;
      case 'konsultasi':
        _goToRoute('/consultation');
        return;
      case 'notification':
        _goToRoute('/notifications');
        return;
      case 'pengaturan':
        _goToRoute('/settings');
        return;
      case 'help':
        _goToRoute('/help');
        return;
      case 'logout':
        await _authService.clearSession();
        if (!mounted) return;
        Navigator.pushReplacementNamed(context, '/login');
        return;
    }
  }

  Future<void> _openBranchMap(HomeOfficeBranch branch) async {
    final encoded = Uri.encodeComponent(branch.mapQuery);
    final uri = Uri.parse(
      'https://www.google.com/maps/search/?api=1&query=$encoded',
    );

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
    String? selectedBrand;
    String? selectedSize;
    double selectedPrice = 100;
    final brands = _brands.isNotEmpty
        ? _brands
        : _properties
              .map((property) => property.category)
              .where((item) => item.isNotEmpty)
              .toSet()
              .toList();
    final sizes = _sizes.isNotEmpty
        ? _sizes
        : const ['Kecil', 'Sedang', 'Besar'];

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
              required String? selected,
              required ValueChanged<String?> onChanged,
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
                        onPressed: () => onChanged(null),
                        child: const Text(
                          'Semua',
                          style: TextStyle(color: Colors.redAccent),
                        ),
                      ),
                    ],
                  ),
                  if (items.isEmpty)
                    const Text(
                      'Belum ada opsi dari data properti.',
                      style: TextStyle(color: Color(0xFF8A7560)),
                    )
                  else
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: items.map((item) {
                        final isSelected = selected == item;
                        return InkWell(
                          onTap: () => onChanged(isSelected ? null : item),
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 9,
                            ),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? const Color(0xFFF9A825)
                                  : const Color(0xFFF2F2F2),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: isSelected
                                    ? Colors.transparent
                                    : Colors.black26,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (isSelected) ...[
                                  const Icon(
                                    Icons.check,
                                    size: 14,
                                    color: Colors.black,
                                  ),
                                  const SizedBox(width: 6),
                                ],
                                Text(
                                  item,
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                    color: isSelected
                                        ? Colors.white
                                        : Colors.black87,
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

            final maxPrice = selectedPrice >= 100
                ? null
                : (selectedPrice * 10000000).round();

            return Container(
              padding: EdgeInsets.fromLTRB(
                16,
                16,
                16,
                MediaQuery.of(context).padding.bottom + 10,
              ),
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
                        const Text(
                          'Filters',
                          style: TextStyle(
                            fontSize: 34,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(Icons.close, size: 28),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    buildChipGroup(
                      title: 'Brands',
                      items: brands,
                      selected: selectedBrand,
                      onChanged: (value) =>
                          setModalState(() => selectedBrand = value),
                    ),
                    buildChipGroup(
                      title: 'Size',
                      items: sizes,
                      selected: selectedSize,
                      onChanged: (value) =>
                          setModalState(() => selectedSize = value),
                    ),
                    Text(
                      maxPrice == null
                          ? 'Price: Semua harga'
                          : 'Price: maks ${_propertyService.formatPrice(maxPrice)}',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SliderTheme(
                      data: SliderTheme.of(context).copyWith(
                        thumbColor: Colors.red,
                        activeTrackColor: Colors.red,
                        inactiveTrackColor: Colors.red.withValues(alpha: 0.2),
                      ),
                      child: Slider(
                        value: selectedPrice,
                        min: 10,
                        max: 100,
                        divisions: 9,
                        onChanged: (value) =>
                            setModalState(() => selectedPrice = value),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () {
                              setModalState(() {
                                selectedBrand = null;
                                selectedSize = null;
                                selectedPrice = 100;
                              });
                            },
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size.fromHeight(52),
                              shape: const StadiumBorder(),
                              side: const BorderSide(color: Colors.black12),
                            ),
                            child: const Text(
                              'Reset',
                              style: TextStyle(
                                color: Colors.black87,
                                fontSize: 18,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () {
                              Navigator.pop(context);
                              _openPropertySearch(
                                query: _homeSearchController.text,
                                brand: selectedBrand,
                                size: selectedSize,
                                maxPrice: maxPrice,
                                title: 'Hasil Filter',
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              minimumSize: const Size.fromHeight(52),
                              shape: const StadiumBorder(),
                              backgroundColor: const Color(0xFFF9A825),
                              foregroundColor: Colors.black,
                            ),
                            child: const Text(
                              'Apply',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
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
        color: Colors.transparent,
        child: SafeArea(
          child: Column(
            children: [
              if (!_isSessionVerified)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  color: const Color(0xFFFFE7C2),
                  child: const Text(
                    'Anda sedang memakai sesi cache. Sambungkan ke server untuk membuka fitur sensitif.',
                    style: TextStyle(
                      color: Color(0xFF7A4B16),
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              Expanded(child: _buildCurrentTabBody()),
            ],
          ),
        ),
      ),
      bottomNavigationBar: BottomNavSection(
        currentIndex: _selectedNavIndex,
        onTap: _handleBottomNavTap,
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
          const HomeSectionHeader(title: 'Kategori Properti'),
          const SizedBox(height: 10),
          SizedBox(
            height: 116,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _categories.length,
              separatorBuilder: (_, __) => const SizedBox(width: 10),
              itemBuilder: (context, index) {
                final item = _categories[index];
                return HomeCategoryItem(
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
          const HomeSectionHeader(title: 'Properti Unggulan'),
          const SizedBox(height: 10),
          if (_isLoadingProperties)
            const SizedBox(
              height: 220,
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_propertyErrorMessage != null)
            HomePropertyStateCard(
              message: _propertyErrorMessage!,
              buttonLabel: 'Coba Lagi',
              onPressed: _loadProperties,
            )
          else if (_featuredProperties.isEmpty)
            HomePropertyStateCard(
              message: 'Belum ada properti unggulan dari backend.',
              buttonLabel: 'Muat Ulang',
              onPressed: _loadProperties,
            )
          else ...[
            SizedBox(
              height: 220,
              child: NotificationListener<ScrollNotification>(
                onNotification: _handlePromoScrollNotification,
                child: PageView.builder(
                  controller: _promoController,
                  itemCount: _featuredProperties.length,
                  onPageChanged: _handlePromoPageChanged,
                  itemBuilder: (context, index) {
                    final promo = _featuredProperties[index];
                    return HomePromoCard(
                      property: promo,
                      priceLabel: _propertyService.formatPrice(promo.price),
                      onTap: () => _openPropertyDetail(promo),
                    );
                  },
                ),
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
                    color: selected
                        ? const Color(0xFFB6651E)
                        : const Color(0xFFD9C3A8),
                  ),
                );
              }),
            ),
          ],
          const SizedBox(height: 14),
          const HomeSectionHeader(
            title: 'Cabang Kantor',
            subtitle:
                'Pilih kantor terdekat untuk lihat alamat lengkap dan buka di maps.',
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
                return HomeOfficeBranchCard(
                  branch: branch,
                  onOpenMap: () => _openBranchMap(branch),
                );
              },
            ),
          ),
          const SizedBox(height: 14),
          const HomeSectionHeader(title: 'Rekomendasi Cepat'),
          const SizedBox(height: 10),
          if (_isLoadingProperties)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 18),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_propertyErrorMessage != null)
            HomePropertyStateCard(
              message: _propertyErrorMessage!,
              buttonLabel: 'Coba Lagi',
              onPressed: _loadProperties,
            )
          else if (_selectedCategoryProperties.isEmpty)
            HomePropertyStateCard(
              message: 'Belum ada properti dari backend untuk kategori ini.',
              buttonLabel: 'Muat Ulang',
              onPressed: _loadProperties,
            )
          else
            HomePropertyGrid(
              properties: _selectedCategoryProperties,
              propertyService: _propertyService,
              onTap: _openPropertyDetail,
            ),
        ],
      ),
    );
  }

  Widget _buildRoleTabTwo() {
    return LikedPropertiesSection(
      propertyService: _propertyService,
      onOpenPropertyDetail: _openPropertyDetail,
    );
  }

  Widget _buildRoleTabThree() {
    if (_isAdmin) {
      return HomeSimpleTabView(
        title: 'Laporan Global',
        subtitle:
            'Buat laporan penjualan, pemesanan, ketersediaan, serta invoice.',
        icon: Icons.analytics_rounded,
        buttonLabel: 'Buat Laporan',
        onPressed: () {
          Navigator.pushNamed(context, '/admin/reports/global');
        },
      );
    }

    if (_isMarketing) {
      return HomeSimpleTabView(
        title: 'Konfirmasi Survei',
        subtitle:
            'Setujui jadwal survei dan tindak lanjut konsultasi pelanggan.',
        icon: Icons.event_available_rounded,
        buttonLabel: 'Atur Jadwal',
        onPressed: () {
          Navigator.pushNamed(context, '/marketing-survey-requests');
        },
      );
    }

    return const SizedBox.shrink();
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
                  const Icon(
                    Icons.place_rounded,
                    size: 14,
                    color: Color(0xFF6D5540),
                  ),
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
          icon: const Icon(
            Icons.notifications_none_outlined,
            color: Color(0xFF3A2B1F),
          ),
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
            colors: [Color(0xFFA5622A), Color(0xFF8F4E1E), Color(0xFF6F3913)],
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
                HomeMenuDrawerItem(
                  icon: Icons.home_rounded,
                  label: 'Beranda',
                  active: _selectedNavIndex == 0,
                  onTap: () => _handleDrawerTap('beranda'),
                ),
                HomeMenuDrawerItem(
                  icon: Icons.local_offer_rounded,
                  label: 'Promo Properti Saat Ini',
                  onTap: () => _handleDrawerTap('promo'),
                ),
                HomeMenuDrawerItem(
                  icon: Icons.place_rounded,
                  label: 'Lokasi',
                  active: _selectedNavIndex == 1,
                  onTap: () => _handleDrawerTap('lokasi'),
                ),
                HomeMenuDrawerItem(
                  icon: Icons.favorite_rounded,
                  label: 'Suka',
                  active: _selectedNavIndex == 2,
                  onTap: () => _handleDrawerTap('suka'),
                ),
                HomeMenuDrawerItem(
                  icon: Icons.notifications_rounded,
                  label: 'Notifikasi',
                  onTap: () => _handleDrawerTap('notification'),
                ),
                HomeMenuDrawerItem(
                  icon: Icons.forum_rounded,
                  label: 'Konsultasi',
                  active: _selectedNavIndex == 3,
                  onTap: () => _handleDrawerTap('konsultasi'),
                ),
                HomeMenuDrawerItem(
                  icon: Icons.person_rounded,
                  label: 'Profile',
                  active: _selectedNavIndex == 4,
                  onTap: () => _handleDrawerTap('profile'),
                ),
                const SizedBox(height: 10),
                Container(
                  height: 1,
                  color: Colors.white.withValues(alpha: 0.22),
                ),
                const SizedBox(height: 10),
                HomeMenuDrawerItem(
                  icon: Icons.settings_rounded,
                  label: 'Pengaturan',
                  onTap: () => _handleDrawerTap('pengaturan'),
                ),
                HomeMenuDrawerItem(
                  icon: Icons.help_rounded,
                  label: 'Help',
                  onTap: () => _handleDrawerTap('help'),
                ),
                const Spacer(),
                HomeMenuDrawerItem(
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
      padding: const EdgeInsets.only(left: 14, right: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF3DE),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFD8B88A)),
      ),
      child: Row(
        children: [
          const Icon(Icons.search, color: Color(0xFF6D5540)),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              controller: _homeSearchController,
              textInputAction: TextInputAction.search,
              onSubmitted: (value) =>
                  _openPropertySearch(query: value, title: 'Hasil Pencarian'),
              decoration: const InputDecoration(
                border: InputBorder.none,
                hintText: 'Cari properti, lokasi, atau harga',
                hintStyle: TextStyle(fontSize: 14.5, color: Color(0xFF6D5540)),
              ),
              style: const TextStyle(fontSize: 14.5, color: Color(0xFF2F2318)),
            ),
          ),
          IconButton(
            onPressed: () => _openPropertySearch(
              query: _homeSearchController.text,
              title: 'Hasil Pencarian',
            ),
            icon: const Icon(Icons.arrow_forward_rounded, size: 20),
            color: const Color(0xFF6D5540),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
          ),
          InkWell(
            onTap: _showFilterSheet,
            borderRadius: BorderRadius.circular(20),
            child: const Padding(
              padding: EdgeInsets.all(4),
              child: Icon(
                Icons.tune_rounded,
                size: 20,
                color: Color(0xFF6D5540),
              ),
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
            fit: BoxFit.cover,
            alignment: Alignment.center,
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x33000000),
              blurRadius: 16,
              offset: Offset(0, 8),
            ),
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
                  color: Colors.white.withValues(alpha: 0.16),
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
                  color: Colors.black.withValues(alpha: 0.08),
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
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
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
          HomeProfileHeaderCard(
            avatar: _buildProfileAvatar(),
            canEditPhoto: _canChangeProfilePhoto,
            onEditPhoto: _showPhotoSourceSheet,
            userName: _userName,
            email: email,
            roleLabel: UserRoles.label(_userRole),
          ),
          if (!_isSessionVerified) ...[
            const SizedBox(height: 12),
            const ListTile(
              tileColor: Color(0xFFFFF1D8),
              leading: Icon(Icons.cloud_off, color: Color(0xFF8F4E1E)),
              title: Text('Mode offline aktif'),
              subtitle: Text(
                'Ubah foto profil dan fitur sensitif lainnya akan tersedia kembali setelah sesi terverifikasi.',
              ),
            ),
          ],
          const SizedBox(height: 14),
          ...roleSections.map(
            (section) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: HomeProfileMenuCard(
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
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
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

  List<HomeProfileSectionData> _buildRoleProfileSections() {
    if (_isAdmin) {
      return const [
        HomeProfileSectionData(
          title: 'Administrasi Sistem',
          icon: Icons.admin_panel_settings_rounded,
          items: [
            HomeProfileMenuItem(
              label: 'Kelola Data Properti',
              icon: Icons.apartment_rounded,
              route: '/admin/properties',
            ),
            HomeProfileMenuItem(
              label: 'Kelola Data Calon Pembeli',
              icon: Icons.person_add_alt_rounded,
              route: '/admin/buyers',
            ),
            HomeProfileMenuItem(
              label: 'Kelola Data Staf Pemasaran',
              icon: Icons.group_add_rounded,
              route: '/admin/staff',
            ),
          ],
        ),
        HomeProfileSectionData(
          title: 'Operasional Global',
          icon: Icons.analytics_rounded,
          items: [
            HomeProfileMenuItem(
              label: 'Laporan Penjualan Properti',
              icon: Icons.bar_chart_rounded,
              route: '/admin/reports/sales',
            ),
            HomeProfileMenuItem(
              label: 'Laporan Pemesanan',
              icon: Icons.assignment_rounded,
              route: '/manage-purchases',
            ),
            HomeProfileMenuItem(
              label: 'Laporan Ketersediaan Properti',
              icon: Icons.domain_rounded,
              route: '/admin/reports/availability',
            ),
            HomeProfileMenuItem(
              label: 'Cetak Invoice / Data Transaksi',
              icon: Icons.receipt_long_rounded,
              route: '/admin/transactions',
            ),
          ],
        ),
      ];
    }

    if (_isMarketing) {
      return const [
        HomeProfileSectionData(
          title: 'Manajemen Pemasaran',
          icon: Icons.campaign_rounded,
          items: [
            HomeProfileMenuItem(
              label: 'Data Pemesanan Saya',
              icon: Icons.bookmark_rounded,
              route: '/marketing-orders',
            ),
            HomeProfileMenuItem(
              label: 'Permintaan Konsultasi',
              icon: Icons.forum_rounded,
              route: '/manage-consultations',
            ),
            HomeProfileMenuItem(
              label: 'Permintaan Jadwal Survei',
              icon: Icons.event_available_rounded,
              route: '/marketing-survey-requests',
            ),
          ],
        ),
        HomeProfileSectionData(
          title: 'Verifikasi & Konfirmasi',
          icon: Icons.fact_check_rounded,
          items: [
            HomeProfileMenuItem(
              label: 'Verifikasi Bukti Transaksi',
              icon: Icons.verified_user_rounded,
              route: '/manage-purchases',
            ),
            HomeProfileMenuItem(
              label: 'Konfirmasi Ketersediaan Properti',
              icon: Icons.home_work_rounded,
              route: '/marketing-property-availability',
            ),
            HomeProfileMenuItem(
              label: 'Rekap Data Transaksi Saya',
              icon: Icons.summarize_rounded,
              route: '/marketing-transaction-recap',
            ),
          ],
        ),
      ];
    }

    return const [
      HomeProfileSectionData(
        title: 'Akun & Data Diri',
        icon: Icons.person_rounded,
        items: [
          HomeProfileMenuItem(
            label: 'Data Administrasi Diri',
            icon: Icons.badge_rounded,
            route: '/buyer-administration',
          ),
          HomeProfileMenuItem(
            label: 'Alamat',
            icon: Icons.place_rounded,
            route: '/buyer-address',
          ),
          HomeProfileMenuItem(
            label: 'Kontak',
            icon: Icons.contact_phone_rounded,
            route: '/buyer-contact',
          ),
          HomeProfileMenuItem(
            label: 'Preferensi Properti (Rumah/Kos/Villa)',
            icon: Icons.house_rounded,
            route: '/property-preferences',
          ),
        ],
      ),
      HomeProfileSectionData(
        title: 'Aktivitas Pembelian',
        icon: Icons.shopping_bag_rounded,
        items: [
          HomeProfileMenuItem(
            label: 'Permintaan Konsultasi',
            icon: Icons.forum_rounded,
            route: '/buyer-consultation-requests',
          ),
          HomeProfileMenuItem(
            label: 'Jadwal Survei',
            icon: Icons.event_note_rounded,
            route: '/buyer-survey-requests',
          ),
          HomeProfileMenuItem(
            label: 'Status Pemesanan & Konfirmasi',
            icon: Icons.assignment_turned_in_rounded,
            route: '/purchase-status',
          ),
          HomeProfileMenuItem(
            label: 'Upload Bukti Transaksi Uang Muka',
            icon: Icons.upload_file_rounded,
            route: '/purchase-status',
          ),
        ],
      ),
    ];
  }

  Widget _buildExploreTab() {
    final featured = _featuredProperties;
    final exploreItems = _properties.isNotEmpty
        ? _properties
        : _featuredProperties;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Let\'s Explore',
                      style: TextStyle(
                        color: Color(0xFF2F2318),
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                        height: 1.05,
                      ),
                    ),
                    SizedBox(height: 5),
                    Text(
                      'Temukan properti yang paling cocok untuk kebutuhan Anda.',
                      style: TextStyle(
                        color: Color(0xFF6F5A47),
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: 220,
                height: 42,
                padding: const EdgeInsets.only(left: 12, right: 4),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x12000000),
                      blurRadius: 8,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _exploreSearchController,
                        textInputAction: TextInputAction.search,
                        onSubmitted: (value) => _openPropertySearch(
                          query: value,
                          title: 'Jelajah Properti',
                        ),
                        decoration: const InputDecoration(
                          border: InputBorder.none,
                          hintText: 'Search',
                          hintStyle: TextStyle(fontSize: 13),
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => _openPropertySearch(
                        query: _exploreSearchController.text,
                        title: 'Jelajah Properti',
                      ),
                      icon: const Icon(
                        Icons.search_rounded,
                        size: 20,
                        color: Color(0xFF2F2318),
                      ),
                      padding: EdgeInsets.zero,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 88,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _categories.length,
              separatorBuilder: (_, __) => const SizedBox(width: 10),
              itemBuilder: (context, index) {
                final item = _categories[index];
                final selected = _activeCategoryIndex == index;
                return _ExploreCategoryChip(
                  icon: item.icon,
                  label: item.label,
                  selected: selected,
                  accent: item.accent,
                  onTap: () => setState(() => _activeCategoryIndex = index),
                );
              },
            ),
          ),
          const SizedBox(height: 14),
          _ExploreSectionHeader(
            title: 'Properti Unggulan',
            actionLabel: 'See all',
            onActionTap: () => _openPropertySearch(
              featuredOnly: true,
              title: 'Properti Unggulan',
            ),
          ),
          const SizedBox(height: 10),
          if (featured.isEmpty)
            HomePropertyStateCard(
              message: 'Belum ada properti unggulan dari backend.',
              buttonLabel: 'Muat Ulang',
              onPressed: _loadProperties,
            )
          else
            SizedBox(
              height: 288,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: featured.length > 3 ? 3 : featured.length,
                separatorBuilder: (_, __) => const SizedBox(width: 12),
                itemBuilder: (context, index) {
                  final property = featured[index];
                  return _ExploreFeaturedPropertyCard(
                    property: property,
                    propertyService: _propertyService,
                    onTap: () => _openPropertyDetail(property),
                  );
                },
              ),
            ),
          const SizedBox(height: 16),
          _ExploreSectionHeader(
            title: 'Harga Terjangkau',
            actionLabel: 'Lihat',
            onActionTap: () => _openPropertySearch(
              maxPrice: 500000000,
              title: 'Harga Terjangkau',
            ),
          ),
          const SizedBox(height: 10),
          if (_isLoadingProperties)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 18),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_propertyErrorMessage != null)
            HomePropertyStateCard(
              message: _propertyErrorMessage!,
              buttonLabel: 'Coba Lagi',
              onPressed: _loadProperties,
            )
          else if (exploreItems.isEmpty)
            HomePropertyStateCard(
              message: 'Belum ada properti untuk ditampilkan.',
              buttonLabel: 'Muat Ulang',
              onPressed: _loadProperties,
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: exploreItems.length > 4 ? 4 : exploreItems.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final property = exploreItems[index];
                return _ExploreCompactPropertyCard(
                  property: property,
                  propertyService: _propertyService,
                  onTap: () => _openPropertyDetail(property),
                );
              },
            ),
        ],
      ),
    );
  }
}

class _LikedRecentCard extends StatelessWidget {
  const _LikedRecentCard({
    required this.property,
    required this.propertyService,
    required this.onTapDetail,
    required this.onUnlike,
  });

  final PropertyModel property;
  final PropertyService propertyService;
  final VoidCallback onTapDetail;
  final VoidCallback onUnlike;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE7D9C8)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x12000000),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Image.network(
              property.thumbnailUrl,
              width: 82,
              height: 64,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                width: 82,
                height: 64,
                color: const Color(0xFFEEDFCF),
                child: const Icon(Icons.image_not_supported_rounded),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  property.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF211A14),
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  property.location,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFF746353),
                    fontSize: 12.4,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  propertyService.formatPrice(property.price),
                  style: const TextStyle(
                    color: Color(0xFFA76624),
                    fontWeight: FontWeight.w800,
                    fontSize: 12.6,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            children: [
              OutlinedButton(
                onPressed: onTapDetail,
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF1F1A15),
                  side: const BorderSide(color: Color(0xFF1F1A15)),
                  visualDensity: VisualDensity.compact,
                ),
                child: const Text('Lihat'),
              ),
              TextButton(
                onPressed: onUnlike,
                style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                ),
                child: const Text(
                  'Hapus',
                  style: TextStyle(color: Color(0xFF8C4E1F)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _LikedHistoryTile extends StatelessWidget {
  const _LikedHistoryTile({
    required this.property,
    required this.propertyService,
    required this.onTap,
    required this.onUnlike,
  });

  final PropertyModel property;
  final PropertyService propertyService;
  final VoidCallback onTap;
  final VoidCallback onUnlike;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE7D9C8)),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.network(
                property.thumbnailUrl,
                width: 66,
                height: 66,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  width: 66,
                  height: 66,
                  color: const Color(0xFFEEDFCF),
                  child: const Icon(Icons.image_not_supported_rounded),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    property.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF211A14),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    property.location,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Color(0xFF746353),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(
                        Icons.star_rounded,
                        size: 15,
                        color: Color(0xFFF4B33A),
                      ),
                      const SizedBox(width: 2),
                      const Text(
                        '4.9',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          propertyService.formatPrice(property.price),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Color(0xFFA76624),
                            fontWeight: FontWeight.w800,
                            fontSize: 12.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            SizedBox(
              width: 34,
              height: 34,
              child: ElevatedButton(
                onPressed: onUnlike,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF121212),
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.zero,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(9),
                  ),
                ),
                child: const Icon(Icons.favorite_rounded, size: 18),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ExploreSectionHeader extends StatelessWidget {
  const _ExploreSectionHeader({
    required this.title,
    required this.actionLabel,
    required this.onActionTap,
  });

  final String title;
  final String actionLabel;
  final VoidCallback onActionTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              color: Color(0xFF2F2318),
              fontSize: 18,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
        TextButton(
          onPressed: onActionTap,
          style: TextButton.styleFrom(foregroundColor: const Color(0xFFCB7D2A)),
          child: Text(
            actionLabel,
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
        ),
      ],
    );
  }
}

class _ExploreCategoryChip extends StatelessWidget {
  const _ExploreCategoryChip({
    required this.icon,
    required this.label,
    required this.selected,
    required this.accent,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        width: 76,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? accent : Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selected ? Colors.transparent : const Color(0xFFE3C9A7),
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x10000000),
              blurRadius: 10,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: selected ? Colors.white : accent, size: 22),
            const SizedBox(height: 7),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: selected ? Colors.white : const Color(0xFF4B3828),
                fontSize: 12,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ExploreFeaturedPropertyCard extends StatelessWidget {
  const _ExploreFeaturedPropertyCard({
    required this.property,
    required this.propertyService,
    required this.onTap,
  });

  final PropertyModel property;
  final PropertyService propertyService;
  final VoidCallback onTap;

  String get _imageUrl {
    if (property.gallery.isNotEmpty &&
        property.gallery.first.imageUrl.isNotEmpty) {
      return property.gallery.first.imageUrl;
    }
    return property.thumbnailUrl;
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 250,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            boxShadow: const [
              BoxShadow(
                color: Color(0x22000000),
                blurRadius: 16,
                offset: Offset(0, 8),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.network(
                  _imageUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) =>
                      Container(color: const Color(0xFFF0E0CF)),
                ),
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.black.withValues(alpha: 0.04),
                        Colors.black.withValues(alpha: 0.35),
                        Colors.black.withValues(alpha: 0.76),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  top: 12,
                  left: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.90),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      property.category,
                      style: const TextStyle(
                        color: Color(0xFF8E4E16),
                        fontSize: 11,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 12,
                  right: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.30),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.star_rounded,
                          color: Color(0xFFF8C15A),
                          size: 14,
                        ),
                        const SizedBox(width: 3),
                        Text(
                          property.isFeatured ? 'Featured' : 'New',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  left: 14,
                  right: 14,
                  bottom: 14,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        property.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                          height: 1.05,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          const Icon(
                            Icons.place_rounded,
                            size: 14,
                            color: Colors.white,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              property.location,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Text(
                            propertyService.formatPrice(property.price),
                            style: const TextStyle(
                              color: Color(0xFFF7E0BC),
                              fontSize: 13.5,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const Spacer(),
                          const Icon(
                            Icons.arrow_forward_rounded,
                            color: Colors.white,
                            size: 18,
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

class _ExploreCompactPropertyCard extends StatelessWidget {
  const _ExploreCompactPropertyCard({
    required this.property,
    required this.propertyService,
    required this.onTap,
  });

  final PropertyModel property;
  final PropertyService propertyService;
  final VoidCallback onTap;

  String get _imageUrl {
    if (property.gallery.isNotEmpty &&
        property.gallery.first.imageUrl.isNotEmpty) {
      return property.gallery.first.imageUrl;
    }
    return property.thumbnailUrl;
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFE6D4BC)),
            boxShadow: const [
              BoxShadow(
                color: Color(0x0D000000),
                blurRadius: 10,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: SizedBox(
                  width: 74,
                  height: 74,
                  child: Image.network(
                    _imageUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      color: const Color(0xFFF0E0CF),
                      child: const Icon(
                        Icons.image_not_supported_rounded,
                        color: Color(0xFF8E4E16),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      property.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFF2F2318),
                        fontWeight: FontWeight.w900,
                        fontSize: 14.5,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      property.location,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFF786351),
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Text(
                          propertyService.formatPrice(property.price),
                          style: const TextStyle(
                            color: Color(0xFFCB7D2A),
                            fontWeight: FontWeight.w900,
                            fontSize: 13.5,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          property.promoBadge?.isNotEmpty == true
                              ? property.promoBadge!
                              : property.category,
                          style: const TextStyle(
                            color: Color(0xFF8E4E16),
                            fontSize: 11.2,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(
                Icons.chevron_right_rounded,
                color: Color(0xFFB28B62),
                size: 24,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
