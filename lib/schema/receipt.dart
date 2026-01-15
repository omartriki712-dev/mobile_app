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
  });

  // JSON factory
  factory Receipt.fromJson(Map<String, dynamic> json) {
    return Receipt(
      id: int.tryParse(json['id']),
      controlledInvoiceNumber: json['controlledInvoiceNumber'],
      traderSystemInvoiceNumber: json['traderSystemInvoiceNumber'],
      dateInvoice: DateTime.tryParse(json['dateInvoice'])!,
      supplier: Supplier.fromJson(json['supplier']),
      totalAmount: (json['totalAmount'] as num).toDouble(),
      vatRate: (json['vatRate'] as num).toDouble(),
      netAmount: (json['netAmount'] as num).toDouble(),
      currency: json['currency'],
      category: Category.fromJson(json['category']),
      mPesaReference: json['mPesaReference'],
      notes: json['notes'],
      vat: double.tryParse(json['vat'].toString())!,
      paymentMethod: json['paymentMethod'] ?? '',
    );
  }

  // Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'controlledInvoiceNumber': controlledInvoiceNumber,
      'traderSystemInvoiceNumber': traderSystemInvoiceNumber,
      'dateInvoice': dateInvoice.toIso8601String(),
      'supplier': supplier.toJson(),
      'totalAmount': totalAmount,
      'vatRate': vatRate,
      'netAmount': netAmount,
      'currency': currency,
      'vat': vat,
      'category': category.toJson(),
      'mPesaReference': mPesaReference,
      'notes': notes,
      'paymentMethod': paymentMethod,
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
