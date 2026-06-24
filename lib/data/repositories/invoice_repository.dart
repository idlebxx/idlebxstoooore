import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';
import '../models/invoice.dart';
import '../../core/constants/app_constants.dart';

/// Invoice repository
class InvoiceRepository {
  final SupabaseClient _client;
  final String _tenantId;
  final _uuid = const Uuid();

  InvoiceRepository(this._client, this._tenantId);

  /// إنشاء فاتورة جديدة (atomic — items + invoice في transaction)
  Future<Invoice> createInvoice({
    required List<InvoiceItem> items,
    required double total,
    double discount = 0,
    double tax = 0,
    String? customerName,
    String? customerPhone,
    String? paymentMethod,
    String? notes,
    InvoiceStatus status = InvoiceStatus.paid,
  }) async {
    final invoiceId = _uuid.v4();
    final invoiceNumber = _generateInvoiceNumber();

    final finalTotal = total - discount + tax;

    final invoiceData = {
      'id': invoiceId,
      'tenant_id': _tenantId,
      'invoice_number': invoiceNumber,
      'total': total,
      'discount': discount,
      'tax': tax,
      'final_total': finalTotal,
      'customer_name': customerName,
      'customer_phone': customerPhone,
      'payment_method': paymentMethod,
      'status': status.name,
      'notes': notes,
    };

    final itemsData = items
        .map((item) => {
              'id': _uuid.v4(),
              'invoice_id': invoiceId,
              'product_id': item.productId,
              'product_name': item.productName,
              'product_barcode': item.productBarcode,
              'quantity': item.quantity,
              'price': item.price,
              'total': item.total,
            })
        .toList();

    // Use RPC for atomic transaction (defined in Supabase)
    await _client.rpc('create_invoice_with_items', params: {
      'p_invoice': invoiceData,
      'p_items': itemsData,
    });

    return Invoice(
      id: invoiceId,
      tenantId: _tenantId,
      invoiceNumber: invoiceNumber,
      total: total,
      discount: discount,
      tax: tax,
      finalTotal: finalTotal,
      customerName: customerName,
      customerPhone: customerPhone,
      paymentMethod: paymentMethod,
      status: status,
      notes: notes,
      createdAt: DateTime.now(),
      items: items,
    );
  }

  Future<List<Invoice>> getAll({int limit = 100, int offset = 0}) async {
    final response = await _client
        .from('invoices')
        .select('*, items:invoice_items(*)')
        .eq('tenant_id', _tenantId)
        .order('created_at', ascending: false)
        .range(offset, offset + limit - 1);

    return (response as List).map((json) {
      final items = (json['items'] as List? ?? [])
          .map((i) => InvoiceItem.fromJson(i))
          .toList();
      json['items'] = null;
      final invoice = Invoice.fromJson(json);
      return invoice.copyWith(items: items);
    }).toList();
  }

  Future<Invoice?> getById(String id) async {
    final response = await _client
        .from('invoices')
        .select('*, items:invoice_items(*)')
        .eq('id', id)
        .maybeSingle();

    if (response == null) return null;

    final items = (response['items'] as List? ?? [])
        .map((i) => InvoiceItem.fromJson(i))
        .toList();
    final json = Map<String, dynamic>.from(response);
    json.remove('items');
    final invoice = Invoice.fromJson(json);
    return invoice.copyWith(items: items);
  }

  Future<double> getTotalSales() async {
    final response = await _client
        .from('invoices')
        .select('final_total')
        .eq('tenant_id', _tenantId);

    return (response as List).fold<double>(
      0,
      (sum, row) => sum + ((row['final_total'] as num?)?.toDouble() ?? 0),
    );
  }

  Future<int> getInvoiceCount() async {
    final response = await _client
        .from('invoices')
        .select('id')
        .eq('tenant_id', _tenantId)
        .count();
    return response.count;
  }

  String _generateInvoiceNumber() {
    final now = DateTime.now();
    final timestamp =
        '${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}'
        '-${now.millisecondsSinceEpoch.toString().substring(7)}';
    return '${AppConstants.invoicePrefix}-$timestamp';
  }
}

extension _InvoiceCopyWith on Invoice {
  Invoice copyWith({List<InvoiceItem>? items}) {
    return Invoice(
      id: id,
      tenantId: tenantId,
      invoiceNumber: invoiceNumber,
      total: total,
      discount: discount,
      tax: tax,
      finalTotal: finalTotal,
      customerName: customerName,
      customerPhone: customerPhone,
      paymentMethod: paymentMethod,
      status: status,
      notes: notes,
      createdAt: createdAt,
      items: items ?? this.items,
    );
  }
}