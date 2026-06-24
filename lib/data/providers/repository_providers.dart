import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../repositories/auth_repository.dart';
import '../repositories/product_repository.dart';
import '../repositories/invoice_repository.dart';
import '../repositories/debt_repository.dart';
import '../repositories/developer_repository.dart';

/// Supabase client (initialized in main.dart)
final supabaseClientProvider = Provider<SupabaseClient>((ref) {
  throw UnimplementedError('Supabase must be initialized before runApp');
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(ref.watch(supabaseClientProvider));
});

/// Current tenant id (used to scope data)
final currentTenantIdProvider = Provider<String>((ref) {
  final user = ref.watch(authRepositoryProvider).currentUser;
  if (user == null) throw Exception('Not logged in');
  return user.id;
});

final productRepositoryProvider = Provider<ProductRepository>((ref) {
  return ProductRepository(
    ref.watch(supabaseClientProvider),
    ref.watch(currentTenantIdProvider),
  );
});

final invoiceRepositoryProvider = Provider<InvoiceRepository>((ref) {
  return InvoiceRepository(
    ref.watch(supabaseClientProvider),
    ref.watch(currentTenantIdProvider),
  );
});

final debtRepositoryProvider = Provider<DebtRepository>((ref) {
  return DebtRepository(
    ref.watch(supabaseClientProvider),
    ref.watch(currentTenantIdProvider),
  );
});

final developerRepositoryProvider = Provider<DeveloperRepository>((ref) {
  return DeveloperRepository(ref.watch(supabaseClientProvider));
});