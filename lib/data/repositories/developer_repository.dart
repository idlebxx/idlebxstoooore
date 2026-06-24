import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/tenant.dart';
import '../../core/constants/app_constants.dart';

/// Developer-only repository لإدارة كل الـ tenants
class DeveloperRepository {
  final SupabaseClient _client;

  DeveloperRepository(this._client);

  /// جلب كل الـ tenants (محمي بـ RLS — للمطور فقط)
  Future<List<Tenant>> getAllTenants() async {
    final response = await _client
        .from('tenants')
        .select()
        .order('created_at', ascending: false);

    return (response as List).map((json) => Tenant.fromJson(json)).toList();
  }

  /// تفعيل اشتراك tenant لمدة 30 يوم
  Future<Tenant> activateSubscription(String tenantId) async {
    final now = DateTime.now();
    final existing = await _client
        .from('tenants')
        .select('subscription_end_date')
        .eq('id', tenantId)
        .single();

    DateTime startDate = now;
    if (existing['subscription_end_date'] != null) {
      final currentEnd = DateTime.parse(existing['subscription_end_date']);
      if (currentEnd.isAfter(now)) {
        startDate = currentEnd;
      }
    }

    final newEnd =
        startDate.add(const Duration(days: AppConstants.subscriptionDurationDays));

    final response = await _client
        .from('tenants')
        .update({
          'subscription_status': 'active',
          'subscription_start_date': now.toIso8601String(),
          'subscription_end_date': newEnd.toIso8601String(),
          'updated_at': now.toIso8601String(),
        })
        .eq('id', tenantId)
        .select()
        .single();

    await _logAction('activate', tenantId, 'Activated for 30 days');
    return Tenant.fromJson(response);
  }

  /// إيقاف tenant فوراً
  Future<void> suspendTenant(String tenantId) async {
    await _client
        .from('tenants')
        .update({
          'subscription_status': 'suspended',
          'updated_at': DateTime.now().toIso8601String(),
        })
        .eq('id', tenantId);

    await _logAction('suspend', tenantId, 'Tenant suspended');
  }

  /// حذف tenant + كل بياناته (cascade)
  Future<void> deleteTenant(String tenantId) async {
    await _logAction('delete', tenantId, 'Tenant deleted (cascade)');
    await _client.from('tenants').delete().eq('id', tenantId);
  }

  /// إحصائيات عامة
  Future<Map<String, dynamic>> getStatistics() async {
    final response = await _client.rpc('get_developer_stats');
    return response as Map<String, dynamic>;
  }

  /// سجل الـ developer
  Future<List<Map<String, dynamic>>> getActivityLogs({int limit = 50}) async {
    final response = await _client
        .from('developer_logs')
        .select()
        .order('created_at', ascending: false)
        .limit(limit);
    return List<Map<String, dynamic>>.from(response);
  }

  Future<void> _logAction(String action, String tenantId, String description) async {
    await _client.from('developer_logs').insert({
      'action': action,
      'tenant_id': tenantId,
      'description': description,
    });
  }
}