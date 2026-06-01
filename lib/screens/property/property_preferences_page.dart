import 'package:flutter/material.dart';

import '../../models/property_preferences_model.dart';
import '../../services/property_preferences_service.dart';

class PropertyPreferencesPage extends StatefulWidget {
  const PropertyPreferencesPage({super.key});

  @override
  State<PropertyPreferencesPage> createState() =>
      _PropertyPreferencesPageState();
}

class _PropertyPreferencesPageState extends State<PropertyPreferencesPage> {
  static const List<String> _allCategories = ['Rumah', 'Kos', 'Ruko'];
  static const List<String> _indonesianCitySuggestions = [
    'Jakarta',
    'Bandung',
    'Surabaya',
    'Bekasi',
    'Depok',
    'Tangerang',
    'Bogor',
    'Semarang',
    'Yogyakarta',
    'Solo',
    'Malang',
    'Denpasar',
    'Medan',
    'Palembang',
    'Pekanbaru',
    'Batam',
    'Padang',
    'Bandar Lampung',
    'Banjarmasin',
    'Balikpapan',
    'Samarinda',
    'Pontianak',
    'Makassar',
    'Manado',
    'Kendari',
    'Palu',
    'Mataram',
    'Kupang',
    'Jayapura',
    'Cirebon',
    'Tasikmalaya',
    'Purwokerto',
    'Cimahi',
    'Sidoarjo',
    'Gresik',
    'Karawang',
    'Kabupaten Bandung',
    'Kabupaten Bandung Barat',
    'Kabupaten Bekasi',
    'Kabupaten Bogor',
    'Kabupaten Cianjur',
    'Kabupaten Cirebon',
    'Kabupaten Garut',
    'Kabupaten Indramayu',
    'Kabupaten Karawang',
    'Kabupaten Kuningan',
    'Kabupaten Majalengka',
    'Kabupaten Purwakarta',
    'Kabupaten Subang',
    'Kabupaten Sukabumi',
    'Kabupaten Sumedang',
    'Kabupaten Tasikmalaya',
    'Kabupaten Sleman',
    'Kabupaten Bantul',
    'Kabupaten Kulon Progo',
    'Kabupaten Gunungkidul',
    'Kabupaten Semarang',
    'Kabupaten Banyumas',
    'Kabupaten Cilacap',
    'Kabupaten Kebumen',
    'Kabupaten Magelang',
    'Kabupaten Klaten',
    'Kabupaten Sukoharjo',
    'Kabupaten Boyolali',
    'Kabupaten Sidoarjo',
    'Kabupaten Gresik',
    'Kabupaten Malang',
    'Kabupaten Pasuruan',
    'Kabupaten Banyuwangi',
    'Kabupaten Jember',
    'Kabupaten Badung',
    'Kabupaten Gianyar',
    'Kabupaten Tabanan',
    'Kabupaten Lombok Barat',
    'Kabupaten Lombok Tengah',
    'Kabupaten Deli Serdang',
    'Kabupaten Langkat',
    'Kabupaten Kampar',
    'Kabupaten Siak',
    'Kabupaten Ogan Ilir',
    'Kabupaten Banyuasin',
    'Kabupaten Kutai Kartanegara',
    'Kabupaten Maros',
    'Kabupaten Gowa',
  ];
  static const int _invalidNumberSentinel = -1;

  final PropertyPreferencesService _service = PropertyPreferencesService();
  final TextEditingController _locationController = TextEditingController();
  final TextEditingController _minPriceController = TextEditingController();
  final TextEditingController _maxPriceController = TextEditingController();
  final TextEditingController _minBedroomsController = TextEditingController();
  final TextEditingController _minBathroomsController = TextEditingController();
  final TextEditingController _minBuildingAreaController =
      TextEditingController();
  final TextEditingController _minLandAreaController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();

  bool _isLoading = true;
  bool _isSaving = false;
  String? _errorMessage;
  List<String> _selectedCategories = [];

  @override
  void initState() {
    super.initState();
    _loadPreferences();
  }

  @override
  void dispose() {
    _locationController.dispose();
    _minPriceController.dispose();
    _maxPriceController.dispose();
    _minBedroomsController.dispose();
    _minBathroomsController.dispose();
    _minBuildingAreaController.dispose();
    _minLandAreaController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _loadPreferences() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final response = await _service.getMyPropertyPreferences();
    if (!mounted) {
      return;
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      final preferences = _service.parsePreferences(response.body);
      _applyPreferences(preferences);
      setState(() {
        _isLoading = false;
      });
      return;
    }

    setState(() {
      _errorMessage = _service.parseMessage(response.body);
      _isLoading = false;
    });
  }

  void _applyPreferences(PropertyPreferencesModel preferences) {
    _selectedCategories = List<String>.from(preferences.preferredCategories);
    _locationController.text = preferences.preferredLocation;
    _minPriceController.text = preferences.minPrice?.toString() ?? '';
    _maxPriceController.text = preferences.maxPrice?.toString() ?? '';
    _minBedroomsController.text = preferences.minBedrooms?.toString() ?? '';
    _minBathroomsController.text = preferences.minBathrooms?.toString() ?? '';
    _minBuildingAreaController.text =
        preferences.minBuildingArea?.toString() ?? '';
    _minLandAreaController.text = preferences.minLandArea?.toString() ?? '';
    _notesController.text = preferences.notes;
  }

  Future<void> _savePreferences() async {
    if (_selectedCategories.isEmpty) {
      _showMessage('Pilih minimal satu jenis properti.');
      return;
    }

    final preferredLocation = _locationController.text.trim();
    if (preferredLocation.isEmpty) {
      _showMessage('Lokasi diminati wajib diisi.');
      return;
    }

    final minPrice = _parsePositiveOptionalInt(
      _minPriceController.text,
      'Harga minimum',
    );
    if (minPrice == _invalidNumberSentinel) {
      return;
    }

    final maxPrice = _parsePositiveOptionalInt(
      _maxPriceController.text,
      'Harga maksimum',
    );
    if (maxPrice == _invalidNumberSentinel) {
      return;
    }

    final minBedrooms = _parsePositiveOptionalInt(
      _minBedroomsController.text,
      'Minimal kamar tidur',
    );
    if (minBedrooms == _invalidNumberSentinel) {
      return;
    }

    final minBathrooms = _parsePositiveOptionalInt(
      _minBathroomsController.text,
      'Minimal kamar mandi',
    );
    if (minBathrooms == _invalidNumberSentinel) {
      return;
    }

    final minBuildingArea = _parsePositiveOptionalInt(
      _minBuildingAreaController.text,
      'Luas bangunan minimum',
    );
    if (minBuildingArea == _invalidNumberSentinel) {
      return;
    }

    final minLandArea = _parsePositiveOptionalInt(
      _minLandAreaController.text,
      'Luas tanah minimum',
    );
    if (minLandArea == _invalidNumberSentinel) {
      return;
    }

    if (minPrice != null && maxPrice != null && minPrice > maxPrice) {
      _showMessage(
        'Harga minimum tidak boleh lebih besar dari harga maksimum.',
      );
      return;
    }

    final preferences = PropertyPreferencesModel(
      preferredCategories: _selectedCategories,
      preferredLocation: preferredLocation,
      minPrice: minPrice,
      maxPrice: maxPrice,
      minBedrooms: minBedrooms,
      minBathrooms: minBathrooms,
      minBuildingArea: minBuildingArea,
      minLandArea: minLandArea,
      notes: _notesController.text.trim(),
    );

    setState(() {
      _isSaving = true;
    });

    final response = await _service.updateMyPropertyPreferences(preferences);
    if (!mounted) {
      return;
    }

    setState(() {
      _isSaving = false;
    });

    _showMessage(_service.parseMessage(response.body));
    if (response.statusCode >= 200 && response.statusCode < 300) {
      _applyPreferences(_service.parsePreferences(response.body));
      setState(() {});
    }
  }

  int? _parsePositiveOptionalInt(String value, String fieldLabel) {
    final normalized = value.trim();
    if (normalized.isEmpty) {
      return null;
    }

    final parsed = int.tryParse(normalized);
    if (parsed == null || parsed <= 0) {
      _showMessage('$fieldLabel harus lebih dari 0.');
      return _invalidNumberSentinel;
    }

    return parsed;
  }

  void _toggleCategory(String category) {
    setState(() {
      if (_selectedCategories.contains(category)) {
        _selectedCategories.remove(category);
      } else {
        _selectedCategories.add(category);
      }
    });
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F3EC),
      appBar: AppBar(
        title: const Text('Preferensi Properti'),
        backgroundColor: const Color(0xFFF8F3EC),
        elevation: 0,
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null) {
      return ListView(
        padding: const EdgeInsets.all(24),
        children: [
          _SectionCard(
            title: 'Gagal memuat preferensi',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _errorMessage!,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Color(0xFF6D5540),
                  ),
                ),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: _loadPreferences,
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF8E4E16),
                  ),
                  child: const Text('Coba lagi'),
                ),
              ],
            ),
          ),
        ],
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        const _SectionCard(
          title: 'Atur preferensi pencarian',
          child: Text(
            'Simpan filter properti agar kebutuhan rumah, kos, atau ruko Anda lebih mudah dicocokkan dengan data backend.',
            style: TextStyle(
              fontSize: 14,
              color: Color(0xFF6D5540),
              height: 1.4,
            ),
          ),
        ),
        const SizedBox(height: 12),
        _SectionCard(
          title: 'Jenis Properti',
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _allCategories.map((category) {
              final selected = _selectedCategories.contains(category);
              return FilterChip(
                selected: selected,
                label: Text(category),
                onSelected: (_) => _toggleCategory(category),
                selectedColor: const Color(0xFFFFE4BF),
                checkmarkColor: const Color(0xFF8E4E16),
                labelStyle: TextStyle(
                  color: selected
                      ? const Color(0xFF8E4E16)
                      : const Color(0xFF574332),
                  fontWeight: FontWeight.w700,
                ),
                side: const BorderSide(color: Color(0xFFE7CCAE)),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 12),
        _SectionCard(
          title: 'Lokasi Diminati',
          child: _buildLocationAutocomplete(),
        ),
        const SizedBox(height: 12),
        _SectionCard(
          title: 'Rentang Harga Properti',
          child: Column(
            children: [
              _buildTextField(
                controller: _minPriceController,
                label: 'Harga minimum',
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 12),
              _buildTextField(
                controller: _maxPriceController,
                label: 'Harga maksimum',
                keyboardType: TextInputType.number,
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _SectionCard(
          title: 'Kebutuhan Ruangan',
          child: Column(
            children: [
              _buildTextField(
                controller: _minBedroomsController,
                label: 'Minimal kamar tidur',
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 12),
              _buildTextField(
                controller: _minBathroomsController,
                label: 'Minimal kamar mandi',
                keyboardType: TextInputType.number,
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _SectionCard(
          title: 'Luas Minimum',
          child: Column(
            children: [
              _buildTextField(
                controller: _minBuildingAreaController,
                label: 'Luas bangunan minimum (m²)',
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 12),
              _buildTextField(
                controller: _minLandAreaController,
                label: 'Luas tanah minimum (m²)',
                keyboardType: TextInputType.number,
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _SectionCard(
          title: 'Catatan Tambahan',
          child: _buildTextField(
            controller: _notesController,
            label: 'Kebutuhan tambahan',
            keyboardType: TextInputType.multiline,
            minLines: 3,
            maxLines: 5,
          ),
        ),
        const SizedBox(height: 18),
        SizedBox(
          height: 52,
          child: FilledButton(
            onPressed: _isSaving ? null : _savePreferences,
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF8E4E16),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            child: _isSaving
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Text(
                    'Simpan Preferensi',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
          ),
        ),
      ],
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required TextInputType keyboardType,
    int minLines = 1,
    int maxLines = 1,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      minLines: minLines,
      maxLines: maxLines,
      decoration: _buildInputDecoration(label),
    );
  }

  Widget _buildLocationAutocomplete() {
    return Autocomplete<String>(
      initialValue: TextEditingValue(text: _locationController.text),
      optionsBuilder: (textEditingValue) {
        final query = textEditingValue.text.trim().toLowerCase();
        if (query.isEmpty) {
          return _indonesianCitySuggestions.take(8);
        }

        return _indonesianCitySuggestions.where(
          (city) => city.toLowerCase().contains(query),
        );
      },
      onSelected: (selection) {
        _locationController.text = selection;
      },
      fieldViewBuilder:
          (context, textEditingController, focusNode, onFieldSubmitted) {
            if (textEditingController.text != _locationController.text) {
              textEditingController.value = TextEditingValue(
                text: _locationController.text,
                selection: TextSelection.collapsed(
                  offset: _locationController.text.length,
                ),
              );
            }

            textEditingController.addListener(() {
              _locationController.value = textEditingController.value;
            });

            return TextField(
              controller: textEditingController,
              focusNode: focusNode,
              textInputAction: TextInputAction.done,
              decoration:
                  _buildInputDecoration(
                    'Kota / kawasan yang diinginkan',
                  ).copyWith(
                    helperText:
                        'Saran kota di Indonesia akan muncul saat mengetik',
                  ),
              onSubmitted: (_) => onFieldSubmitted(),
            );
          },
      optionsViewBuilder: (context, onSelected, options) {
        return Align(
          alignment: Alignment.topLeft,
          child: Material(
            elevation: 4,
            borderRadius: BorderRadius.circular(14),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 500, maxHeight: 220),
              child: ListView.builder(
                padding: EdgeInsets.zero,
                shrinkWrap: true,
                itemCount: options.length,
                itemBuilder: (context, index) {
                  final option = options.elementAt(index);
                  return ListTile(
                    dense: true,
                    title: Text(option),
                    onTap: () => onSelected(option),
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }

  InputDecoration _buildInputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      filled: true,
      fillColor: const Color(0xFFFFFBF6),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFE3C8A5)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFE3C8A5)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFB97731), width: 1.4),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final Widget child;

  const _SectionCard({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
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
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: Color(0xFF3A2B1F),
            ),
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}
