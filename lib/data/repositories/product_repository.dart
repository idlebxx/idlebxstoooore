import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/product.dart';

/// Product repository - معزول لكل tenant عبر RLS
class ProductRepository {
  final SupabaseClient _client;
  final String _tenantId;

  ProductRepository(this._client, this._tenantId);

  Future<List<Product>> getAll({String? search}) async {
    var query = _client
        .from('products')
        .select()
        .eq('tenant_id', _tenantId)
        .order('created_at', ascending: false);

    if (search != null && search.isNotEmpty) {
      query = _client
          .from('products')
          .select()
          .eq('tenant_id', _tenantId)
          .or('name.ilike.%$search%,barcode.ilike.%$search%,category.ilike.%$search%')
          .order('created_at', ascending: false);
    }

    final response = await query;
    return (response as List)
        .map((json) => Product.fromJson(json))
        .toList();
  }

  Future<Product?> getByBarcode(String barcode) async {
    final response = await _client
        .from('products')
        .select()
        .eq('tenant_id', _tenantId)
        .eq('barcode', barcode)
        .maybeSingle();

    if (response == null) return null;
    return Product.fromJson(response);
  }

  Future<Product?> getById(String id) async {
    final response = await _client
        .from('products')
        .select()
        .eq('id', id)
        .maybeSingle();

    if (response == null) return null;
    return Product.fromJson(response);
  }

  Future<Product> create(Product product) async {
    final response = await _client
        .from('products')
        .insert(product.toJson())
        .select()
        .single();

    return Product.fromJson(response);
  }

  Future<Product> update(Product product) async {
    final response = await _client
        .from('products')
        .update(product.toJson())
        .eq('id', product.id)
        .select()
        .single();

    return Product.fromJson(response);
  }

  Future<void> delete(String id) async {
    await _client.from('products').delete().eq('id', id);
  }

  Future<void> updateQuantity(String id, int newQuantity) async {
    await _client
        .from('products')
        .update({'quantity': newQuantity})
        .eq('id', id);
  }

  Future<String> uploadImage(String filePath, String fileName) async {
    await _client.storage
        .from('product-images')
        .upload('$_tenantId/$fileName', File(filePath));

    return _client.storage
        .from('product-images')
        .getPublicUrl('$_tenantId/$fileName');
  }

  /// Real-time stream لتحديث المنتجات
  Stream<List<Product>> watchAll() {
    return _client
        .from('products')
        .stream(primaryKey: ['id'])
        .eq('tenant_id', _tenantId)
        .order('created_at', ascending: false)
        .map((rows) => rows.map(Product.fromJson).toList());
  }
}