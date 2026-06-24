import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../data/providers/auth_provider.dart';
import '../../data/providers/repository_providers.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tenantAsync = ref.watch(currentTenantProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('الإعدادات'),
        actions: [
          IconButton(
            tooltip: 'لوحة المطور',
            icon: const Icon(Icons.developer_mode),
            onPressed: () => context.push('/developer-login'),
          ),
        ],
      ),
      body: tenantAsync.when(
        data: (tenant) {
          if (tenant == null) return const SizedBox.shrink();
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Store info card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('معلومات المحل',
                          style: TextStyle(
                              color: AppColors.gold,
                              fontWeight: FontWeight.bold,
                              fontSize: 16)),
                      const SizedBox(height: 12),
                      _infoRow('اسم المحل', tenant.storeName),
                      _infoRow('البريد', tenant.email),
                      _infoRow('الهاتف', tenant.phone),
                      const Divider(),
                      _infoRow('حالة الاشتراك',
                          tenant.subscriptionStatus.label,
                          valueColor: tenant.isSubscriptionActive
                              ? AppColors.success
                              : AppColors.error),
                      if (tenant.subscriptionEndDate != null)
                        _infoRow(
                          'ينتهي في',
                          DateFormat('yyyy-MM-dd')
                              .format(tenant.subscriptionEndDate!),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: () async {
                  await ref.read(authRepositoryProvider).logout();
                  if (context.mounted) context.go('/auth');
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.error,
                  foregroundColor: AppColors.white,
                ),
                icon: const Icon(Icons.logout),
                label: const Text('تسجيل الخروج'),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: () => _confirmDelete(context, ref),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.error,
                  side: const BorderSide(color: AppColors.error),
                ),
                icon: const Icon(Icons.delete_forever),
                label: const Text('حذف الحساب نهائياً'),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('خطأ: $e')),
      ),
    );
  }

  Widget _infoRow(String label, String value, {Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: AppColors.white.withOpacity(0.7))),
          Text(value,
              style: TextStyle(
                  color: valueColor ?? AppColors.white,
                  fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.blackLight,
        title: const Text('تأكيد الحذف',
            style: TextStyle(color: AppColors.error)),
        content: const Text(
          'هل أنت متأكد؟ ده هيحذف حسابك وكل بياناتك (منتجات، فواتير، ديون).\n\nمفيش تراجع!',
          style: TextStyle(color: AppColors.white),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () async {
              try {
                await ref.read(authRepositoryProvider).deleteAccount();
                if (ctx.mounted) Navigator.pop(ctx);
                if (context.mounted) context.go('/auth');
              } catch (e) {
                if (ctx.mounted) {
                  ScaffoldMessenger.of(ctx).showSnackBar(
                      SnackBar(content: Text('خطأ: $e')));
                }
              }
            },
            child: const Text('احذف'),
          ),
        ],
      ),
    );
  }
}

