import 'package:hive_flutter/hive_flutter.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

import '../../core/constants/app_constants.dart';
import '../models/cart_item.dart';
import '../models/product.dart';

/// Offline storage using Hive + sync queue
class OfflineStorageService {
  static final OfflineStorageService _instance =
      OfflineStorageService._internal();
  factory OfflineStorageService() => _instance;
  OfflineStorageService._internal();

  late Box _productsBox;
  late Box _invoicesBox;
  late Box _debtsBox;
  late Box _pendingSyncBox;
  bool _initialized = false;

  Future<void> init() async {
    if (_initialized) return;
    await Hive.initFlutter();

    _productsBox = await Hive.openBox(AppConstants.hiveProductsBox);
    _invoicesBox = await Hive.openBox(AppConstants.hiveInvoicesBox);
    _debtsBox = await Hive.openBox(AppConstants.hiveDebtsBox);
    _pendingSyncBox = await Hive.openBox(AppConstants.hivePendingSyncBox);

    _initialized = true;
  }

  // Products
  Future<void> cacheProducts(List<Product> products) async {
    await _productsBox.clear();
    for (final p in products) {
      await _productsBox.put(p.id, p.toJson());
    }
  }

  List<Product> getCachedProducts() {
    return _productsBox.values
        .map((e) => Product.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  Product? getCachedProductByBarcode(String barcode) {
    for (final key in _productsBox.keys) {
      final data =
          Map<String, dynamic>.from(_productsBox.get(key));
      if (data['barcode'] == barcode) {
        return Product.fromJson(data);
      }
    }
    return null;
  }

  // Cart persistence
  Future<void> saveCart(Cart cart) async {
    await _productsBox.put('_cart', {
      'items': cart.items.map((i) => i.toJson()).toList(),
      'discount': cart.discount,
    });
  }

  Cart? getCart() {
    final data = _productsBox.get('_cart');
    if (data == null) return null;
    final map = Map<String, dynamic>.from(data);
    final items = (map['items'] as List? ?? [])
        .map((i) => CartItem.fromJson(Map<String, dynamic>.from(i)))
        .toList();
    return Cart(items: items, discount: (map['discount'] as num?)?.toDouble() ?? 0);
  }

  Future<void> clearCart() async {
    await _productsBox.delete('_cart');
  }

  // Pending sync queue
  Future<void> addPendingSync(String type, Map<String, dynamic> data) async {
    final id = DateTime.now().millisecondsSinceEpoch.toString();
    await _pendingSyncBox.put(id, {'type': type, 'data': data});
  }

  List<Map<String, dynamic>> getPendingSyncs() {
    return _pendingSyncBox.values
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
  }

  Future<void> clearPendingSync(String id) async {
    await _pendingSyncBox.delete(id);
  }

  bool get hasPendingSyncs => _pendingSyncBox.isNotEmpty;

  // Connectivity check
  Future<bool> isOnline() async {
    final result = await Connectivity().checkConnectivity();
    return !result.contains(ConnectivityResult.none);
  }

  Future<void> clearAll() async {
    await _productsBox.clear();
    await _invoicesBox.clear();
    await _debtsBox.clear();
    await _pendingSyncBox.clear();
  }
}