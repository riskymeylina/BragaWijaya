import 'package:flutter/material.dart';

import '../../models/buyer_address_model.dart';
import '../../models/buyer_contact_model.dart';
import '../../services/buyer_profile_service.dart';

class BuyerAdministrationPage extends StatefulWidget {
  const BuyerAdministrationPage({super.key});

  @override
  State<BuyerAdministrationPage> createState() =>
      _BuyerAdministrationPageState();
}

class _BuyerAdministrationPageState extends State<BuyerAdministrationPage> {
  final BuyerProfileService _profileService = BuyerProfileService();

  bool _isLoading = true;
  String? _errorMessage;
  BuyerProfileData? _profile;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final response = await _profileService.getMyBuyerProfile();
    if (!mounted) return;

    if (response.statusCode < 200 || response.statusCode >= 300) {
      setState(() {
        _errorMessage = _profileService.parseMessage(response.body);
        _isLoading = false;
      });
      return;
    }

    setState(() {
      _profile = _profileService.parseProfile(response.body);
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF7ED),
      appBar: AppBar(
        title: const Text('Data Administrasi Diri'),
        backgroundColor: const Color(0xFFFFF7ED),
      ),
      body: RefreshIndicator(onRefresh: _loadProfile, child: _buildBody()),
    );
  }

  Widget _buildBody() {
    if (_isLoading) return const Center(child: CircularProgressIndicator());
    if (_errorMessage != null) {
      return _MessageState(
        title: 'Gagal memuat profil',
        message: _errorMessage!,
        actionLabel: 'Coba lagi',
        onAction: _loadProfile,
      );
    }

    final profile = _profile;
    if (profile == null) {
      return const _MessageState(
        title: 'Profil belum tersedia',
        message:
            'Lengkapi data kontak dan alamat untuk mulai menggunakan administrasi diri.',
      );
    }

    final userName = (profile.user?['name'] ?? 'Pembeli').toString();
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      children: [
        _HeaderCard(name: userName, email: profile.contact.email),
        const SizedBox(height: 14),
        _ContactCard(contact: profile.contact),
        const SizedBox(height: 14),
        _AddressCard(address: profile.address),
      ],
    );
  }
}

class _HeaderCard extends StatelessWidget {
  final String name;
  final String email;

  const _HeaderCard({required this.name, required this.email});

  @override
  Widget build(BuildContext context) {
    return _SectionCard(
      child: Row(
        children: [
          const CircleAvatar(
            radius: 26,
            backgroundColor: Color(0xFFFFE8C7),
            child: Icon(Icons.badge_rounded, color: Color(0xFF8F4E1E)),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  email.isEmpty ? 'Email belum diisi' : email,
                  style: const TextStyle(color: Color(0xFF7A6552)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ContactCard extends StatelessWidget {
  final BuyerContactModel contact;

  const _ContactCard({required this.contact});

  @override
  Widget build(BuildContext context) {
    return _SectionCard(
      title: 'Kontak',
      actionLabel: 'Edit Kontak',
      onAction: () => Navigator.pushNamed(context, '/buyer-contact'),
      child: Column(
        children: [
          _InfoRow(label: 'Email', value: contact.email),
          _InfoRow(label: 'Telepon', value: contact.phone),
          _InfoRow(label: 'WhatsApp', value: contact.whatsapp),
          _InfoRow(label: 'Catatan', value: contact.contactNote),
        ],
      ),
    );
  }
}

class _AddressCard extends StatelessWidget {
  final BuyerAddressModel address;

  const _AddressCard({required this.address});

  @override
  Widget build(BuildContext context) {
    return _SectionCard(
      title: 'Alamat',
      actionLabel: 'Edit Alamat',
      onAction: () => Navigator.pushNamed(context, '/buyer-address'),
      child: Column(
        children: [
          _InfoRow(label: 'Penerima', value: address.recipientName),
          _InfoRow(label: 'Alamat', value: address.addressLine),
          _InfoRow(label: 'Provinsi', value: address.province),
          _InfoRow(label: 'Kota', value: address.city),
          _InfoRow(label: 'Kecamatan', value: address.district),
          _InfoRow(label: 'Kelurahan', value: address.subdistrict),
          _InfoRow(label: 'Kode Pos', value: address.postalCode),
          _InfoRow(label: 'Patokan', value: address.landmark),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String? title;
  final String? actionLabel;
  final VoidCallback? onAction;
  final Widget child;

  const _SectionCard({
    this.title,
    this.actionLabel,
    this.onAction,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFE9D7BF)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title != null) ...[
            Row(
              children: [
                Expanded(
                  child: Text(
                    title!,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                if (actionLabel != null && onAction != null)
                  TextButton(onPressed: onAction, child: Text(actionLabel!)),
              ],
            ),
            const SizedBox(height: 8),
          ],
          child,
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 96,
            child: Text(
              label,
              style: const TextStyle(
                color: Color(0xFF7A6552),
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value.trim().isEmpty ? '-' : value,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

class _MessageState extends StatelessWidget {
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  const _MessageState({
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(24),
      children: [
        _SectionCard(
          child: Column(
            children: [
              const Icon(
                Icons.badge_rounded,
                size: 44,
                color: Color(0xFF8F4E1E),
              ),
              const SizedBox(height: 12),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                message,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Color(0xFF7A6552)),
              ),
              if (actionLabel != null && onAction != null) ...[
                const SizedBox(height: 16),
                FilledButton(onPressed: onAction, child: Text(actionLabel!)),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
