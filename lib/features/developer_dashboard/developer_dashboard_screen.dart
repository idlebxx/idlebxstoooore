import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../data/models/tenant.dart';
import '../../data/providers/repository_providers.dart';

final allTenantsProvider = FutureProvider<List<Tenant>>((ref) async {
  return ref.read(developerRepositoryProvider).getAllTenants();
});

final devStatsProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  return ref.read(developerRepositoryProvider).getStatistics();
});

class DeveloperDashboardScreen extends ConsumerWidget {
  const DeveloperDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tenantsAsync = ref.watch(allTenantsProvider);
    final statsAsync = ref.watch(devStatsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('لوحة تحكم المطور'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              ref.invalidate(allTenantsProvider);
              ref.invalidate(devStatsProvider);
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => context.go('/home'),
          ),
        ],
      ),
      body: Column(
        children: [
          // Stats cards
          SizedBox(
            height: 110,
            child: statsAsync.when(
              data: (stats) => ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.all(12),
                children: [
                  _StatCard(
                    title: 'نشط',
                    value: '${stats['active_count'] ?? 0}',
                    icon: Icons.check_circle,
                    color: AppColors.success,
                  ),
                  _StatCard(
                    title: 'موقوف',
                    value: '${stats['suspended_count'] ?? 0}',
                    icon: Icons.block,
                    color: AppColors.error,
                  ),
                  _StatCard(
                    title: 'إيرادات',
                    value:
                        '\$${(stats['active_count'] ?? 0) * AppConstants.monthlySubscriptionPrice.toInt()}',
                    icon: Icons.attach_money,
                    color: AppColors.gold,
                  ),
                  _StatCard(
                    title: 'فواتير',
                    value: '${stats['total_invoices'] ?? 0}',
                    icon: Icons.receipt_long,
                    color: AppColors.electricBlue,
                  ),
                ],
              ),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('خطأ: $e')),
            ),
          ),

          const Divider(height: 1),

          // Tenants list
          Expanded(
            child: tenantsAsync.when(
              data: (tenants) {
                if (tenants.isEmpty) {
                  return const Center(child: Text('لا توجد حسابات'));
                }
                return ListView.builder(
                  itemCount: tenants.length,
                  itemBuilder: (ctx, i) {
                    final t = tenants[i];
                    return _TenantCard(tenant: t);
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('خطأ: $e')),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;
  const _StatCard(
      {required this.title,
      required this.value,
      required this.icon,
      required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 130,
      margin: const EdgeInsets.symmetric(horizontal: 6),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.blackLight,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(icon, color: color, size: 20),
              Text(value,
                  style: TextStyle(
                      color: color, fontSize: 22, fontWeight: FontWeight.bold)),
            ],
          ),
          Text(title, style: TextStyle(color: AppColors.white.withOpacity(0.7))),
        ],
      ),
    );
  }
}

class _TenantCard extends ConsumerWidget {
  final Tenant tenant;
  const _TenantCard({required this.tenant});

  Color get _statusColor {
    switch (tenant.subscriptionStatus) {
      case SubscriptionStatus.active:
        return AppColors.success;
      case SubscriptionStatus.expired:
        return AppColors.error;
      case SubscriptionStatus.suspended:
        return AppColors.warning;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: _statusColor,
                  child: const Icon(Icons.store, color: AppColors.white),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(tenant.storeName,
                          style: const TextStyle(
                              color: AppColors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 16)),
                      Text(tenant.email,
                          style: TextStyle(
                              color: AppColors.white.withOpacity(0.6),
                              fontSize: 12)),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _statusColor.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: _statusColor),
                  ),
                  child: Text(tenant.subscriptionStatus.label,
                      style: TextStyle(
                          color: _statusColor,
                          fontSize: 11,
                          fontWeight: FontWeight.bold)),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: [
                ElevatedButton.icon(
                  onPressed: () async {
                    await ref
                        .read(developerRepositoryProvider)
                        .activateSubscription(tenant.id);
                    ref.invalidate(allTenantsProvider);
                    ref.invalidate(devStatsProvider);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.success,
                    foregroundColor: AppColors.white,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 8),
                  ),
                  icon: const Icon(Icons.check, size: 16),
                  label: const Text('تفعيل شهر'),
                ),
                ElevatedButton.icon(
                  onPressed: () async {
                    await ref
                        .read(developerRepositoryProvider)
                        .suspendTenant(tenant.id);
                    ref.invalidate(allTenantsProvider);
                    ref.invalidate(devStatsProvider);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.warning,
                    foregroundColor: AppColors.black,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 8),
                  ),
                  icon: const Icon(Icons.block, size: 16),
                  label: const Text('إيقاف'),
                ),
                OutlinedButton.icon(
                  onPressed: () => _confirmDelete(context, ref),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.error,
                    side: const BorderSide(color: AppColors.error),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 8),
                  ),
                  icon: const Icon(Icons.delete, size: 16),
                  label: const Text('حذف'),
                ),
              ],
            ),
          ],
        ),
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
        content: Text(
            'حذف ${tenant.storeName} وكل بياناته (منتجات، فواتير، ديون)؟',
            style: const TextStyle(color: AppColors.white)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () async {
              await ref
                  .read(developerRepositoryProvider)
                  .deleteTenant(tenant.id);
              ref.invalidate(allTenantsProvider);
              ref.invalidate(devStatsProvider);
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('احذف'),
          ),
        ],
      ),
    );
  }
}