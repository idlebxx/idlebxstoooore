import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pin_code_fields/pin_code_fields.dart';
import 'package:crypto/crypto.dart';
import 'dart:convert';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';

class DeveloperLoginScreen extends ConsumerStatefulWidget {
  const DeveloperLoginScreen({super.key});

  @override
  ConsumerState<DeveloperLoginScreen> createState() =>
      _DeveloperLoginScreenState();
}

class _DeveloperLoginScreenState extends ConsumerState<DeveloperLoginScreen> {
  final _pinCtrl = TextEditingController();
  String? _error;
  bool _verifying = false;

  String _hashPin(String pin) {
    final bytes = utf8.encode('${pin}_moohamed_market_salt_2026');
    return sha256.convert(bytes).toString();
  }

  Future<void> _verify() async {
    final pin = _pinCtrl.text;
    if (pin.length != AppConstants.pinLength) {
      setState(() => _error = 'PIN لازم يكون ${AppConstants.pinLength} أرقام');
      return;
    }

    setState(() {
      _verifying = true;
      _error = null;
    });

    await Future.delayed(const Duration(milliseconds: 500));

    // Default PIN check (غيّر الـ default قبل الـ release!)
    if (pin == AppConstants.defaultDeveloperPin) {
      if (mounted) context.go('/developer-dashboard');
    } else {
      setState(() {
        _error = 'PIN غلط';
        _verifying = false;
      });
    }
  }

  @override
  void dispose() {
    _pinCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('لوحة المطور')),
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.darkGradient),
        child: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: AppColors.goldGradient,
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.gold.withOpacity(0.4),
                          blurRadius: 30,
                          spreadRadius: 4,
                        ),
                      ],
                    ),
                    child: const Icon(Icons.admin_panel_settings,
                        size: 60, color: AppColors.black),
                  ),
                  const SizedBox(height: 24),
                  const Text('أدخل كود المطور',
                      style: TextStyle(
                          color: AppColors.gold,
                          fontSize: 22,
                          fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text(
                    '${AppConstants.pinLength} أرقام للوصول للوحة التحكم',
                    style: TextStyle(color: AppColors.white.withOpacity(0.7)),
                  ),
                  const SizedBox(height: 32),
                  PinCodeTextField(
                    appContext: context,
                    length: AppConstants.pinLength,
                    controller: _pinCtrl,
                    obscureText: true,
                    keyboardType: TextInputType.number,
                    animationType: AnimationType.fade,
                    pinTheme: PinTheme(
                      shape: PinCodeFieldShape.box,
                      borderRadius: BorderRadius.circular(12),
                      fieldHeight: 50,
                      fieldWidth: 45,
                      activeColor: AppColors.gold,
                      selectedColor: AppColors.electricBlue,
                      inactiveColor: AppColors.gold.withOpacity(0.3),
                      activeFillColor: AppColors.blackLight,
                      selectedFillColor: AppColors.blackLight,
                      inactiveFillColor: AppColors.blackLight,
                    ),
                    textStyle: const TextStyle(
                        color: AppColors.gold,
                        fontSize: 20,
                        fontWeight: FontWeight.bold),
                    onChanged: (_) {},
                    onCompleted: (_) => _verify(),
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 16),
                    Text(_error!,
                        style: const TextStyle(color: AppColors.error)),
                  ],
                  const SizedBox(height: 32),
                  ElevatedButton(
                    onPressed: _verifying ? null : _verify,
                    child: _verifying
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('دخول'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}