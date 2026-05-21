import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

import '../../models/purchase_order_model.dart';
import '../../services/purchase_service.dart';
import 'widgets/purchase_theme.dart';
import 'widgets/payment_info_card.dart';
import 'widgets/requirements_checker.dart';
import 'widgets/upload_area.dart';
import 'widgets/payment_proof_preview.dart';

class UploadPaymentPage extends StatefulWidget {
  const UploadPaymentPage({super.key, required this.order});

  final PurchaseOrderModel order;

  @override
  State<UploadPaymentPage> createState() => _UploadPaymentPageState();
}

class _UploadPaymentPageState extends State<UploadPaymentPage> {
  final PurchaseService _purchaseService = PurchaseService();
  final DateFormat _dateFormat = DateFormat('dd MMM yyyy, HH:mm', 'id_ID');

  final ImagePicker _picker = ImagePicker();

  XFile? _selectedImage;
  bool _isUploading = false;
  bool _isLocaleReady = false;

  @override
  void initState() {
    super.initState();
    _preparePage();
  }

  Future<void> _preparePage() async {
    await initializeDateFormatting('id_ID');
    if (!mounted) return;
    setState(() => _isLocaleReady = true);
  }

  String _formatPrice(double price) {
    final formatter = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );
    return formatter.format(price);
  }

  String _statusLabel(String status) {
    switch (status) {
      case 'pending_payment':
        return 'Menunggu Pembayaran';
      case 'payment_uploaded':
        return 'Bukti Diunggah';
      case 'payment_review':
        return 'Sedang Ditinjau';
      case 'confirmed':
        return 'Dikonfirmasi';
      case 'rejected':
        return 'Ditolak';
      case 'cancelled':
        return 'Dibatalkan';
      default:
        return status;
    }
  }

  String _formatDate(String? value) {
    final parsed = DateTime.tryParse(value ?? '');
    if (parsed == null) return '-';
    return _dateFormat.format(parsed.toLocal());
  }

  Future<void> _upload() async {
    if (_selectedImage == null) {
      _showMessage(
        'Pilih gambar bukti pembayaran terlebih dahulu',
        isError: true,
      );
      return;
    }

    setState(() => _isUploading = true);

    final response = await _purchaseService.uploadPaymentProof(
      purchaseId: widget.order.id,
      imageFile: _selectedImage!,
    );

    if (!mounted) return;
    setState(() => _isUploading = false);

    if (response.statusCode >= 200 && response.statusCode < 300) {
      _showMessage('Bukti pembayaran berhasil diunggah!', isError: false);
      await Future.delayed(const Duration(milliseconds: 1500));
      if (mounted) {
        Navigator.pop(context, true);
      }
    } else {
      _showMessage(_purchaseService.parseMessage(response.body), isError: true);
    }
  }

  Future<void> _replaceImage(ImageSource source) async {
    try {
      final image = await _picker.pickImage(
        source: source,
        maxWidth: 1920,
        maxHeight: 1920,
        imageQuality: 85,
      );
      if (image != null && mounted) {
        setState(() => _selectedImage = image);
      }
    } catch (_) {
      _showMessage('Gagal mengambil gambar', isError: true);
    }
  }

  void _showMessage(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              isError
                  ? Icons.error_outline_rounded
                  : Icons.check_circle_rounded,
              color: Colors.white,
              size: 20,
            ),
            const SizedBox(width: 12),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: isError ? PurchaseTheme.error : PurchaseTheme.success,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(PurchaseTheme.radiusMedium),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PurchaseTheme.background,
      appBar: AppBar(
        backgroundColor: PurchaseTheme.background,
        foregroundColor: PurchaseTheme.darkBrown,
        elevation: 0,
        title: const Text(
          'Unggah Bukti Pembayaran',
          style: TextStyle(
            fontWeight: FontWeight.w800,
            fontFamily: 'TomatoGrotesk',
          ),
        ),
      ),
      body: !_isLocaleReady
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                PurchaseTheme.spacing16,
                PurchaseTheme.spacing16,
                PurchaseTheme.spacing16,
                PurchaseTheme.spacing32,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. Order Summary Header
                  Container(
                    decoration: PurchaseTheme.cardDecoration(),
                    padding: const EdgeInsets.all(PurchaseTheme.spacing16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: PurchaseTheme.orangeBg,
                                borderRadius: BorderRadius.circular(
                                  PurchaseTheme.radiusSmall,
                                ),
                              ),
                              child: const Icon(
                                Icons.shopping_cart_rounded,
                                color: PurchaseTheme.brown,
                                size: PurchaseTheme.iconMedium,
                              ),
                            ),
                            const SizedBox(width: PurchaseTheme.spacing12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Ringkasan Pesanan',
                                    style: PurchaseTheme.heading2,
                                  ),
                                  const SizedBox(
                                    height: PurchaseTheme.spacing4,
                                  ),
                                  Text(
                                    widget.order.propertyTitle,
                                    style: PurchaseTheme.bodySecondary,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: PurchaseTheme.spacing16),
                        PaymentInfoCard(
                          order: widget.order,
                          formatPrice: _formatPrice,
                          formatDate: _formatDate,
                          statusLabel: _statusLabel,
                          compact: true,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: PurchaseTheme.spacing24),

                  // 2. Payment Proof Requirements
                  RequirementsChecker(showOnOpen: true),

                  const SizedBox(height: PurchaseTheme.spacing24),

                  // 3. Upload Area
                  Container(
                    decoration: PurchaseTheme.cardDecoration(),
                    padding: const EdgeInsets.all(PurchaseTheme.spacing16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Unggah Bukti Pembayaran',
                          style: PurchaseTheme.heading2,
                        ),
                        const SizedBox(height: PurchaseTheme.spacing4),
                        Text(
                          'Pilih bukti pembayaran dari galeri atau ambil foto',
                          style: PurchaseTheme.bodySecondary,
                        ),
                        const SizedBox(height: PurchaseTheme.spacing16),
                        if (_selectedImage != null)
                          PaymentProofPreview(
                            imageFile: _selectedImage!,
                            onRemove: () =>
                                setState(() => _selectedImage = null),
                            onReplace: () {
                              // Show image picker
                              showModalBottomSheet(
                                context: context,
                                builder: (context) => Container(
                                  padding: const EdgeInsets.all(
                                    PurchaseTheme.spacing16,
                                  ),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      ListTile(
                                        leading: const Icon(
                                          Icons.photo_library_rounded,
                                        ),
                                        title: const Text('Galeri'),
                                        onTap: () {
                                          Navigator.pop(context);
                                          _replaceImage(ImageSource.gallery);
                                        },
                                      ),
                                      ListTile(
                                        leading: const Icon(
                                          Icons.camera_alt_rounded,
                                        ),
                                        title: const Text('Kamera'),
                                        onTap: () {
                                          Navigator.pop(context);
                                          _replaceImage(ImageSource.camera);
                                        },
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          )
                        else
                          UploadArea(
                            onImageSelected: (image) {
                              setState(() => _selectedImage = image);
                            },
                            onImageRemoved: () {
                              setState(() => _selectedImage = null);
                            },
                          ),
                      ],
                    ),
                  ),

                  const SizedBox(height: PurchaseTheme.spacing24),

                  // 4. Submit Button
                  SizedBox(
                    width: double.infinity,
                    height: PurchaseTheme.buttonHeight,
                    child: ElevatedButton(
                      onPressed: (_isUploading || _selectedImage == null)
                          ? null
                          : _upload,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: PurchaseTheme.navy,
                        foregroundColor: Colors.white,
                        disabledBackgroundColor: Colors.grey.shade300,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            PurchaseTheme.radiusLarge,
                          ),
                        ),
                        elevation: 4,
                      ),
                      child: _isUploading
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  Colors.white,
                                ),
                              ),
                            )
                          : const Text(
                              'Unggah Bukti Pembayaran',
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w800,
                                fontFamily: 'TomatoGrotesk',
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildOrderField(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: PurchaseTheme.hint),
        const SizedBox(height: 4),
        Text(
          value,
          style: PurchaseTheme.body,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}
