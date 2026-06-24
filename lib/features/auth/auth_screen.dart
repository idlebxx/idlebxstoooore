import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../data/providers/auth_provider.dart';

class AuthScreen extends ConsumerStatefulWidget {
  const AuthScreen({super.key});

  @override
  ConsumerState<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends ConsumerState<AuthScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  final _loginEmailCtrl = TextEditingController();
  final _loginPasswordCtrl = TextEditingController();

  final _registerStoreCtrl = TextEditingController();
  final _registerEmailCtrl = TextEditingController();
  final _registerPhoneCtrl = TextEditingController();
  final _registerPasswordCtrl = TextEditingController();
  final _registerConfirmCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _loginEmailCtrl.dispose();
    _loginPasswordCtrl.dispose();
    _registerStoreCtrl.dispose();
    _registerEmailCtrl.dispose();
    _registerPhoneCtrl.dispose();
    _registerPasswordCtrl.dispose();
    _registerConfirmCtrl.dispose();
    super.dispose();
  }

  Future<void> _openWhatsApp() async {
    final uri = Uri.parse(AppConstants.developerWhatsAppLink);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.darkGradient),
        child: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 40),
              _buildHeader(),
              const SizedBox(height: 32),

              // Animated tabs
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 24),
                decoration: BoxDecoration(
                  color: AppColors.blackLight,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.gold.withOpacity(0.3)),
                ),
                child: TabBar(
                  controller: _tabController,
                  indicator: BoxDecoration(
                    gradient: AppColors.goldGradient,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  indicatorSize: TabBarIndicatorSize.tab,
                  labelColor: AppColors.black,
                  unselectedLabelColor: AppColors.white,
                  labelStyle: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                  tabs: const [
                    Tab(text: 'تسجيل الدخول'),
                    Tab(text: 'إنشاء حساب'),
                  ],
                ),
              ),

              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _buildLoginTab(),
                    _buildRegisterTab(),
                  ],
                ),
              ),

              _buildWhatsAppButton(),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: AppColors.goldGradient,
            boxShadow: [
              BoxShadow(
                color: AppColors.gold.withOpacity(0.4),
                blurRadius: 24,
                spreadRadius: 4,
              ),
            ],
          ),
          child: const Icon(Icons.store_rounded,
              size: 48, color: AppColors.black),
        )
            .animate(onPlay: (c) => c.repeat(reverse: true))
            .scaleXY(
                begin: 1, end: 1.05, duration: 1.5.seconds),
        const SizedBox(height: 16),
        const Text(
          AppConstants.appName,
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: AppColors.gold,
          ),
        ),
        Text(
          'نظام كاشير احترافي للسوبرماركت',
          style: TextStyle(
            fontSize: 13,
            color: AppColors.white.withOpacity(0.7),
          ),
        ),
      ],
    );
  }

  Widget _buildLoginTab() {
    final state = ref.watch(loginControllerProvider);
    final controller = ref.read(loginControllerProvider.notifier);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: _loginEmailCtrl,
            keyboardType: TextInputType.emailAddress,
            onChanged: controller.setEmail,
            decoration: const InputDecoration(
              labelText: 'البريد الإلكتروني',
              prefixIcon: Icon(Icons.email_outlined),
            ),
          ).animate().fadeIn(duration: 300.ms).slideX(begin: -0.2, end: 0),
          const SizedBox(height: 16),
          TextField(
            controller: _loginPasswordCtrl,
            obscureText: true,
            onChanged: controller.setPassword,
            decoration: const InputDecoration(
              labelText: 'كلمة المرور',
              prefixIcon: Icon(Icons.lock_outline),
            ),
          ).animate().fadeIn(delay: 100.ms, duration: 300.ms).slideX(begin: -0.2, end: 0),

          if (state.error != null) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.error.withOpacity(0.15),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.error.withOpacity(0.5)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.error_outline, color: AppColors.error),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(state.error!,
                        style: const TextStyle(color: AppColors.error)),
                  ),
                ],
              ),
            ).animate().shake(),
          ],

          const SizedBox(height: 24),

          ElevatedButton(
            onPressed: state.isLoading
                ? null
                : () async {
                    HapticFeedback.lightImpact();
                    final ok = await controller.submit();
                    if (ok && mounted) {
                      final tenant =
                          await ref.read(currentTenantProvider.future);
                      if (!mounted) return;
                      if (tenant == null) {
                        context.go('/auth');
                      } else if (!tenant.isSubscriptionActive) {
                        context.go('/subscription-locked');
                      } else {
                        context.go('/home');
                      }
                    }
                  },
            child: state.isLoading
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation(AppColors.black),
                    ),
                  )
                : const Text('تسجيل الدخول'),
          )
              .animate(onPlay: (c) => c.repeat(reverse: true))
              .scaleXY(begin: 1, end: 1.02, duration: 1.2.seconds),

          const SizedBox(height: 12),

          TextButton(
            onPressed: () {
              // TODO: forgot password flow
            },
            child: const Text('نسيت كلمة المرور؟'),
          ),
        ],
      ),
    );
  }

  Widget _buildRegisterTab() {
    final state = ref.watch(registerControllerProvider);
    final controller = ref.read(registerControllerProvider.notifier);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: _registerStoreCtrl,
            onChanged: controller.setStoreName,
            decoration: const InputDecoration(
              labelText: 'اسم المحل',
              prefixIcon: Icon(Icons.store_outlined),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _registerEmailCtrl,
            keyboardType: TextInputType.emailAddress,
            onChanged: controller.setEmail,
            decoration: const InputDecoration(
              labelText: 'البريد الإلكتروني',
              prefixIcon: Icon(Icons.email_outlined),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _registerPhoneCtrl,
            keyboardType: TextInputType.phone,
            onChanged: controller.setPhone,
            decoration: const InputDecoration(
              labelText: 'رقم الهاتف (واتساب)',
              prefixIcon: Icon(Icons.phone_outlined),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _registerPasswordCtrl,
            obscureText: true,
            onChanged: controller.setPassword,
            decoration: const InputDecoration(
              labelText: 'كلمة المرور',
              prefixIcon: Icon(Icons.lock_outline),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _registerConfirmCtrl,
            obscureText: true,
            onChanged: controller.setConfirmPassword,
            decoration: const InputDecoration(
              labelText: 'تأكيد كلمة المرور',
              prefixIcon: Icon(Icons.lock_outline),
            ),
          ),
          const SizedBox(height: 16),

          if (state.error != null)
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.error.withOpacity(0.15),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.error.withOpacity(0.5)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.error_outline, color: AppColors.error),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(state.error!,
                        style: const TextStyle(color: AppColors.error)),
                  ),
                ],
              ),
            ).animate().shake(),

          const SizedBox(height: 16),

          ElevatedButton(
            onPressed: state.isLoading
                ? null
                : () async {
                    HapticFeedback.lightImpact();
                    final ok = await controller.submit();
                    if (ok && mounted) {
                      _showPostRegisterDialog();
                    }
                  },
            child: state.isLoading
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation(AppColors.black),
                    ),
                  )
                : const Text('إنشاء الحساب'),
          ),

          const SizedBox(height: 12),
          Text(
            'بعد التسجيل، تواصل مع المطور على واتساب للاشتراك',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.white.withOpacity(0.6),
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  void _showPostRegisterDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.blackLight,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: AppColors.gold.withOpacity(0.4)),
        ),
        title: const Row(
          children: [
            Icon(Icons.check_circle, color: AppColors.gold, size: 28),
            SizedBox(width: 8),
            Text('تم إنشاء الحساب!', style: TextStyle(color: AppColors.gold)),
          ],
        ),
        content: const Text(
          'حسابك اتعمل بنجاح. دلوقتي تواصل مع المطور على واتساب للاشتراك وتفعيل الحساب.\n\nسعر الاشتراك: 5 دولار شهرياً',
          style: TextStyle(color: AppColors.white, height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('لاحقاً'),
          ),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.pop(ctx);
              _openWhatsApp();
            },
            icon: const Icon(Icons.chat, size: 18),
            label: const Text('تواصل واتساب'),
          ),
        ],
      ),
    );
  }

  Widget _buildWhatsAppButton() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: OutlinedButton.icon(
        onPressed: _openWhatsApp,
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.success,
          side: BorderSide(color: AppColors.success.withOpacity(0.6)),
          padding: const EdgeInsets.symmetric(vertical: 14),
        ),
        icon: const Icon(Icons.support_agent),
        label: const Text('تواصل مع المطور'),
      ),
    );
  }
}