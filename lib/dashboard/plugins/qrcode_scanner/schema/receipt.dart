import '../../../../schema/serializer_utils.dart';
import 'category.dart';
import 'supplier.dart';

class Receipt {
  final int? id;
  final String? controlledInvoiceNumber; // optional
  final String? traderSystemInvoiceNumber; // optional
  final DateTime dateInvoice; // required
  final Supplier supplier; // required
  final double totalAmount; // required
  final double vatRate; // required
  final double vat; // required
  final double netAmount; // required
  final String currency; // required, e.g., "USD", "EUR"
  final Category category; // required
  final String? mPesaReference;
  final String paymentMethod;
  final String? notes; // optional
  final Map<String, dynamic>? employee;

  Receipt({
    this.id,
    this.controlledInvoiceNumber,
    this.traderSystemInvoiceNumber,
    required this.dateInvoice,
    required this.supplier,
    required this.totalAmount,
    required this.vatRate,
    required this.vat,
    required this.netAmount,
    required this.currency,
    required this.category,
    required this.paymentMethod,
    this.mPesaReference,
    this.notes,
    this.employee,
  });

  // JSON factory
  factory Receipt.fromJson(Map<String, dynamic> json) {
    final id = asInt(json['id']);
    final dateInvoice = asDateTime(
      jsonValue(json, 'date_invoice', 'dateInvoice'),
    );
    final totalAmount = asDouble(
      jsonValue(json, 'total_amount', 'totalAmount'),
    );
    final vatRate = asDouble(jsonValue(json, 'vat_rate', 'vatRate'));
    final netAmount = asDouble(jsonValue(json, 'net_amount', 'netAmount'));
    final vat = asDouble(json['vat']);
    if (dateInvoice == null ||
        totalAmount == null ||
        vatRate == null ||
        netAmount == null ||
        vat == null) {
      throw const FormatException(
        'Invoice is missing required numeric/date fields.',
      );
    }
    final supplierJson = _asMap(json['supplier'], 'supplier');
    final categoryJson = _asMap(json['category'], 'category');

    return Receipt(
      id: id,
      controlledInvoiceNumber: jsonValue(
        json,
        'controlled_invoice_number',
        'controlledInvoiceNumber',
      )?.toString(),
      traderSystemInvoiceNumber:
          jsonValue(
            json,
            'trader_invoice_number',
            'traderSystemInvoiceNumber',
          )?.toString() ??
          json['trader_system_invoice_number']?.toString(),
      dateInvoice: dateInvoice,
      supplier: Supplier.fromJson(supplierJson),
      totalAmount: totalAmount,
      vatRate: vatRate,
      netAmount: netAmount,
      currency: json['currency']?.toString() ?? '',
      category: Category.fromJson(categoryJson),
      mPesaReference:
          jsonValue(json, 'mpesa_reference', 'mPesaReference')?.toString() ??
          json['m_pesa_reference']?.toString(),
      notes: json['notes']?.toString(),
      vat: vat,
      paymentMethod:
          jsonValue(json, 'payment_method', 'paymentMethod')?.toString() ?? '',
      employee: _asOptionalMap(json['employee']),
    );
  }

  // Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'controlled_invoice_number': controlledInvoiceNumber,
      'trader_invoice_number': traderSystemInvoiceNumber,
      'date_invoice': dateInvoice.toIso8601String().split('T').first,
      'supplier': supplier.toJson(),
      'total_amount': totalAmount,
      'vat_rate': vatRate,
      'net_amount': netAmount,
      'currency': currency,
      'vat': vat,
      'category': category.toJson(),
      if (employee != null) 'employee': employee,
      'mpesa_reference': mPesaReference,
      'notes': notes,
      'payment_method': paymentMethod,
    };
  }

  // CopyWith method
  Receipt copyWith({
    int? id,
    String? controlledInvoiceNumber,
    String? traderSystemInvoiceNumber,
    DateTime? dateInvoice,
    Supplier? supplier,
    double? totalAmount,
    double? vatRate,
    double? vat,
    double? netAmount,
    String? currency,
    Category? category,
    String? mPesaReference,
    String? notes,
    String? paymentMethod,
  }) {
    return Receipt(
      id: id ?? this.id,
      controlledInvoiceNumber:
          controlledInvoiceNumber ?? this.controlledInvoiceNumber,
      traderSystemInvoiceNumber:
          traderSystemInvoiceNumber ?? this.traderSystemInvoiceNumber,
      dateInvoice: dateInvoice ?? this.dateInvoice,
      supplier: supplier ?? this.supplier,
      totalAmount: totalAmount ?? this.totalAmount,
      vatRate: vatRate ?? this.vatRate,
      netAmount: netAmount ?? this.netAmount,
      currency: currency ?? this.currency,
      category: category ?? this.category,
      mPesaReference: mPesaReference ?? this.mPesaReference,
      notes: notes ?? this.notes,
      vat: vat ?? this.vat,
      paymentMethod: paymentMethod ?? this.paymentMethod,
    );
  }

  @override
  String toString() {
    return 'Receipt(controlledInvoiceNumber: $controlledInvoiceNumber, traderSystemInvoiceNumber: $traderSystemInvoiceNumber, dateInvoice: $dateInvoice, supplier: $supplier, totalAmount: $totalAmount, vatRate: $vatRate, netAmount: $netAmount, currency: $currency, category: $category, mPesaReference: $mPesaReference, notes: $notes)';
  }
}

Map<String, dynamic> _asMap(dynamic value, String field) {
  if (value is Map) return Map<String, dynamic>.from(value);
  throw FormatException('Expected invoice $field to be an object.');
}

Map<String, dynamic>? _asOptionalMap(dynamic value) {
  if (value is Map) return Map<String, dynamic>.from(value);
  return null;
}
