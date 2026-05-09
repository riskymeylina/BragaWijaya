import 'package:flutter/material.dart' hide FormField;
import 'package:intl/intl.dart';

import '../../services/auth_service.dart';
import '../../services/buyer_profile_service.dart';
import '../../services/purchase_service.dart';
import 'widgets/form_field.dart' as custom_form;
import 'widgets/payment_method_selector.dart';
import 'widgets/purchase_theme.dart';

class PurchaseFormPage extends StatefulWidget {
  const PurchaseFormPage({
    super.key,
    required this.propertyId,
    required this.propertyTitle,
    required this.propertyPrice,
  });

  final int propertyId;
  final String propertyTitle;
  final int propertyPrice;

  @override
  State<PurchaseFormPage> createState() => _PurchaseFormPageState();
}

class _PurchaseFormPageState extends State<PurchaseFormPage> {
  final PurchaseService _purchaseService = PurchaseService();
  final BuyerProfileService _buyerProfileService = BuyerProfileService();
  final ScrollController _scrollController = ScrollController();

  final _buyerNameController = TextEditingController();
  final _buyerPhoneController = TextEditingController();
  final _buyerAddressController = TextEditingController();
  final _notesController = TextEditingController();

  String _selectedPaymentMethod = 'KPR';
  bool _isLoading = true;
  bool _isSubmitting = false;

  String? _validateBuyerName(String? value) {
    if (value?.isEmpty ?? true) return 'Nama pemesan wajib diisi';
    return null;
  }

  String? _validatePhone(String? value) {
    if (value == null || value.isEmpty) return null;
    final digitsOnly = value.replaceAll(RegExp(r'\D'), '');
    if (digitsOnly.length < 10) return 'Nomor telepon tidak valid';
    return null;
  }

  String _formatPrice(double price) {
    final formatter = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );
    return formatter.format(price);
  }

  @override
  void initState() {
    super.initState();
    _prefillBuyerData();
  }

  @override
  void dispose() {
    _buyerNameController.dispose();
    _buyerPhoneController.dispose();
    _buyerAddressController.dispose();
    _notesController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _prefillBuyerData() async {
    final session = AuthService().getSession();
    _buyerNameController.text = (session?['name'] ?? '').toString();

    try {
      final profileResp = await _buyerProfileService.getMyBuyerProfile();
      if (!mounted) return;

      if (profileResp.statusCode >= 200 && profileResp.statusCode < 300) {
        final profile = _buyerProfileService.parseProfile(profileResp.body);
        _buyerPhoneController.text = profile.contact.whatsapp ?? '';
        final parts = <String>[
          if ((profile.address.addressLine ?? '').isNotEmpty)
            profile.address.addressLine!,
          if ((profile.address.district ?? '').isNotEmpty)
            profile.address.district!,
          if ((profile.address.city ?? '').isNotEmpty) profile.address.city!,
          if ((profile.address.province ?? '').isNotEmpty)
            profile.address.province!,
          if ((profile.address.postalCode ?? '').isNotEmpty)
            profile.address.postalCode!,
        ];
        _buyerAddressController.text = parts.join(', ');
      }
    } catch (_) {
      // Profile unavailable — buyer fills in manually
    }

    if (!mounted) return;
    setState(() => _isLoading = false);
  }

  Future<void> _submit() async {
    final name = _buyerNameController.text.trim();
    final phone = _buyerPhoneController.text.trim();
    final address = _buyerAddressController.text.trim();
    final notes = _notesController.text.trim();

    if (name.isEmpty) {
      _showMessage('Nama pemesan wajib diisi');
      return;
    }

    setState(() => _isSubmitting = true);

    final response = await _purchaseService.createPurchase(
      propertyId: widget.propertyId,
      paymentMethod: _selectedPaymentMethod,
      buyerName: name,
      buyerPhone: phone.isEmpty ? null : phone,
      buyerAddress: address.isEmpty ? null : address,
      notes: notes.isEmpty ? null : notes,
    );

    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (response.statusCode >= 200 && response.statusCode < 300) {
      _showMessage('Pemesanan berhasil! Silakan unggah bukti pembayaran.');
      Navigator.pushReplacementNamed(context, '/purchase-status');
    } else {
      _showMessage(_purchaseService.parseMessage(response.body));
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final total = _formatPrice(widget.propertyPrice.toDouble());

    return Scaffold(
      backgroundColor: PurchaseTheme.checkoutBackground,
      appBar: AppBar(
        backgroundColor: PurchaseTheme.cardBackground,
        foregroundColor: const Color(0xFF171717),
        elevation: 0,
        centerTitle: true,
        title: const Text('Checkout', style: PurchaseTheme.checkoutTitle),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: PurchaseTheme.spacing12),
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                decoration: BoxDecoration(
                  color: const Color(0xFFF3F1FF),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: const Text(
                  '10sn',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: PurchaseTheme.navy,
                    fontFamily: 'TomatoGrotesk',
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation(PurchaseTheme.navy),
              ),
            )
          : SingleChildScrollView(
              controller: _scrollController,
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 120),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _PropertySummaryRow(
                    title: widget.propertyTitle,
                    price: total,
                  ),
                  const SizedBox(height: 22),
                  _CheckoutSection(
                    title: 'Metode Pembayaran',
                    child: PaymentMethodSelector(
                      selected: _selectedPaymentMethod,
                      onChanged: (method) =>
                          setState(() => _selectedPaymentMethod = method),
                    ),
                  ),
                  const SizedBox(height: 18),
                  _CheckoutSection(
                    title: 'Data Pemesan',
                    child: Column(
                      children: [
                        custom_form.FormField(
                          controller: _buyerNameController,
                          label: 'Nama Lengkap',
                          hint: 'Masukkan nama sesuai KTP',
                          isRequired: true,
                          validator: _validateBuyerName,
                          icon: Icons.person_outline_rounded,
                          validateRealTime: true,
                          textCapitalization: TextCapitalization.words,
                        ),
                        const SizedBox(height: PurchaseTheme.spacing16),
                        custom_form.FormField(
                          controller: _buyerPhoneController,
                          label: 'Nomor WhatsApp',
                          hint: '08xx xxxx xxxx',
                          keyboardType: TextInputType.phone,
                          validator: _validatePhone,
                          icon: Icons.phone_outlined,
                          validateRealTime: true,
                          formatPhone: true,
                        ),
                        const SizedBox(height: PurchaseTheme.spacing16),
                        custom_form.FormField(
                          controller: _buyerAddressController,
                          label: 'Alamat Korespondensi',
                          hint: 'Alamat lengkap untuk korespondensi',
                          maxLength: 255,
                          showCharacterCount: true,
                          validateRealTime: false,
                        ),
                        const SizedBox(height: PurchaseTheme.spacing16),
                        custom_form.FormField(
                          controller: _notesController,
                          label: 'Catatan Tambahan',
                          hint: 'Informasi tambahan untuk tim marketing',
                          maxLength: 500,
                          showCharacterCount: true,
                          validateRealTime: false,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
          decoration: const BoxDecoration(
            color: PurchaseTheme.cardBackground,
            border: Border(top: BorderSide(color: PurchaseTheme.dividerColor)),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Total',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF777777),
                        fontFamily: 'TomatoGrotesk',
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      total,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF171717),
                        fontFamily: 'TomatoGrotesk',
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: PurchaseTheme.spacing14),
              SizedBox(
                height: PurchaseTheme.checkoutButtonHeight,
                width: 128,
                child: ElevatedButton(
                  onPressed: _isSubmitting ? null : _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: PurchaseTheme.navy,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: Colors.grey.shade300,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                  child: _isSubmitting
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.4,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Colors.white,
                            ),
                          ),
                        )
                      : const Text(
                          'Pesan',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            fontFamily: 'TomatoGrotesk',
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PropertySummaryRow extends StatelessWidget {
  const _PropertySummaryRow({required this.title, required this.price});

  final String title;
  final String price;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.only(bottom: 18),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: PurchaseTheme.dividerColor)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFFFDD096), Color(0xFF8E4E16)],
              ),
            ),
            child: const Icon(
              Icons.home_work_rounded,
              color: Colors.white,
              size: 28,
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF171717),
                    fontFamily: 'TomatoGrotesk',
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  price,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF777777),
                    fontFamily: 'TomatoGrotesk',
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Pemesanan Properti  x1',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF303030),
                    fontFamily: 'TomatoGrotesk',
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

class _CheckoutSection extends StatelessWidget {
  const _CheckoutSection({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w800,
            color: Color(0xFF303030),
            fontFamily: 'TomatoGrotesk',
          ),
        ),
        const SizedBox(height: PurchaseTheme.spacing10),
        child,
      ],
    );
  }
}
