import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../data/providers/auth_provider.dart';

class SubscriptionLockedScreen extends ConsumerWidget {
  const SubscriptionLockedScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tenantAsync = ref.watch(currentTenantProvider);

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppColors.error.withOpacity(0.85),
              AppColors.black,
            ],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.white.withOpacity(0.15),
                  ),
                  child: const Icon(
                    Icons.lock_outline_rounded,
                    size: 80,
                    color: AppColors.white,
                  ),
                )
                    .animate(onPlay: (c) => c.repeat(reverse: true))
                    .scaleXY(begin: 1, end: 1.08, duration: 1.5.seconds),
                const SizedBox(height: 32),
                const Text(
                  'اشتراكك منتهي أو موقوف',
                  style: TextStyle(
                    color: AppColors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ).animate().fadeIn(duration: 600.ms),
                const SizedBox(height: 16),
                Text(
                  'جدد اشتراكك دلوقتي للاستمرار في استخدام التطبيق',
                  style: TextStyle(
                    color: AppColors.white.withOpacity(0.9),
                    fontSize: 16,
                  ),
                  textAlign: TextAlign.center,
                ).animate().fadeIn(delay: 200.ms, duration: 600.ms),

                const SizedBox(height: 32),

                tenantAsync.when(
                  data: (tenant) => _buildStatusCard(tenant),
                  loading: () => const CircularProgressIndicator(),
                  error: (e, _) => Text('خطأ: $e',
                      style: const TextStyle(color: AppColors.white)),
                ),

                const SizedBox(height: 32),

                ElevatedButton.icon(
                  onPressed: () async {
                    final uri =
                        Uri.parse(AppConstants.developerWhatsAppLink);
                    if (await canLaunchUrl(uri)) {
                      await launchUrl(uri,
                          mode: LaunchMode.externalApplication);
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.success,
                    foregroundColor: AppColors.white,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 32, vertical: 16),
                  ),
                  icon: const Icon(Icons.chat),
                  label: const Text('تواصل واتساب للتجديد'),
                ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.3, end: 0),

                const SizedBox(height: 16),

                OutlinedButton.icon(
                  onPressed: () async {
                    await ref.read(authStateProvider.notifier);
                    await ref.read(currentTenantProvider.notifier).refresh();
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.white,
                    side: const BorderSide(color: AppColors.white),
                  ),
                  icon: const Icon(Icons.refresh),
                  label: const Text('تحديث الحالة'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatusCard(tenant) {
    if (tenant == null) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.black.withOpacity(0.4),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.white.withOpacity(0.2)),
      ),
      child: Column(
        children: [
          Text('حالة الاشتراك: ${tenant.subscriptionStatus.label}',
              style: const TextStyle(color: AppColors.white, fontSize: 16)),
          if (tenant.subscriptionEndDate != null) ...[
            const SizedBox(height: 8),
            Text(
              'ينتهي في: ${tenant.subscriptionEndDate!.toLocal()}'.substring(0, 16),
              style: TextStyle(color: AppColors.white.withOpacity(0.8)),
            ),
          ],
        ],
      ),
    );
  }
}