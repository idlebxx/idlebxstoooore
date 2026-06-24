import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../data/models/product.dart';
import '../../data/providers/repository_providers.dart';

final productsStreamProvider = StreamProvider<List<Product>>((ref) {
  return ref.watch(productRepositoryProvider).watchAll();
});

class ProductsScreen extends ConsumerStatefulWidget {
  const ProductsScreen({super.key});

  @override
  ConsumerState<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends ConsumerState<ProductsScreen> {
  final _searchCtrl = TextEditingController();
  String _searchQuery = '';
  bool _gridView = true;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final productsAsync = ref.watch(productsStreamProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('المنتجات'),
        actions: [
          IconButton(
            icon: Icon(_gridView ? Icons.list : Icons.grid_view),
            onPressed: () => setState(() => _gridView = !_gridView),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/products/add'),
        icon: const Icon(Icons.add),
        label: const Text('إضافة'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchCtrl,
              onChanged: (v) => setState(() => _searchQuery = v.toLowerCase()),
              decoration: InputDecoration(
                hintText: 'ابحث بالاسم أو الباركود...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchCtrl.clear();
                          setState(() => _searchQuery = '');
                        },
                      )
                    : null,
              ),
            ),
          ),
          Expanded(
            child: productsAsync.when(
              data: (products) {
                final filtered = _searchQuery.isEmpty
                    ? products
                    : products
                        .where((p) =>
                            p.name.toLowerCase().contains(_searchQuery) ||
                            p.barcode.contains(_searchQuery))
                        .toList();

                if (filtered.isEmpty) {
                  return const Center(
                    child: Text('لا توجد منتجات',
                        style: TextStyle(color: AppColors.white)),
                  );
                }

                return _gridView
                    ? _buildGrid(filtered)
                    : _buildList(filtered);
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('خطأ: $e')),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGrid(List<Product> products) {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.75,
      ),
      itemCount: products.length,
      itemBuilder: (ctx, i) => _ProductCard(product: products[i]),
    );
  }

  Widget _buildList(List<Product> products) {
    return ListView.builder(
      itemCount: products.length,
      itemBuilder: (ctx, i) {
        final p = products[i];
        return ListTile(
          leading: const CircleAvatar(
              backgroundColor: AppColors.gold,
              child: Icon(Icons.inventory_2, color: AppColors.black)),
          title: Text(p.name,
              style: const TextStyle(color: AppColors.white)),
          subtitle: Text(
              'الباركود: ${p.barcode} • الكمية: ${p.quantity}',
              style: TextStyle(color: AppColors.white.withOpacity(0.7))),
          trailing: Text('${p.effectivePrice.toStringAsFixed(2)} ج',
              style: const TextStyle(
                  color: AppColors.gold, fontWeight: FontWeight.bold)),
          onTap: () => context.push('/products/edit/${p.id}'),
        );
      },
    );
  }
}

class _ProductCard extends StatelessWidget {
  final Product product;
  const _ProductCard({required this.product});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: () => context.push('/products/edit/${product.id}'),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: AppColors.black,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: product.imageUrl != null
                      ? Image.network(product.imageUrl!, fit: BoxFit.cover)
                      : const Icon(Icons.inventory_2,
                          size: 50, color: AppColors.gold),
                ),
              ),
              const SizedBox(height: 8),
              Text(product.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      color: AppColors.white, fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text('${product.effectivePrice.toStringAsFixed(2)} ج',
                  style: const TextStyle(
                      color: AppColors.gold, fontWeight: FontWeight.bold)),
              if (product.hasDiscount)
                Text('${product.price.toStringAsFixed(2)} ج',
                    style: const TextStyle(
                      color: AppColors.error,
                      decoration: TextDecoration.lineThrough,
                      fontSize: 11,
                    )),
              Text('الكمية: ${product.quantity}',
                  style: TextStyle(
                      color: AppColors.white.withOpacity(0.6),
                      fontSize: 11)),
            ],
          ),
        ),
      ),
    );
  }
}