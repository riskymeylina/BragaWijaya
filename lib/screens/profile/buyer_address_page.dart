import 'package:flutter/material.dart';

import '../../models/buyer_address_model.dart';
import '../../services/buyer_profile_service.dart';

class BuyerAddressPage extends StatefulWidget {
  const BuyerAddressPage({super.key});

  @override
  State<BuyerAddressPage> createState() => _BuyerAddressPageState();
}

class _BuyerAddressPageState extends State<BuyerAddressPage> {
  final BuyerProfileService _service = BuyerProfileService();
  final TextEditingController _recipientNameController =
      TextEditingController();
  final TextEditingController _provinceController = TextEditingController();
  final TextEditingController _cityController = TextEditingController();
  final TextEditingController _districtController = TextEditingController();
  final TextEditingController _subdistrictController = TextEditingController();
  final TextEditingController _postalCodeController = TextEditingController();
  final TextEditingController _addressLineController = TextEditingController();
  final TextEditingController _landmarkController = TextEditingController();

  bool _isLoading = true;
  bool _isSaving = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  @override
  void dispose() {
    _recipientNameController.dispose();
    _provinceController.dispose();
    _cityController.dispose();
    _districtController.dispose();
    _subdistrictController.dispose();
    _postalCodeController.dispose();
    _addressLineController.dispose();
    _landmarkController.dispose();
    super.dispose();
  }

  Future<void> _loadProfile() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final response = await _service.getMyBuyerProfile();
    if (!mounted) {
      return;
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      final profile = _service.parseProfile(response.body);
      _applyAddress(profile.address);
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

  void _applyAddress(BuyerAddressModel address) {
    _recipientNameController.text = address.recipientName;
    _provinceController.text = address.province;
    _cityController.text = address.city;
    _districtController.text = address.district;
    _subdistrictController.text = address.subdistrict;
    _postalCodeController.text = address.postalCode;
    _addressLineController.text = address.addressLine;
    _landmarkController.text = address.landmark;
  }

  BuyerAddressModel _buildAddress() {
    return BuyerAddressModel(
      recipientName: _recipientNameController.text.trim(),
      addressLine: _addressLineController.text.trim(),
      province: _provinceController.text.trim(),
      city: _cityController.text.trim(),
      district: _districtController.text.trim(),
      subdistrict: _subdistrictController.text.trim(),
      postalCode: _postalCodeController.text.trim(),
      landmark: _landmarkController.text.trim(),
    );
  }

  Future<void> _saveAddress() async {
    final address = _buildAddress();
    if (address.recipientName.isEmpty ||
        address.province.isEmpty ||
        address.city.isEmpty ||
        address.district.isEmpty ||
        address.subdistrict.isEmpty ||
        address.addressLine.isEmpty) {
      _showMessage('Lengkapi semua data alamat yang wajib diisi.');
      return;
    }

    if (address.postalCode.isNotEmpty &&
        !RegExp(r'^\d{5}$').hasMatch(address.postalCode)) {
      _showMessage('Kode pos harus 5 digit.');
      return;
    }

    setState(() {
      _isSaving = true;
    });

    final response = await _service.updateMyBuyerAddress(address);
    if (!mounted) {
      return;
    }

    setState(() {
      _isSaving = false;
    });

    _showMessage(_service.parseMessage(response.body));
    if (response.statusCode >= 200 && response.statusCode < 300) {
      final profile = _service.parseProfile(response.body);
      _applyAddress(profile.address);
      await _service.syncSessionUserFromResponse(response.body);
      if (mounted) {
        setState(() {});
      }
    }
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
        title: const Text('Alamat'),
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
            title: 'Gagal memuat alamat',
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
                  onPressed: _loadProfile,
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
          title: 'Alamat penerima',
          child: Text(
            'Simpan alamat utama Anda agar proses konsultasi dan transaksi properti lebih mudah ditindaklanjuti.',
            style: TextStyle(
              fontSize: 14,
              color: Color(0xFF6D5540),
              height: 1.4,
            ),
          ),
        ),
        const SizedBox(height: 12),
        _SectionCard(
          title: 'Informasi Penerima',
          child: _buildTextField(
            controller: _recipientNameController,
            label: 'Nama penerima',
          ),
        ),
        const SizedBox(height: 12),
        _SectionCard(
          title: 'Wilayah',
          child: Column(
            children: [
              _buildTextField(
                controller: _provinceController,
                label: 'Provinsi',
              ),
              const SizedBox(height: 12),
              _buildTextField(
                controller: _cityController,
                label: 'Kota / Kabupaten',
              ),
              const SizedBox(height: 12),
              _buildTextField(
                controller: _districtController,
                label: 'Kecamatan',
              ),
              const SizedBox(height: 12),
              _buildTextField(
                controller: _subdistrictController,
                label: 'Kelurahan / Desa',
              ),
              const SizedBox(height: 12),
              _buildTextField(
                controller: _postalCodeController,
                label: 'Kode pos',
                keyboardType: TextInputType.number,
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _SectionCard(
          title: 'Alamat Lengkap',
          child: Column(
            children: [
              _buildTextField(
                controller: _addressLineController,
                label: 'Jalan, nomor rumah, blok, dan detail lainnya',
                keyboardType: TextInputType.multiline,
                minLines: 3,
                maxLines: 5,
              ),
              const SizedBox(height: 12),
              _buildTextField(
                controller: _landmarkController,
                label: 'Patokan / catatan tambahan',
                keyboardType: TextInputType.multiline,
                minLines: 2,
                maxLines: 4,
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        SizedBox(
          height: 52,
          child: FilledButton(
            onPressed: _isSaving ? null : _saveAddress,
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
                    'Simpan Alamat',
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
    TextInputType keyboardType = TextInputType.text,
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
