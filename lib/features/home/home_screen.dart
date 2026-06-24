import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../data/models/cart_item.dart';
import '../../data/providers/auth_provider.dart';
import '../../data/providers/cart_provider.dart';
import '../../data/providers/repository_providers.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final _mobileScannerController = MobileScannerController(
    formats: const [
      BarcodeFormat.ean13,
      BarcodeFormat.ean8,
      BarcodeFormat.upcA,
      BarcodeFormat.code128,
      BarcodeFormat.qrCode,
    ],
    detectionSpeed: DetectionSpeed.noDuplicates,
  );

  bool _isProcessingBarcode = false;

  Future<void> _onBarcodeDetected(String barcode) async {
    if (_isProcessingBarcode) return;
    setState(() => _isProcessingBarcode = true);

    HapticFeedback.lightImpact();

    final productRepo = ref.read(productRepositoryProvider);
    final product = await productRepo.getByBarcode(barcode);

    if (!mounted) return;

    if (product == null) {
      _showProductNotFoundDialog(barcode);
    } else if (product.isOutOfStock) {
      _showSnack('المنتج خلص من المخزن', isError: true);
    } else {
      ref.read(cartControllerProvider.notifier).addProduct(product);
      _showSnack('تم إضافة ${product.name}');
    }

    await Future.delayed(const Duration(milliseconds: 1500));
    if (mounted) setState(() => _isProcessingBarcode = false);
  }

  void _showProductNotFoundDialog(String barcode) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.blackLight,
        title: const Text('منتج مش موجود',
            style: TextStyle(color: AppColors.gold)),
        content: Text(
          'الباركود $barcode مش موجود في المخزن.\n\nعايز تضيفه؟',
          style: const TextStyle(color: AppColors.white),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              context.push('/products/add?barcode=$barcode');
            },
            child: const Text('إضافة منتج'),
          ),
        ],
      ),
    );
  }

  void _showSnack(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? AppColors.error : AppColors.blackLight,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  void dispose() {
    _mobileScannerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cart = ref.watch(cartControllerProvider);
    final tenantAsync = ref.watch(currentTenantProvider);

    return Scaffold(
      appBar: AppBar(
        title: tenantAsync.maybeWhen(
          data: (t) => Text(t?.storeName ?? AppConstants.appNamePlaceholder),
          orElse: () => const Text(AppConstants.appNamePlaceholder),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.inventory_2_outlined),
            tooltip: 'المنتجات',
            onPressed: () => context.push('/products'),
          ),
          IconButton(
            icon: const Icon(Icons.receipt_long_outlined),
            tooltip: 'الفواتير',
            onPressed: () => context.push('/invoices'),
          ),
          IconButton(
            icon: const Icon(Icons.account_balance_wallet_outlined),
            tooltip: 'الديون',
            onPressed: () => context.push('/debts'),
          ),
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            tooltip: 'الإعدادات',
            onPressed: () => context.push('/settings'),
          ),
        ],
      ),
      body: Column(
        children: [
          // Barcode scanner
          SizedBox(
            height: 240,
            child: Stack(
              children: [
                MobileScanner(
                  controller: _mobileScannerController,
                  onDetect: (capture) {
                    final barcode = capture.barcodes.first;
                    if (barcode.rawValue != null) {
                      _onBarcodeDetected(barcode.rawValue!);
                    }
                  },
                ),
                // Scanner overlay
                Center(
                  child: Container(
                    width: 240,
                    height: 120,
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: _isProcessingBarcode
                            ? AppColors.gold
                            : AppColors.electricBlue,
                        width: 3,
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                Positioned(
                  bottom: 8,
                  right: 8,
                  child: FloatingActionButton.small(
                    heroTag: 'torch',
                    onPressed: () => _mobileScannerController.toggleTorch(),
                    child: const Icon(Icons.flashlight_on),
                  ),
                ),
                Positioned(
                  bottom: 8,
                  left: 8,
                  child: FloatingActionButton.small(
                    heroTag: 'manual',
                    backgroundColor: AppColors.electricBlue,
                    onPressed: () => context.push('/products?search=true'),
                    child: const Icon(Icons.keyboard, color: AppColors.black),
                  ),
                ),
              ],
            ),
          ),

          // Cart section
          Expanded(
            child: Container(
              decoration: const BoxDecoration(
                color: AppColors.blackLight,
                borderRadius:
                    BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: Column(
                children: [
                  _buildSummary(cart),
                  Expanded(child: _buildCartList(cart)),
                  if (cart.items.isNotEmpty) _buildCheckoutButton(cart),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummary(Cart cart) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: AppColors.goldGradient,
        borderRadius:
            const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _SummaryItem(
              label: 'المنتجات', value: '${cart.totalItems}', icon: Icons.shopping_cart),
          _SummaryItem(
              label: 'الإجمالي',
              value: '${cart.subtotal.toStringAsFixed(2)} ج',
              icon: Icons.payments),
          _SummaryItem(
              label: 'الخصم',
              value: '${cart.discount.toStringAsFixed(2)} ج',
              icon: Icons.discount),
          _SummaryItem(
              label: 'الصافي',
              value: '${cart.total.toStringAsFixed(2)} ج',
              icon: Icons.calculate),
        ],
      ),
    );
  }

  Widget _buildCartList(Cart cart) {
    if (cart.items.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.shopping_cart_outlined,
                size: 80, color: AppColors.white.withOpacity(0.3)),
            const SizedBox(height: 16),
            Text(
              'امسح باركود أو أضف منتج يدوياً',
              style: TextStyle(color: AppColors.white.withOpacity(0.5)),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      itemCount: cart.items.length,
      itemBuilder: (context, index) {
        final item = cart.items[index];
        return _CartItemTile(
          item: item,
          onIncrement: () => ref
              .read(cartControllerProvider.notifier)
              .increment(item.productId),
          onDecrement: () => ref
              .read(cartControllerProvider.notifier)
              .decrement(item.productId),
          onRemove: () => ref
              .read(cartControllerProvider.notifier)
              .removeItem(item.productId),
        ).animate().fadeIn().slideX(begin: -0.2, end: 0);
      },
    );
  }

  Widget _buildCheckoutButton(Cart cart) {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Expanded(
            child: ElevatedButton.icon(
              onPressed: () {
                // discount dialog
                showDialog(
                  context: context,
                  builder: (ctx) {
                    final ctrl = TextEditingController();
                    return AlertDialog(
                      backgroundColor: AppColors.blackLight,
                      title: const Text('إضافة خصم',
                          style: TextStyle(color: AppColors.gold)),
                      content: TextField(
                        controller: ctrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                            labelText: 'قيمة الخصم',
                            suffixText: 'ج'),
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(ctx),
                          child: const Text('إلغاء'),
                        ),
                        ElevatedButton(
                          onPressed: () {
                            final v = double.tryParse(ctrl.text) ?? 0;
                            ref
                                .read(cartControllerProvider.notifier)
                                .applyDiscount(v);
                            Navigator.pop(ctx);
                          },
                          child: const Text('تطبيق'),
                        ),
                      ],
                    );
                  },
                );
              },
              style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.blackLighter),
              icon: const Icon(Icons.discount),
              label: const Text('خصم'),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 2,
            child: ElevatedButton.icon(
              onPressed: () => context.push('/checkout'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.success,
                foregroundColor: AppColors.white,
              ),
              icon: const Icon(Icons.check_circle),
              label: const Text('إنهاء الفاتورة'),
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryItem extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  const _SummaryItem(
      {required this.label, required this.value, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: AppColors.black, size: 20),
        const SizedBox(height: 4),
        Text(value,
            style: const TextStyle(
                color: AppColors.black,
                fontWeight: FontWeight.bold,
                fontSize: 14)),
        Text(label,
            style: const TextStyle(color: AppColors.black, fontSize: 11)),
      ],
    );
  }
}

class _CartItemTile extends StatelessWidget {
  final CartItem item;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;
  final VoidCallback onRemove;

  const _CartItemTile({
    required this.item,
    required this.onIncrement,
    required this.onDecrement,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: Key(item.productId),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onRemove(),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        color: AppColors.error,
        child: const Icon(Icons.delete, color: AppColors.white),
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: AppColors.black,
                borderRadius: BorderRadius.circular(8),
              ),
              child: item.imageUrl != null
                  ? Image.network(item.imageUrl!, fit: BoxFit.cover)
                  : const Icon(Icons.inventory_2, color: AppColors.gold),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.name,
                      style: const TextStyle(
                          color: AppColors.white, fontWeight: FontWeight.bold)),
                  Text('${item.unitPrice.toStringAsFixed(2)} ج × ${item.quantity}',
                      style: TextStyle(
                          color: AppColors.white.withOpacity(0.7),
                          fontSize: 12)),
                ],
              ),
            ),
            IconButton(
              icon: const Icon(Icons.remove_circle, color: AppColors.error),
              onPressed: onDecrement,
            ),
            Text('${item.quantity}',
                style: const TextStyle(
                    color: AppColors.gold,
                    fontSize: 18,
                    fontWeight: FontWeight.bold)),
            IconButton(
              icon: const Icon(Icons.add_circle, color: AppColors.success),
              onPressed: onIncrement,
            ),
            Text('${item.total.toStringAsFixed(2)} ج',
                style: const TextStyle(
                    color: AppColors.gold, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}

