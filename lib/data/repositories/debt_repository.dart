import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/debt.dart';

/// Debt repository
class DebtRepository {
  final SupabaseClient _client;
  final String _tenantId;

  DebtRepository(this._client, this._tenantId);

  Future<List<Debt>> getAll({bool onlyUnpaid = false}) async {
    var query = _client
        .from('debts')
        .select()
        .eq('tenant_id', _tenantId)
        .order('created_at', ascending: false);

    if (onlyUnpaid) {
      query = _client
          .from('debts')
          .select()
          .eq('tenant_id', _tenantId)
          .neq('status', 'paid')
          .order('created_at', ascending: false);
    }

    final response = await query;
    return (response as List).map((json) => Debt.fromJson(json)).toList();
  }

  Future<Debt?> getById(String id) async {
    final response = await _client
        .from('debts')
        .select()
        .eq('id', id)
        .maybeSingle();

    if (response == null) return null;
    return Debt.fromJson(response);
  }

  Future<Debt> create(Debt debt) async {
    final response = await _client
        .from('debts')
        .insert(debt.toJson())
        .select()
        .single();

    return Debt.fromJson(response);
  }

  Future<Debt> registerPayment({
    required String debtId,
    required double paymentAmount,
  }) async {
    final debt = await getById(debtId);
    if (debt == null) throw Exception('Debt not found');

    final newPaidAmount = debt.paidAmount + paymentAmount;
    final newRemaining = (debt.amount - newPaidAmount).clamp(0, double.infinity);

    final DebtStatus newStatus;
    if (newRemaining <= 0) {
      newStatus = DebtStatus.paid;
    } else if (newPaidAmount > 0) {
      newStatus = DebtStatus.partial;
    } else {
      newStatus = DebtStatus.pending;
    }

    final response = await _client
        .from('debts')
        .update({
          'paid_amount': newPaidAmount,
          'remaining_amount': newRemaining.toDouble(),
          'status': newStatus.name,
          'updated_at': DateTime.now().toIso8601String(),
        })
        .eq('id', debtId)
        .select()
        .single();

    return Debt.fromJson(response);
  }

  Future<void> delete(String id) async {
    await _client.from('debts').delete().eq('id', id);
  }

  Future<double> getTotalOutstanding() async {
    final response = await _client
        .from('debts')
        .select('remaining_amount')
        .eq('tenant_id', _tenantId)
        .neq('status', 'paid');

    return (response as List).fold<double>(
      0,
      (sum, row) => sum + ((row['remaining_amount'] as num?)?.toDouble() ?? 0),
    );
  }

  Future<List<Debt>> getOverdueDebts() async {
    final response = await _client
        .from('debts')
        .select()
        .eq('tenant_id', _tenantId)
        .lt('due_date', DateTime.now().toIso8601String())
        .neq('status', 'paid');

    return (response as List).map((json) => Debt.fromJson(json)).toList();
  }
}