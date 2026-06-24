import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:intl/intl.dart';

import '../../core/theme/app_colors.dart';
import '../../data/models/debt.dart';
import '../../data/providers/repository_providers.dart';

final debtsProvider = FutureProvider<List<Debt>>((ref) async {
  return ref.read(debtRepositoryProvider).getAll();
});

class DebtsScreen extends ConsumerWidget {
  const DebtsScreen({super.key});

  Future<void> _sendWhatsApp(Debt debt) async {
    final phone = debt.customerPhone.replaceAll(RegExp(r'[^0-9+]'), '');
    final message = '''
*MOOHAMED Market - فاتورة دين*

العميل: ${debt.customerName}
المبلغ الأصلي: ${debt.amount.toStringAsFixed(2)} ج
المدفوع: ${debt.paidAmount.toStringAsFixed(2)} ج
المتبقي: ${debt.remainingAmount.toStringAsFixed(2)} ج

شكراً لتعاملكم معنا.
''';
    final url = 'https://wa.me/$phone?text=${Uri.encodeComponent(message)}';
    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    }
  }

  Future<void> _registerPayment(
      BuildContext context, WidgetRef ref, Debt debt) async {
    final controller = TextEditingController();
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.blackLight,
        title: const Text('تسجيل دفعة',
            style: TextStyle(color: AppColors.gold)),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
              labelText: 'قيمة الدفعة', suffixText: 'ج'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () async {
              final amount = double.tryParse(controller.text);
              if (amount != null && amount > 0) {
                await ref
                    .read(debtRepositoryProvider)
                    .registerPayment(debtId: debt.id, paymentAmount: amount);
                ref.invalidate(debtsProvider);
                if (ctx.mounted) Navigator.pop(ctx);
              }
            },
            child: const Text('تسجيل'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final debtsAsync = ref.watch(debtsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('الديون')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddDebtDialog(context, ref),
        icon: const Icon(Icons.add),
        label: const Text('دين جديد'),
      ),
      body: debtsAsync.when(
        data: (debts) {
          if (debts.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.account_balance_wallet,
                      size: 80, color: AppColors.white.withOpacity(0.3)),
                  const SizedBox(height: 16),
                  const Text('لا توجد ديون',
                      style: TextStyle(color: AppColors.white)),
                ],
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: debts.length,
            itemBuilder: (ctx, i) {
              final debt = debts[i];
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: debt.status == DebtStatus.paid
                                ? AppColors.success
                                : AppColors.warning,
                            child: Icon(
                              debt.status == DebtStatus.paid
                                  ? Icons.check
                                  : Icons.pending,
                              color: AppColors.white,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(debt.customerName,
                                    style: const TextStyle(
                                        color: AppColors.white,
                                        fontWeight: FontWeight.bold)),
                                Text(debt.customerPhone,
                                    style: TextStyle(
                                        color:
                                            AppColors.white.withOpacity(0.7),
                                        fontSize: 12)),
                              ],
                            ),
                          ),
                          Text(
                            '${debt.remainingAmount.toStringAsFixed(2)} ج',
                            style: const TextStyle(
                                color: AppColors.gold,
                                fontWeight: FontWeight.bold,
                                fontSize: 16),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      LinearProgressIndicator(
                        value: debt.progress,
                        backgroundColor: AppColors.black,
                        valueColor: const AlwaysStoppedAnimation(
                            AppColors.gold),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                              'المدفوع: ${debt.paidAmount.toStringAsFixed(2)} / ${debt.amount.toStringAsFixed(2)} ج',
                              style: TextStyle(
                                  color: AppColors.white.withOpacity(0.6),
                                  fontSize: 11)),
                          if (debt.dueDate != null)
                            Text(
                              'استحقاق: ${DateFormat('yyyy-MM-dd').format(debt.dueDate!)}',
                              style: TextStyle(
                                color: debt.isOverdue
                                    ? AppColors.error
                                    : AppColors.white.withOpacity(0.6),
                                fontSize: 11,
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          TextButton.icon(
                            onPressed: () => _sendWhatsApp(debt),
                            icon: const Icon(Icons.chat, size: 16),
                            label: const Text('واتساب'),
                          ),
                          if (debt.status != DebtStatus.paid)
                            TextButton.icon(
                              onPressed: () =>
                                  _registerPayment(context, ref, debt),
                              icon: const Icon(Icons.payment, size: 16),
                              label: const Text('تسجيل دفعة'),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('خطأ: $e')),
      ),
    );
  }

  void _showAddDebtDialog(BuildContext context, WidgetRef ref) {
    final nameCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    final amountCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.blackLight,
        title: const Text('دين جديد', style: TextStyle(color: AppColors.gold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(labelText: 'اسم العميل'),
            ),
            TextField(
              controller: phoneCtrl,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(labelText: 'رقم الهاتف'),
            ),
            TextField(
              controller: amountCtrl,
              keyboardType: TextInputType.number,
              decoration:
                  const InputDecoration(labelText: 'المبلغ', suffixText: 'ج'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () async {
              final name = nameCtrl.text;
              final phone = phoneCtrl.text;
              final amount = double.tryParse(amountCtrl.text);
              if (name.isEmpty || phone.isEmpty || amount == null) return;

              await ref.read(debtRepositoryProvider).create(Debt(
                    id: '',
                    tenantId: '',
                    customerName: name,
                    customerPhone: phone,
                    amount: amount,
                    remainingAmount: amount,
                    createdAt: DateTime.now(),
                  ));
              ref.invalidate(debtsProvider);
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('إضافة'),
          ),
        ],
      ),
    );
  }
}