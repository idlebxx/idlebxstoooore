import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/cart_item.dart';
import '../models/product.dart';

/// Cart provider (active invoice in progress)
class CartController extends StateNotifier<Cart> {
  CartController() : super(const Cart());

  void addProduct(Product product, {int quantity = 1}) {
    final item = CartItem(
      productId: product.id,
      name: product.name,
      barcode: product.barcode,
      imageUrl: product.imageUrl,
      unitPrice: product.effectivePrice,
      quantity: quantity,
      maxDiscountPrice: product.discountPrice,
    );
    state = state.addItem(item);
  }

  void increment(String productId) {
    final current = state.items.firstWhere((i) => i.productId == productId);
    state = state.updateQuantity(productId, current.quantity + 1);
  }

  void decrement(String productId) {
    final current = state.items.firstWhere((i) => i.productId == productId);
    state = state.updateQuantity(productId, current.quantity - 1);
  }

  void setQuantity(String productId, int qty) {
    state = state.updateQuantity(productId, qty);
  }

  void removeItem(String productId) {
    state = state.removeItem(productId);
  }

  void applyDiscount(double discount) {
    state = state.applyDiscount(discount);
  }

  void clear() {
    state = state.clear();
  }
}

final cartControllerProvider =
    StateNotifierProvider<CartController, Cart>((ref) => CartController());