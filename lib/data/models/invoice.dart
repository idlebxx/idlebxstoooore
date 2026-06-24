import 'package:freezed_annotation/freezed_annotation.dart';

part 'invoice.freezed.dart';
part 'invoice.g.dart';

enum InvoiceStatus {
  @JsonValue('paid')
  paid,
  @JsonValue('unpaid')
  unpaid,
  @JsonValue('partial')
  partial;

  String get label {
    switch (this) {
      case InvoiceStatus.paid:
        return 'مدفوعة';
      case InvoiceStatus.unpaid:
        return 'غير مدفوعة';
      case InvoiceStatus.partial:
        return 'مدفوعة جزئياً';
    }
  }
}

@freezed
class InvoiceItem with _$InvoiceItem {
  const factory InvoiceItem({
    required String id,
    @JsonKey(name: 'invoice_id') required String invoiceId,
    @JsonKey(name: 'product_id') String? productId,
    @JsonKey(name: 'product_name') required String productName,
    @JsonKey(name: 'product_barcode') String? productBarcode,
    required int quantity,
    required double price,
    @JsonKey(name: 'total') required double total,
  }) = _InvoiceItem;

  factory InvoiceItem.fromJson(Map<String, dynamic> json) =>
      _$InvoiceItemFromJson(json);
}

@freezed
class Invoice with _$Invoice {
  const factory Invoice({
    required String id,
    @JsonKey(name: 'tenant_id') required String tenantId,
    @JsonKey(name: 'invoice_number') required String invoiceNumber,
    required double total,
    @Default(0) double discount,
    @Default(0) double tax,
    @JsonKey(name: 'final_total') required double finalTotal,
    @JsonKey(name: 'customer_name') String? customerName,
    @JsonKey(name: 'customer_phone') String? customerPhone,
    @JsonKey(name: 'created_at') required DateTime createdAt,
    @Default(InvoiceStatus.paid) InvoiceStatus status,
    @JsonKey(name: 'payment_method') String? paymentMethod,
    String? notes,
    @Default([]) List<InvoiceItem> items,
  }) = _Invoice;

  factory Invoice.fromJson(Map<String, dynamic> json) =>
      _$InvoiceFromJson(json);
}

extension InvoiceX on Invoice {
  int get totalItems => items.fold(0, (sum, item) => sum + item.quantity);
}