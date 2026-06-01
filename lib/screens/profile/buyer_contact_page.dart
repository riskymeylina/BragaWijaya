import 'package:flutter/material.dart';

import '../../models/buyer_contact_model.dart';
import '../../services/buyer_profile_service.dart';

class BuyerContactPage extends StatefulWidget {
  const BuyerContactPage({super.key});

  @override
  State<BuyerContactPage> createState() => _BuyerContactPageState();
}

class _BuyerContactPageState extends State<BuyerContactPage> {
  final BuyerProfileService _service = BuyerProfileService();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _whatsappController = TextEditingController();
  final TextEditingController _contactNoteController = TextEditingController();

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
    _emailController.dispose();
    _phoneController.dispose();
    _whatsappController.dispose();
    _contactNoteController.dispose();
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
      _applyContact(profile.contact);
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

  void _applyContact(BuyerContactModel contact) {
    _emailController.text = contact.email;
    _phoneController.text = contact.phone;
    _whatsappController.text = contact.whatsapp;
    _contactNoteController.text = contact.contactNote;
  }

  BuyerContactModel _buildContact() {
    return BuyerContactModel(
      email: _emailController.text.trim(),
      phone: _phoneController.text.trim(),
      whatsapp: _whatsappController.text.trim(),
      contactNote: _contactNoteController.text.trim(),
    );
  }

  Future<void> _saveContact() async {
    final contact = _buildContact();
    if (contact.email.isEmpty || contact.phone.isEmpty) {
      _showMessage('Email dan nomor HP wajib diisi.');
      return;
    }

    if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(contact.email)) {
      _showMessage('Format email tidak valid.');
      return;
    }

    setState(() {
      _isSaving = true;
    });

    final response = await _service.updateMyBuyerContact(contact);
    if (!mounted) {
      return;
    }

    setState(() {
      _isSaving = false;
    });

    _showMessage(_service.parseMessage(response.body));
    if (response.statusCode >= 200 && response.statusCode < 300) {
      final profile = _service.parseProfile(response.body);
      _applyContact(profile.contact);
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
        title: const Text('Kontak'),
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
            title: 'Gagal memuat kontak',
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
          title: 'Kontak utama',
          child: Text(
            'Gunakan data kontak aktif agar tim dapat menghubungi Anda terkait survei, konsultasi, dan proses pembelian properti.',
            style: TextStyle(
              fontSize: 14,
              color: Color(0xFF6D5540),
              height: 1.4,
            ),
          ),
        ),
        const SizedBox(height: 12),
        _SectionCard(
          title: 'Kontak Utama',
          child: Column(
            children: [
              _buildTextField(
                controller: _emailController,
                label: 'Email',
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 12),
              _buildTextField(
                controller: _phoneController,
                label: 'Nomor HP',
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 12),
              _buildTextField(
                controller: _whatsappController,
                label: 'Nomor WhatsApp',
                keyboardType: TextInputType.phone,
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _SectionCard(
          title: 'Catatan Kontak',
          child: _buildTextField(
            controller: _contactNoteController,
            label: 'Catatan komunikasi tambahan',
            keyboardType: TextInputType.multiline,
            minLines: 3,
            maxLines: 5,
          ),
        ),
        const SizedBox(height: 18),
        SizedBox(
          height: 52,
          child: FilledButton(
            onPressed: _isSaving ? null : _saveContact,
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
                    'Simpan Kontak',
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
