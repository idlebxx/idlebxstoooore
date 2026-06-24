import 'package:freezed_annotation/freezed_annotation.dart';

part 'tenant.freezed.dart';
part 'tenant.g.dart';

enum SubscriptionStatus {
  @JsonValue('suspended')
  suspended,
  @JsonValue('active')
  active,
  @JsonValue('expired')
  expired;

  String get label {
    switch (this) {
      case SubscriptionStatus.suspended:
        return 'موقوف';
      case SubscriptionStatus.active:
        return 'نشط';
      case SubscriptionStatus.expired:
        return 'منتهي';
    }
  }
}

@freezed
class Tenant with _$Tenant {
  const factory Tenant({
    required String id,
    @JsonKey(name: 'store_name') required String storeName,
    required String email,
    required String phone,
    @JsonKey(name: 'password_hash') required String passwordHash,
    @JsonKey(name: 'subscription_status')
    @Default(SubscriptionStatus.suspended)
    SubscriptionStatus subscriptionStatus,
    @JsonKey(name: 'subscription_start_date') DateTime? subscriptionStartDate,
    @JsonKey(name: 'subscription_end_date') DateTime? subscriptionEndDate,
    @JsonKey(name: 'created_at') required DateTime createdAt,
    @JsonKey(name: 'updated_at') DateTime? updatedAt,
    @JsonKey(name: 'is_active') @Default(true) bool isActive,
    @JsonKey(name: 'logo_url') String? logoUrl,
  }) = _Tenant;

  factory Tenant.fromJson(Map<String, dynamic> json) => _$TenantFromJson(json);
}

extension TenantX on Tenant {
  bool get isSubscriptionActive =>
      subscriptionStatus == SubscriptionStatus.active &&
      subscriptionEndDate != null &&
      subscriptionEndDate!.isAfter(DateTime.now());

  bool get isSubscriptionExpired =>
      subscriptionStatus == SubscriptionStatus.expired ||
      (subscriptionEndDate != null &&
          subscriptionEndDate!.isBefore(DateTime.now()));

  int? get daysUntilExpiry {
    if (subscriptionEndDate == null) return null;
    final diff = subscriptionEndDate!.difference(DateTime.now()).inDays;
    return diff < 0 ? 0 : diff;
  }
}