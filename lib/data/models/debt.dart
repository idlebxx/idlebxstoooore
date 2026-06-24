import 'package:freezed_annotation/freezed_annotation.dart';

part 'debt.freezed.dart';
part 'debt.g.dart';

enum DebtStatus {
  @JsonValue('pending')
  pending,
  @JsonValue('partial')
  partial,
  @JsonValue('paid')
  paid;

  String get label {
    switch (this) {
      case DebtStatus.pending:
        return 'معلق';
      case DebtStatus.partial:
        return 'مدفوع جزئياً';
      case DebtStatus.paid:
        return 'مدفوع';
    }
  }
}

@freezed
class Debt with _$Debt {
  const factory Debt({
    required String id,
    @JsonKey(name: 'tenant_id') required String tenantId,
    @JsonKey(name: 'customer_name') required String customerName,
    @JsonKey(name: 'customer_phone') required String customerPhone,
    required double amount,
    @Default(0) double paidAmount,
    @JsonKey(name: 'remaining_amount') required double remainingAmount,
    @JsonKey(name: 'invoice_id') String? invoiceId,
    @JsonKey(name: 'created_at') required DateTime createdAt,
    @JsonKey(name: 'due_date') DateTime? dueDate,
    @Default(DebtStatus.pending) DebtStatus status,
    String? notes,
    @JsonKey(name: 'updated_at') DateTime? updatedAt,
  }) = _Debt;

  factory Debt.fromJson(Map<String, dynamic> json) => _$DebtFromJson(json);
}

extension DebtX on Debt {
  bool get isOverdue =>
      dueDate != null &&
      dueDate!.isBefore(DateTime.now()) &&
      status != DebtStatus.paid;

  double get progress {
    if (amount <= 0) return 0;
    return (paidAmount / amount).clamp(0.0, 1.0);
  }
}