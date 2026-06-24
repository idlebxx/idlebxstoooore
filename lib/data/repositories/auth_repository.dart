import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/tenant.dart';

/// Authentication & tenant management service
class AuthRepository {
  final SupabaseClient _client;

  AuthRepository(this._client);

  SupabaseClient get client => _client;

  User? get currentUser => _client.auth.currentUser;
  String? get currentUserId => currentUser?.id;

  Stream<AuthState> get authStateChanges => _client.auth.onAuthStateChange;

  /// تسجيل حساب جديد (مرة واحدة فقط)
  /// بيخلّي الـ tenant بحالة suspended لحد ما المطور يفعّله
  Future<AuthResponse> register({
    required String email,
    required String password,
    required String storeName,
    required String phone,
  }) async {
    final response = await _client.auth.signUp(
      email: email,
      password: password,
      data: {
        'store_name': storeName,
        'phone': phone,
      },
    );

    if (response.user == null) {
      throw const AuthException('فشل إنشاء الحساب');
    }

    // Create tenant record (suspended by default)
    await _client.from('tenants').insert({
      'id': response.user!.id,
      'store_name': storeName,
      'email': email,
      'phone': phone,
      'subscription_status': 'suspended',
      'is_active': true,
    });

    return response;
  }

  /// تسجيل الدخول
  Future<AuthResponse> login({
    required String email,
    required String password,
  }) async {
    return await _client.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  /// تسجيل الخروج
  Future<void> logout() async {
    await _client.auth.signOut();
  }

  /// جلب بيانات الـ tenant الحالي
  Future<Tenant?> getCurrentTenant() async {
    final userId = currentUserId;
    if (userId == null) return null;

    final response = await _client
        .from('tenants')
        .select()
        .eq('id', userId)
        .maybeSingle();

    if (response == null) return null;
    return Tenant.fromJson(response);
  }

  /// التحقق من صلاحية الاشتراك
  Future<bool> isSubscriptionActive() async {
    final tenant = await getCurrentTenant();
    return tenant?.isSubscriptionActive ?? false;
  }

  /// إعادة تعيين كلمة المرور
  Future<void> resetPassword(String email) async {
    await _client.auth.resetPasswordForEmail(email);
  }

  /// تغيير كلمة المرور
  Future<UserResponse> updatePassword(String newPassword) async {
    return await _client.auth.updateUser(UserAttributes(password: newPassword));
  }

  /// حذف الحساب نهائياً
  Future<void> deleteAccount() async {
    final userId = currentUserId;
    if (userId == null) return;

    // Cascade delete في الـ DB هيشيل الـ tenant وكل بياناته
    await _client.from('tenants').delete().eq('id', userId);
    await _client.auth.admin.deleteUser(userId);
  }
}