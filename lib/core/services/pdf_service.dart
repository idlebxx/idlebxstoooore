import 'dart:io';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:path_provider/path_provider.dart';
import 'package:intl/intl.dart';

import '../models/invoice.dart';
import '../models/tenant.dart';

class PdfService {
  /// Generate invoice PDF and return file path
  static Future<String> generateInvoicePdf({
    required Invoice invoice,
    required Tenant tenant,
  }) async {
    final pdf = pw.Document();

    final arabicDate = DateFormat('yyyy-MM-dd HH:mm', 'en')
        .format(invoice.createdAt);

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.roll80,
        margin: const pw.EdgeInsets.all(16),
        build: (ctx) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.center,
          children: [
            // Header
            pw.Text(
              tenant.storeName,
              style: pw.TextStyle(
                  fontSize: 18, fontWeight: pw.FontWeight.bold),
            ),
            pw.SizedBox(height: 4),
            pw.Text('فاتورة بيع',
                style: const pw.TextStyle(fontSize: 12)),
            pw.SizedBox(height: 4),
            pw.Text('رقم: ${invoice.invoiceNumber}',
                style: const pw.TextStyle(fontSize: 10)),
            pw.Text('التاريخ: $arabicDate',
                style: const pw.TextStyle(fontSize: 10)),
            pw.Divider(thickness: 1),

            // Items
            ...invoice.items.map((item) => pw.Padding(
                  padding: const pw.EdgeInsets.symmetric(vertical: 2),
                  child: pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Expanded(
                          child: pw.Text(item.productName,
                              style: const pw.TextStyle(fontSize: 10))),
                      pw.Text('${item.quantity}×${item.price.toStringAsFixed(2)}',
                          style: const pw.TextStyle(fontSize: 10)),
                      pw.SizedBox(width: 8),
                      pw.Text('${item.total.toStringAsFixed(2)}',
                          style: pw.TextStyle(
                              fontSize: 10,
                              fontWeight: pw.FontWeight.bold)),
                    ],
                  ),
                )),

            pw.Divider(thickness: 1),

            // Totals
            _totalRow('الإجمالي', invoice.total),
            if (invoice.discount > 0)
              _totalRow('الخصم', -invoice.discount),
            if (invoice.tax > 0) _totalRow('الضريبة', invoice.tax),
            pw.Divider(thickness: 1),
            _totalRow('الصافي', invoice.finalTotal, bold: true),

            pw.SizedBox(height: 16),
            pw.Text('شكراً لتسوقكم',
                style: pw.TextStyle(
                    fontSize: 12, fontWeight: pw.FontWeight.bold)),
            pw.Text('MOOHAMED Market',
                style: pw.TextStyle(
                    fontSize: 8, color: PdfColors.grey600)),
          ],
        ),
      ),
    );

    final output = await getTemporaryDirectory();
    final file = File('${output.path}/invoice_${invoice.invoiceNumber}.pdf');
    await file.writeAsBytes(await pdf.save());
    return file.path;
  }

  static pw.Widget _totalRow(String label, double amount, {bool bold = false}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 2),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(label,
              style: pw.TextStyle(
                  fontSize: 11, fontWeight: bold ? pw.FontWeight.bold : null)),
          pw.Text('${amount.toStringAsFixed(2)} ج',
              style: pw.TextStyle(
                  fontSize: 11, fontWeight: bold ? pw.FontWeight.bold : null)),
        ],
      ),
    );
  }

  /// Print via system printer
  static Future<void> printInvoice(Invoice invoice, Tenant tenant) async {
    await Printing.layoutPdf(
      name: 'Invoice ${invoice.invoiceNumber}',
      onLayout: (format) async {
        final pdf = pw.Document();
        pdf.addPage(pw.Page(
          pageFormat: format,
          build: (_) => pw.Center(
            child: pw.Text('Invoice ${invoice.invoiceNumber}'),
          ),
        ));
        return pdf.save();
      },
    );
  }

  /// Share invoice PDF via WhatsApp or other apps
  static Future<void> shareInvoice(String filePath, {String? phoneNumber}) async {
    await Printing.sharePdf(
      bytes: await File(filePath).readAsBytes(),
      filename: filePath.split('/').last,
    );
  }
}