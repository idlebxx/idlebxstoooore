import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/theme/app_colors.dart';
import '../../data/models/product.dart';
import '../../data/providers/repository_providers.dart';

class AddEditProductScreen extends ConsumerStatefulWidget {
  final String? productId;
  final String? prefilledBarcode;

  const AddEditProductScreen(
      {super.key, this.productId, this.prefilledBarcode});

  @override
  ConsumerState<AddEditProductScreen> createState() =>
      _AddEditProductScreenState();
}

class _AddEditProductScreenState extends ConsumerState<AddEditProductScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _barcodeCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  final _discountCtrl = TextEditingController();
  final _quantityCtrl = TextEditingController(text: '0');
  final _categoryCtrl = TextEditingController();
  String? _imageUrl;
  bool _saving = false;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    if (widget.prefilledBarcode != null) {
      _barcodeCtrl.text = widget.prefilledBarcode!;
    }
    if (widget.productId != null) {
      _loadProduct();
    }
  }

  Future<void> _loadProduct() async {
    final product =
        await ref.read(productRepositoryProvider).getById(widget.productId!);
    if (product != null && mounted && !_initialized) {
      _initialized = true;
      setState(() {
        _nameCtrl.text = product.name;
        _barcodeCtrl.text = product.barcode;
        _priceCtrl.text = product.price.toString();
        _discountCtrl.text = product.discountPrice?.toString() ?? '';
        _quantityCtrl.text = product.quantity.toString();
        _categoryCtrl.text = product.category ?? '';
        _imageUrl = product.imageUrl;
      });
    }
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final file = await picker.pickImage(source: ImageSource.gallery);
    if (file == null) return;
    try {
      final repo = ref.read(productRepositoryProvider);
      final url = await repo.uploadImage(file.path, file.name);
      setState(() => _imageUrl = url);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('فشل رفع الصورة: $e')));
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final repo = ref.read(productRepositoryProvider);
    final price = double.parse(_priceCtrl.text);
    final discount = _discountCtrl.text.isEmpty
        ? null
        : double.tryParse(_discountCtrl.text);
    final quantity = int.tryParse(_quantityCtrl.text) ?? 0;

    try {
      if (widget.productId == null) {
        final product = Product(
          id: '',
          tenantId: '',
          name: _nameCtrl.text,
          barcode: _barcodeCtrl.text,
          price: price,
          discountPrice: discount,
          quantity: quantity,
          imageUrl: _imageUrl,
          category: _categoryCtrl.text.isEmpty ? null : _categoryCtrl.text,
          createdAt: DateTime.now(),
        );
        await repo.create(product);
      } else {
        final existing = await repo.getById(widget.productId!);
        if (existing != null) {
          await repo.update(existing.copyWith(
            name: _nameCtrl.text,
            barcode: _barcodeCtrl.text,
            price: price,
            discountPrice: discount,
            quantity: quantity,
            imageUrl: _imageUrl,
            category: _categoryCtrl.text.isEmpty ? null : _categoryCtrl.text,
          ));
        }
      }
      if (mounted) context.pop();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('خطأ: $e')));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _barcodeCtrl.dispose();
    _priceCtrl.dispose();
    _discountCtrl.dispose();
    _quantityCtrl.dispose();
    _categoryCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.productId == null ? 'إضافة منتج' : 'تعديل منتج'),
        actions: [
          IconButton(
            icon: const Icon(Icons.check),
            onPressed: _saving ? null : _save,
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Image
            GestureDetector(
              onTap: _pickImage,
              child: Container(
                height: 180,
                decoration: BoxDecoration(
                  color: AppColors.blackLight,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.gold.withOpacity(0.3)),
                ),
                child: _imageUrl != null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: Image.network(_imageUrl!, fit: BoxFit.cover),
                      )
                    : const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.add_a_photo,
                                color: AppColors.gold, size: 40),
                            SizedBox(height: 8),
                            Text('اختر صورة للمنتج',
                                style: TextStyle(color: AppColors.gold)),
                          ],
                        ),
                      ),
              ),
            ),
            const SizedBox(height: 16),

            TextFormField(
              controller: _nameCtrl,
              decoration: const InputDecoration(
                labelText: 'اسم المنتج *',
                prefixIcon: Icon(Icons.label),
              ),
              validator: (v) =>
                  v == null || v.isEmpty ? 'اسم المنتج مطلوب' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _barcodeCtrl,
              decoration: const InputDecoration(
                labelText: 'الباركود (EAN-13/UPC) *',
                prefixIcon: Icon(Icons.qr_code),
              ),
              validator: (v) {
                if (v == null || v.isEmpty) return 'الباركود مطلوب';
                if (v.length < 8) return 'باركود غير صحيح';
                return null;
              },
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _priceCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'السعر *',
                      suffixText: 'ج',
                      prefixIcon: Icon(Icons.attach_money),
                    ),
                    validator: (v) {
                      if (v == null || v.isEmpty) return 'السعر مطلوب';
                      if (double.tryParse(v) == null) return 'رقم غير صحيح';
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _discountCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'سعر الخصم',
                      suffixText: 'ج',
                      prefixIcon: Icon(Icons.discount),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _quantityCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'الكمية',
                      prefixIcon: Icon(Icons.inventory),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _categoryCtrl,
                    decoration: const InputDecoration(
                      labelText: 'الفئة',
                      prefixIcon: Icon(Icons.category),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _saving ? null : _save,
              icon: _saving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.save),
              label: Text(widget.productId == null ? 'إضافة' : 'حفظ التعديلات'),
            ),
          ],
        ),
      ),
    );
  }
}