import 'dart:typed_data';

import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../models/purchase_order_model.dart';

class InvoicePdfService {
  InvoicePdfService()
    : _currency = NumberFormat.currency(
        locale: 'id_ID',
        symbol: 'Rp ',
        decimalDigits: 0,
      ),
      _date = DateFormat('dd MMM yyyy, HH:mm');

  final NumberFormat _currency;
  final DateFormat _date;

  Future<Uint8List> buildInvoice(PurchaseOrderModel order) async {
    final document = pw.Document(title: 'Invoice #${order.id}');

    document.addPage(
      pw.MultiPage(
        pageTheme: pw.PageTheme(
          margin: const pw.EdgeInsets.all(32),
          theme: pw.ThemeData.withFont(
            base: await PdfGoogleFonts.robotoRegular(),
            bold: await PdfGoogleFonts.robotoBold(),
          ),
        ),
        build: (context) => [
          _buildHeader(order),
          pw.SizedBox(height: 22),
          _buildStatusBanner(order),
          pw.SizedBox(height: 18),
          _buildSection(
            title: 'Data Pemesan',
            rows: [
              _InvoiceRow('Nama', order.buyerNameSnapshot),
              _InvoiceRow('WhatsApp', order.buyerPhoneSnapshot ?? '-'),
              _InvoiceRow('Alamat', order.buyerAddressSnapshot ?? '-'),
              _InvoiceRow('Catatan', order.notes ?? '-'),
            ],
          ),
          pw.SizedBox(height: 14),
          _buildSection(
            title: 'Rincian Pesanan',
            rows: [
              _InvoiceRow('Properti', order.propertyTitle),
              _InvoiceRow('Lokasi', order.propertyLocation),
              _InvoiceRow('Metode Pembayaran', order.paymentMethod),
              _InvoiceRow('Tanggal Pesan', _formatDate(order.createdAt)),
              _InvoiceRow('Status', _statusLabel(order.status)),
            ],
          ),
          pw.SizedBox(height: 14),
          _buildPaymentSection(order),
          pw.SizedBox(height: 20),
          _buildFooter(),
        ],
      ),
    );

    return document.save();
  }

  Future<void> printInvoice(PurchaseOrderModel order) async {
    await Printing.layoutPdf(
      name: _fileName(order),
      onLayout: (_) => buildInvoice(order),
    );
  }

  Future<void> shareInvoice(PurchaseOrderModel order) async {
    await Printing.sharePdf(
      bytes: await buildInvoice(order),
      filename: _fileName(order),
    );
  }

  pw.Widget _buildHeader(PurchaseOrderModel order) {
    return pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Container(
          width: 54,
          height: 54,
          decoration: pw.BoxDecoration(
            color: PdfColor.fromHex('#1E2A5A'),
            borderRadius: pw.BorderRadius.circular(14),
          ),
          child: pw.Center(
            child: pw.Text(
              'PUI',
              style: pw.TextStyle(
                color: PdfColors.white,
                fontWeight: pw.FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ),
        ),
        pw.SizedBox(width: 14),
        pw.Expanded(
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                'Invoice Transaksi Properti',
                style: pw.TextStyle(
                  fontSize: 22,
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColor.fromHex('#171717'),
                ),
              ),
              pw.SizedBox(height: 5),
              pw.Text(
                'Invoice #${order.id}',
                style: pw.TextStyle(color: PdfColor.fromHex('#6B7280')),
              ),
            ],
          ),
        ),
        pw.Text(
          _formatDate(DateTime.now().toIso8601String()),
          style: pw.TextStyle(fontSize: 10, color: PdfColor.fromHex('#6B7280')),
        ),
      ],
    );
  }

  pw.Widget _buildStatusBanner(PurchaseOrderModel order) {
    return pw.Container(
      width: double.infinity,
      padding: const pw.EdgeInsets.all(14),
      decoration: pw.BoxDecoration(
        color: PdfColor.fromHex('#EFF4FF'),
        borderRadius: pw.BorderRadius.circular(14),
      ),
      child: pw.Row(
        children: [
          pw.Expanded(
            child: pw.Text(
              'Status Pembayaran: ${_statusLabel(order.status)}',
              style: pw.TextStyle(
                fontWeight: pw.FontWeight.bold,
                color: PdfColor.fromHex('#1E2A5A'),
              ),
            ),
          ),
          pw.Text(
            _currency.format(order.payableAmount),
            style: pw.TextStyle(
              fontSize: 18,
              fontWeight: pw.FontWeight.bold,
              color: PdfColor.fromHex('#1E2A5A'),
            ),
          ),
        ],
      ),
    );
  }

  pw.Widget _buildPaymentSection(PurchaseOrderModel order) {
    return pw.Container(
      width: double.infinity,
      padding: const pw.EdgeInsets.all(16),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColor.fromHex('#D8DEE9')),
        borderRadius: pw.BorderRadius.circular(14),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            'Informasi Pembayaran',
            style: pw.TextStyle(fontSize: 15, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 10),
          _buildRow('Nomor Rekening', order.paymentAccountNumber ?? '-'),
          _buildRow('Nama Pemilik Rekening', order.paymentAccountName ?? '-'),
          _buildRow('Keterangan', order.paymentBankNote ?? 'Bank BCA'),
          _buildRow(
            'Total Transfer',
            _currency.format(order.payableAmount),
            boldValue: true,
          ),
          _buildRow('Batas Pembayaran', _formatDate(order.paymentDueAt)),
        ],
      ),
    );
  }

  pw.Widget _buildSection({
    required String title,
    required List<_InvoiceRow> rows,
  }) {
    return pw.Container(
      width: double.infinity,
      padding: const pw.EdgeInsets.all(16),
      decoration: pw.BoxDecoration(
        color: PdfColor.fromHex('#FFFBF7'),
        borderRadius: pw.BorderRadius.circular(14),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            title,
            style: pw.TextStyle(fontSize: 15, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 10),
          ...rows.map((row) => _buildRow(row.label, row.value)),
        ],
      ),
    );
  }

  pw.Widget _buildRow(String label, String value, {bool boldValue = false}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 8),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.SizedBox(
            width: 150,
            child: pw.Text(
              label,
              style: pw.TextStyle(color: PdfColor.fromHex('#6B7280')),
            ),
          ),
          pw.Expanded(
            child: pw.Text(
              value.trim().isEmpty ? '-' : value,
              style: pw.TextStyle(
                fontWeight: boldValue
                    ? pw.FontWeight.bold
                    : pw.FontWeight.normal,
              ),
            ),
          ),
        ],
      ),
    );
  }

  pw.Widget _buildFooter() {
    return pw.Container(
      width: double.infinity,
      padding: const pw.EdgeInsets.all(12),
      decoration: pw.BoxDecoration(
        color: PdfColor.fromHex('#F3F4F6'),
        borderRadius: pw.BorderRadius.circular(12),
      ),
      child: pw.Text(
        'Dokumen ini dibuat otomatis oleh sistem. Pastikan data pembayaran sesuai dengan pesanan.',
        style: pw.TextStyle(fontSize: 10, color: PdfColor.fromHex('#6B7280')),
        textAlign: pw.TextAlign.center,
      ),
    );
  }

  String _formatDate(String? value) {
    final parsed = DateTime.tryParse(value ?? '');
    if (parsed == null) return '-';
    return _date.format(parsed.toLocal());
  }

  String _fileName(PurchaseOrderModel order) => 'invoice-${order.id}.pdf';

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
}

class _InvoiceRow {
  const _InvoiceRow(this.label, this.value);

  final String label;
  final String value;
}
