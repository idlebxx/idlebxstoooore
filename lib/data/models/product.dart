import 'package:freezed_annotation/freezed_annotation.dart';

part 'product.freezed.dart';
part 'product.g.dart';

@freezed
class Product with _$Product {
  const factory Product({
    required String id,
    @JsonKey(name: 'tenant_id') required String tenantId,
    required String name,
    required String barcode,
    required double price,
    @JsonKey(name: 'discount_price') double? discountPrice,
    @Default(0) int quantity,
    @JsonKey(name: 'image_url') String? imageUrl,
    String? category,
    @JsonKey(name: 'created_at') required DateTime createdAt,
    @JsonKey(name: 'updated_at') DateTime? updatedAt,
    @JsonKey(name: 'is_active') @Default(true) bool isActive,
  }) = _Product;

  factory Product.fromJson(Map<String, dynamic> json) =>
      _$ProductFromJson(json);
}

extension ProductX on Product {
  double get effectivePrice => discountPrice ?? price;
  bool get hasDiscount => discountPrice != null && discountPrice! < price;
  bool get isOutOfStock => quantity <= 0;

  String get shareLink {
    final encodedName = Uri.encodeComponent(name);
    return 'https://moohamed-market.com/store/$tenantId/product/$barcode'
        '?name=$encodedName';
  }
}