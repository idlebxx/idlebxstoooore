# MOOHAMED Market - API Documentation

## Architecture

```
Flutter App
    ↓
Riverpod State
    ↓
Repositories (lib/data/repositories/)
    ↓
Supabase Client (PostgreSQL + RLS + Auth + Storage)
```

## Authentication

### Register
```dart
final auth = AuthRepository(supabase);
await auth.register(
  email: 'shop@example.com',
  password: 'securePass123',
  storeName: 'My Shop',
  phone: '+201234567890',
);
// → Creates auth.users entry + public.tenants entry
// → Status: 'suspended' (awaiting activation)
```

### Login
```dart
await auth.login(email: 'shop@example.com', password: 'securePass123');
// → Returns AuthResponse with access_token
// → Token stored in flutter_secure_storage
```

### Current Tenant
```dart
final tenant = await auth.getCurrentTenant();
// → Returns Tenant model with subscription info
```

## Products

### List
```dart
final repo = ProductRepository(supabase, tenantId);
final products = await repo.getAll(search: 'milk');
```

### Create
```dart
await repo.create(Product(
  id: '',  // auto-generated
  tenantId: '',  // auto-injected
  name: 'Fresh Milk 1L',
  barcode: '6221001000007',
  price: 15.0,
  discountPrice: 12.0,
  quantity: 50,
  category: 'Dairy',
  createdAt: DateTime.now(),
));
```

### By Barcode (POS scanner)
```dart
final product = await repo.getByBarcode('6221001000007');
```

### Real-time stream
```dart
repo.watchAll().listen((products) {
  // Updates in real-time across devices
});
```

## Invoices

### Create Invoice (atomic)
```dart
final repo = InvoiceRepository(supabase, tenantId);
final invoice = await repo.createInvoice(
  items: [
    InvoiceItem(
      id: '', invoiceId: '',
      productId: '...',
      productName: 'Milk',
      productBarcode: '6221001000007',
      quantity: 2,
      price: 15.0,
      total: 30.0,
    ),
  ],
  total: 30.0,
  discount: 0,
  customerName: 'Ahmed',
);
// → RPC: create_invoice_with_items (atomic)
```

### List
```dart
final invoices = await repo.getAll(limit: 50);
```

## Debts

### Create
```dart
await debtRepo.create(Debt(
  id: '', tenantId: '',
  customerName: 'Mohamed',
  customerPhone: '+201234567890',
  amount: 100.0,
  remainingAmount: 100.0,
  createdAt: DateTime.now(),
));
```

### Register Payment
```dart
final updated = await debtRepo.registerPayment(
  debtId: '...',
  paymentAmount: 50.0,
);
// → Auto-updates status: pending → partial → paid
```

## Developer Dashboard

> ⚠️ محمي بـ `is_developer()` function + PIN entry

### List Tenants
```dart
final tenants = await devRepo.getAllTenants();
```

### Activate Subscription
```dart
await devRepo.activateSubscription(tenantId);
// → Adds 30 days from now (or extends from current end)
// → Sets status to 'active'
// → Logs action to developer_logs
```

### Suspend
```dart
await devRepo.suspendTenant(tenantId);
// → Status → 'suspended'
```

### Delete (Cascade)
```dart
await devRepo.deleteTenant(tenantId);
// → Deletes tenant + products + invoices + debts + sessions
```

### Statistics
```dart
final stats = await devRepo.getStatistics();
// → { active_count, suspended_count, monthly_revenue, total_invoices, ... }
```

## Row Level Security (RLS)

كل tenant يشوف بياناته بس عبر `current_tenant_id()`:

```sql
CREATE POLICY "Tenants see only own products"
  ON products FOR ALL
  USING (tenant_id = current_tenant_id());
```

`current_tenant_id()` = `auth.uid()` (الـ user ID من JWT).

**لا يمكن لـ tenant يشوف بيانات tenant آخر حتى لو حاول.**

## Storage Buckets

### Product Images
- Bucket: `product-images`
- Folder: `{tenant_id}/{filename}`
- Public read, authenticated write (own folder only)

```dart
final url = await repo.uploadImage(filePath, fileName);
// → Returns public URL
```

## Realtime Subscriptions

```dart
// Products realtime
supabase
  .from('products')
  .stream(primaryKey: ['id'])
  .eq('tenant_id', tenantId)
  .listen((data) => ...);

// Invoices realtime
supabase
  .from('invoices')
  .stream(primaryKey: ['id'])
  .eq('tenant_id', tenantId)
  .listen((data) => ...);
```

## Error Handling

كل الـ repositories بتستخدم exceptions من Supabase:

```dart
try {
  await repo.create(product);
} on PostgrestException catch (e) {
  // e.code: '23505' (unique violation)
  // e.message: human-readable
  // e.details: technical details
} on AuthException catch (e) {
  // Auth-specific errors
}
```

## Rate Limits

- **Supabase Free Tier:** 500MB database, 1GB storage, 2GB bandwidth
- **معقول لـ ~500 محل** بـ usage متوسط
- لو كبر، ارقَ لـ Pro ($25/month)