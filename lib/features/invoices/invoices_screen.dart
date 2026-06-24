import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/theme/app_colors.dart';
import '../../data/models/invoice.dart';
import '../../data/providers/repository_providers.dart';

final invoicesProvider = FutureProvider<List<Invoice>>((ref) async {
  return ref.read(invoiceRepositoryProvider).getAll();
});

class InvoicesScreen extends ConsumerWidget {
  const InvoicesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final invoicesAsync = ref.watch(invoicesProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('الفواتير')),
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(invoicesProvider),
        child: invoicesAsync.when(
          data: (invoices) {
            if (invoices.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.receipt_long,
                        size: 80, color: AppColors.white.withOpacity(0.3)),
                    const SizedBox(height: 16),
                    const Text('لا توجد فواتير بعد',
                        style: TextStyle(color: AppColors.white)),
                  ],
                ),
              );
            }
            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: invoices.length,
              itemBuilder: (ctx, i) {
                final invoice = invoices[i];
                return Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: invoice.status == InvoiceStatus.paid
                          ? AppColors.success
                          : AppColors.warning,
                      child: Icon(
                        invoice.status == InvoiceStatus.paid
                            ? Icons.check
                            : Icons.pending,
                        color: AppColors.white,
                      ),
                    ),
                    title: Text('فاتورة ${invoice.invoiceNumber}',
                        style: const TextStyle(color: AppColors.white)),
                    subtitle: Text(
                      DateFormat('yyyy-MM-dd HH:mm')
                          .format(invoice.createdAt),
                      style: TextStyle(
                          color: AppColors.white.withOpacity(0.7)),
                    ),
                    trailing: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          '${invoice.finalTotal.toStringAsFixed(2)} ج',
                          style: const TextStyle(
                              color: AppColors.gold,
                              fontWeight: FontWeight.bold),
                        ),
                        Text('${invoice.totalItems} منتج',
                            style: TextStyle(
                                color: AppColors.white.withOpacity(0.6),
                                fontSize: 11)),
                      ],
                    ),
                    onTap: () => _showInvoiceOptions(context, ref, invoice),
                  ),
                );
              },
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('خطأ: $e')),
        ),
      ),
    );
  }

  void _showInvoiceOptions(
      BuildContext context, WidgetRef ref, Invoice invoice) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.blackLight,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('فاتورة ${invoice.invoiceNumber}',
                style: const TextStyle(
                    color: AppColors.gold,
                    fontSize: 18,
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(Icons.picture_as_pdf,
                  color: AppColors.gold),
              title: const Text('تصدير PDF',
                  style: TextStyle(color: AppColors.white)),
              onTap: () async {
                Navigator.pop(ctx);
                final tenant =
                    await ref.read(currentTenantProvider.future);
                if (tenant != null) {
                  // generate & share
                }
              },
            ),
            ListTile(
              leading: const Icon(Icons.share, color: AppColors.electricBlue),
              title: const Text('مشاركة عبر واتساب',
                  style: TextStyle(color: AppColors.white)),
              onTap: () {
                Navigator.pop(ctx);
              },
            ),
            ListTile(
              leading: const Icon(Icons.print, color: AppColors.success),
              title: const Text('طباعة',
                  style: TextStyle(color: AppColors.white)),
              onTap: () {
                Navigator.pop(ctx);
              },
            ),
          ],
        ),
      ),
    );
  }
}