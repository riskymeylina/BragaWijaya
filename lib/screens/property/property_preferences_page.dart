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
  static const List<_PropertyTypeInfo> _propertyTypes = [
    _PropertyTypeInfo(
      label: 'Rumah',
      description: 'Tempat tinggal nyaman untuk keluarga',
      icon: Icons.home_rounded,
    ),
    _PropertyTypeInfo(
      label: 'Kos',
      description: 'Investasi kos menguntungkan',
      icon: Icons.apartment_rounded,
    ),
    _PropertyTypeInfo(
      label: 'Ruko',
      description: 'Cocok untuk usaha dan investasi',
      icon: Icons.storefront_rounded,
    ),
  ];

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

  final PropertyPreferencesService _service = PropertyPreferencesService();
  final TextEditingController _locationController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();

  bool _isLoading = true;
  bool _isSaving = false;
  String? _errorMessage;
  List<String> _selectedCategories = [];
  List<String> _selectedFacilities = [
    'Carport / Garage',
    'Taman',
    'Keamanan 24 Jam',
  ];
  RangeValues _priceRange = const RangeValues(200000000, 800000000);

  @override
  void initState() {
    super.initState();
    _loadPreferences();
  }

  @override
  void dispose() {
    _locationController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _loadPreferences() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final response = await _service.getMyPropertyPreferences();
    if (!mounted) return;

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
    _notesController.text = preferences.notes;

    final priceStart = preferences.minPrice?.toDouble() ?? _priceRange.start;
    final priceEnd = preferences.maxPrice?.toDouble() ?? _priceRange.end;
    setState(() {
      _priceRange = RangeValues(
        priceStart.clamp(0, 1000000000),
        priceEnd.clamp(priceStart, 1000000000),
      );
    });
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

    final preferences = PropertyPreferencesModel(
      preferredCategories: _selectedCategories,
      preferredLocation: preferredLocation,
      minPrice: _priceRange.start.round(),
      maxPrice: _priceRange.end.round(),
      minBedrooms: null,
      minBathrooms: null,
      minBuildingArea: null,
      minLandArea: null,
      notes: _notesController.text.trim(),
    );

    setState(() {
      _isSaving = true;
    });

    final response = await _service.updateMyPropertyPreferences(preferences);
    if (!mounted) return;

    setState(() {
      _isSaving = false;
    });

    _showMessage(_service.parseMessage(response.body));
    if (response.statusCode >= 200 && response.statusCode < 300) {
      _applyPreferences(_service.parsePreferences(response.body));
      setState(() {});
    }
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
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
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
          title: 'Mengapa atur preferensi?',
          child: Text(
            'Kami akan memberikan rekomendasi properti yang lebih relevan sesuai preferensi yang Anda pilih.',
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
            spacing: 12,
            runSpacing: 12,
            children: _propertyTypes.map((type) {
              final selected = _selectedCategories.contains(type.label);
              return GestureDetector(
                onTap: () => _toggleCategory(type.label),
                child: Container(
                  width: MediaQuery.of(context).size.width / 2 - 26,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: selected ? const Color(0xFFFFF1E2) : Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: selected
                          ? const Color(0xFF8E4E16)
                          : const Color(0xFFE9D7BF),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        type.icon,
                        color: selected
                            ? const Color(0xFF8E4E16)
                            : const Color(0xFF7D6D5F),
                        size: 24,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        type.label,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                          color: selected
                              ? const Color(0xFF8E4E16)
                              : const Color(0xFF3E2E20),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        type.description,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF7D6D5F),
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 12),
        _SectionCard(
          title: 'Lokasi Favorit',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildLocationField(),
              if (_locationController.text.isNotEmpty) ...[
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  children: [
                    Chip(
                      backgroundColor: const Color(0xFFFFF1E2),
                      label: Text(_locationController.text),
                      avatar: const Icon(
                        Icons.location_on_rounded,
                        size: 18,
                        color: Color(0xFF8E4E16),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),
        _SectionCard(
          title: 'Rentang Harga',
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildPriceLabel('Rp ${(_priceRange.start / 1000000).round()} jt'),
                  _buildPriceLabel('Rp ${(_priceRange.end / 1000000).round()} jt'),
                ],
              ),
              const SizedBox(height: 16),
              RangeSlider(
                values: _priceRange,
                min: 0,
                max: 1000000000,
                divisions: 10,
                labels: RangeLabels(
                  'Rp ${(_priceRange.start / 1000000).round()}jt',
                  'Rp ${(_priceRange.end / 1000000).round()}jt',
                ),
                activeColor: const Color(0xFF8E4E16),
                inactiveColor: const Color(0xFFE7D3B8),
                onChanged: (values) {
                  setState(() {
                    _priceRange = RangeValues(values.start, values.end);
                  });
                },
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: const [
                  Text('Rp 0'),
                  Text('Rp 250 jt'),
                  Text('Rp 500 jt'),
                  Text('Rp 750 jt'),
                  Text('Rp 1 M+'),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _SectionCard(
          title: 'Fasilitas yang Diinginkan',
          child: Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              'Carport / Garage',
              'Taman',
              'Keamanan 24 Jam',
              'Kolam Renang',
              'Balkon',
              'AC',
              'Dapur',
              'Ruang Kerja',
              'Lift',
            ].map(_buildSelectableChip).toList(),
          ),
        ),
        const SizedBox(height: 12),
        _SectionCard(
          title: 'Catatan Tambahan (Opsional)',
          child: _buildTextField(
            controller: _notesController,
            label: 'Tulis catatan Anda di sini...',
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

  Widget _buildLocationField() {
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
        setState(() {
          _locationController.text = selection;
        });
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
          decoration: _buildInputDecoration('Kota / kawasan yang diinginkan'),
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

  Widget _buildSelectableChip(String label) {
    final selected = _selectedFacilities.contains(label);
    return FilterChip(
      selected: selected,
      label: Text(label),
      onSelected: (_) {
        setState(() {
          if (selected) {
            _selectedFacilities.remove(label);
          } else {
            _selectedFacilities.add(label);
          }
        });
      },
      selectedColor: const Color(0xFFFFE4BF),
      backgroundColor: Colors.white,
      labelStyle: TextStyle(
        color: selected ? const Color(0xFF8E4E16) : const Color(0xFF5A4736),
        fontWeight: FontWeight.w700,
      ),
      side: const BorderSide(color: Color(0xFFE7CCAE)),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    );
  }

  Widget _buildPriceLabel(String value) {
    return Text(
      value,
      style: const TextStyle(
        fontWeight: FontWeight.w700,
        color: Color(0xFF3A2B1F),
      ),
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

class _PropertyTypeInfo {
  final String label;
  final String description;
  final IconData icon;

  const _PropertyTypeInfo({
    required this.label,
    required this.description,
    required this.icon,
  });
}
