import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/constants/app_constants.dart';
import '../../core/services/pdf_service.dart';
import '../../core/theme/app_colors.dart';
import '../../data/models/invoice.dart';
import '../../data/providers/auth_provider.dart';
import '../../data/providers/cart_provider.dart';
import '../../data/providers/repository_providers.dart';
import '../../data/models/cart_item.dart';

class CheckoutScreen extends ConsumerStatefulWidget {
  const CheckoutScreen({super.key});

  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {
  final _customerNameCtrl = TextEditingController();
  final _customerPhoneCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  InvoiceStatus _status = InvoiceStatus.paid;
  String _paymentMethod = 'نقدي';
  bool _processing = false;

  Future<void> _completeCheckout() async {
    final cart = ref.read(cartControllerProvider);
    if (cart.items.isEmpty) return;

    setState(() => _processing = true);

    try {
      final tenant = await ref.read(currentTenantProvider.future);
      if (tenant == null) throw Exception('Tenant not loaded');

      final invoiceRepo = ref.read(invoiceRepositoryProvider);

      final items = cart.items
          .map((c) => InvoiceItem(
                id: '',
                invoiceId: '',
                productId: c.productId,
                productName: c.name,
                productBarcode: c.barcode,
                quantity: c.quantity,
                price: c.unitPrice,
                total: c.total,
              ))
          .toList();

      final invoice = await invoiceRepo.createInvoice(
        items: items,
        total: cart.subtotal,
        discount: cart.discount,
        customerName: _customerNameCtrl.text.isEmpty
            ? null
            : _customerNameCtrl.text,
        customerPhone: _customerPhoneCtrl.text.isEmpty
            ? null
            : _customerPhoneCtrl.text,
        paymentMethod: _paymentMethod,
        notes: _notesCtrl.text.isEmpty ? null : _notesCtrl.text,
        status: _status,
      );

      // Generate PDF
      final pdfPath = await PdfService.generateInvoicePdf(
        invoice: invoice,
        tenant: tenant,
      );

      ref.read(cartControllerProvider.notifier).clear();

      if (mounted) {
        _showSuccessDialog(invoice, pdfPath);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('خطأ: $e')));
    } finally {
      if (mounted) setState(() => _processing = false);
    }
  }

  void _showSuccessDialog(Invoice invoice, String pdfPath) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.blackLight,
        title: const Row(
          children: [
            Icon(Icons.check_circle, color: AppColors.success, size: 28),
            SizedBox(width: 8),
            Text('تم إنهاء الفاتورة!',
                style: TextStyle(color: AppColors.gold)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('رقم الفاتورة: ${invoice.invoiceNumber}',
                style: const TextStyle(color: AppColors.white)),
            Text('الإجمالي: ${invoice.finalTotal.toStringAsFixed(2)} ج',
                style: const TextStyle(
                    color: AppColors.gold,
                    fontWeight: FontWeight.bold,
                    fontSize: 18)),
          ],
        ),
        actions: [
          TextButton.icon(
            onPressed: () async {
              Navigator.pop(ctx);
              await PdfService.shareInvoice(pdfPath);
            },
            icon: const Icon(Icons.share),
            label: const Text('مشاركة'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              context.go('/home');
            },
            child: const Text('العودة'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _customerNameCtrl.dispose();
    _customerPhoneCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cart = ref.watch(cartControllerProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('إنهاء الفاتورة')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Summary card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: AppColors.goldGradient,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  _summaryRow('عدد المنتجات', '${cart.totalItems}'),
                  const Divider(color: AppColors.black),
                  _summaryRow('الإجمالي', '${cart.subtotal.toStringAsFixed(2)} ج'),
                  if (cart.discount > 0) ...[
                    const Divider(color: AppColors.black),
                    _summaryRow('الخصم', '-${cart.discount.toStringAsFixed(2)} ج'),
                  ],
                  const Divider(color: AppColors.black, thickness: 2),
                  _summaryRow('الصافي',
                      '${cart.total.toStringAsFixed(2)} ج',
                      bold: true),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Customer info
            TextField(
              controller: _customerNameCtrl,
              decoration: const InputDecoration(
                labelText: 'اسم العميل (اختياري)',
                prefixIcon: Icon(Icons.person),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _customerPhoneCtrl,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'رقم الهاتف (اختياري)',
                prefixIcon: Icon(Icons.phone),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _notesCtrl,
              decoration: const InputDecoration(
                labelText: 'ملاحظات (اختياري)',
                prefixIcon: Icon(Icons.note),
              ),
            ),
            const SizedBox(height: 16),

            // Payment method
            DropdownButtonFormField<String>(
              initialValue: _paymentMethod,
              decoration: const InputDecoration(
                labelText: 'طريقة الدفع',
                prefixIcon: Icon(Icons.payment),
              ),
              items: const [
                DropdownMenuItem(value: 'نقدي', child: Text('نقدي')),
                DropdownMenuItem(value: 'فيزا', child: Text('فيزا')),
                DropdownMenuItem(value: 'آجل', child: Text('آجل')),
              ],
              onChanged: (v) {
                setState(() {
                  _paymentMethod = v!;
                  _status = v == 'آجل' ? InvoiceStatus.unpaid : InvoiceStatus.paid;
                });
              },
            ),
            const SizedBox(height: 24),

            ElevatedButton.icon(
              onPressed: _processing || cart.items.isEmpty
                  ? null
                  : _completeCheckout,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.success,
                foregroundColor: AppColors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              icon: _processing
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: AppColors.white))
                  : const Icon(Icons.check_circle),
              label: const Text('تأكيد وإنهاء الفاتورة',
                  style: TextStyle(fontSize: 16)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _summaryRow(String label, String value, {bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: TextStyle(
                  color: AppColors.black,
                  fontWeight: bold ? FontWeight.bold : FontWeight.normal)),
          Text(value,
              style: TextStyle(
                  color: AppColors.black,
                  fontWeight: bold ? FontWeight.bold : FontWeight.normal,
                  fontSize: bold ? 18 : 14)),
        ],
      ),
    );
  }
}