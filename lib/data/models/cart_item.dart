/// Cart item (transient — not persisted to DB)
class CartItem {
  final String productId;
  final String name;
  final String barcode;
  final String? imageUrl;
  final double unitPrice;
  final int quantity;
  final double? maxDiscountPrice;

  const CartItem({
    required this.productId,
    required this.name,
    required this.barcode,
    this.imageUrl,
    required this.unitPrice,
    required this.quantity,
    this.maxDiscountPrice,
  });

  double get total => unitPrice * quantity;
  double get effectiveUnitPrice => maxDiscountPrice ?? unitPrice;

  CartItem copyWith({
    int? quantity,
    double? unitPrice,
  }) {
    return CartItem(
      productId: productId,
      name: name,
      barcode: barcode,
      imageUrl: imageUrl,
      unitPrice: unitPrice ?? this.unitPrice,
      quantity: quantity ?? this.quantity,
      maxDiscountPrice: maxDiscountPrice,
    );
  }

  Map<String, dynamic> toJson() => {
        'productId': productId,
        'name': name,
        'barcode': barcode,
        'imageUrl': imageUrl,
        'unitPrice': unitPrice,
        'quantity': quantity,
        'maxDiscountPrice': maxDiscountPrice,
      };

  factory CartItem.fromJson(Map<String, dynamic> json) => CartItem(
        productId: json['productId'] as String,
        name: json['name'] as String,
        barcode: json['barcode'] as String,
        imageUrl: json['imageUrl'] as String?,
        unitPrice: (json['unitPrice'] as num).toDouble(),
        quantity: json['quantity'] as int,
        maxDiscountPrice: (json['maxDiscountPrice'] as num?)?.toDouble(),
      );
}

class Cart {
  final List<CartItem> items;
  final double discount;

  const Cart({this.items = const [], this.discount = 0});

  double get subtotal =>
      items.fold(0, (sum, item) => sum + item.total);

  double get total => subtotal - discount;

  int get totalItems => items.fold(0, (sum, item) => sum + item.quantity);

  bool get isEmpty => items.isEmpty;

  Cart addItem(CartItem item) {
    final existingIndex =
        items.indexWhere((i) => i.productId == item.productId);
    if (existingIndex >= 0) {
      final existing = items[existingIndex];
      final updated = existing.copyWith(
        quantity: existing.quantity + item.quantity,
      );
      final newItems = List<CartItem>.from(items);
      newItems[existingIndex] = updated;
      return Cart(items: newItems, discount: discount);
    }
    return Cart(items: [...items, item], discount: discount);
  }

  Cart removeItem(String productId) {
    return Cart(
      items: items.where((i) => i.productId != productId).toList(),
      discount: discount,
    );
  }

  Cart updateQuantity(String productId, int quantity) {
    if (quantity <= 0) return removeItem(productId);
    return Cart(
      items: items
          .map((i) =>
              i.productId == productId ? i.copyWith(quantity: quantity) : i)
          .toList(),
      discount: discount,
    );
  }

  Cart applyDiscount(double discountValue) {
    return Cart(items: items, discount: discountValue);
  }

  Cart clear() => const Cart();
}