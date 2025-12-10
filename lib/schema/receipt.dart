import 'category.dart';
import 'supplier.dart';

class Receipt {
  final int? id;
  final int? controlledInvoiceNumber; // optional
  final int? traderSystemInvoiceNumber; // optional
  final DateTime dateInvoice; // required
  final Supplier supplier; // required
  final double totalAmount; // required
  final double vatRate; // required
  final double netAmount; // required
  final String currency; // required, e.g., "USD", "EUR"
  final Category category; // required
  final String mPesaReference; // required
  final String? notes; // optional

  Receipt({
    this.id,
    this.controlledInvoiceNumber,
    this.traderSystemInvoiceNumber,
    required this.dateInvoice,
    required this.supplier,
    required this.totalAmount,
    required this.vatRate,
    required this.netAmount,
    required this.currency,
    required this.category,
    required this.mPesaReference,
    this.notes,
  });

  // JSON factory
  factory Receipt.fromJson(Map<String, dynamic> json) {
    return Receipt(
      id: json['id'],
      controlledInvoiceNumber: json['controlledInvoiceNumber'],
      traderSystemInvoiceNumber: json['traderSystemInvoiceNumber'],
      dateInvoice: DateTime.parse(json['dateInvoice']),
      supplier: Supplier.fromJson(json['supplier']),
      totalAmount: (json['totalAmount'] as num).toDouble(),
      vatRate: (json['vatRate'] as num).toDouble(),
      netAmount: (json['netAmount'] as num).toDouble(),
      currency: json['currency'],
      category: Category.fromJson(json['category']),
      mPesaReference: json['mPesaReference'],
      notes: json['notes'],
    );
  }

  // Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id' : id,
      'controlledInvoiceNumber': controlledInvoiceNumber,
      'traderSystemInvoiceNumber': traderSystemInvoiceNumber,
      'dateInvoice': dateInvoice.toIso8601String(),
      'supplier': supplier.toJson(),
      'totalAmount': totalAmount,
      'vatRate': vatRate,
      'netAmount': netAmount,
      'currency': currency,
      'category': category.toJson(),
      'mPesaReference': mPesaReference,
      'notes': notes,
    };
  }

  // CopyWith method
  Receipt copyWith({
    int? id,
    int? controlledInvoiceNumber,
    int? traderSystemInvoiceNumber,
    DateTime? dateInvoice,
    Supplier? supplier,
    double? totalAmount,
    double? vatRate,
    double? netAmount,
    String? currency,
    Category? category,
    String? mPesaReference,
    String? notes,
  }) {
    return Receipt(
      id: id ?? this.id,
      controlledInvoiceNumber: controlledInvoiceNumber ?? this.controlledInvoiceNumber,
      traderSystemInvoiceNumber: traderSystemInvoiceNumber ?? this.traderSystemInvoiceNumber,
      dateInvoice: dateInvoice ?? this.dateInvoice,
      supplier: supplier ?? this.supplier,
      totalAmount: totalAmount ?? this.totalAmount,
      vatRate: vatRate ?? this.vatRate,
      netAmount: netAmount ?? this.netAmount,
      currency: currency ?? this.currency,
      category: category ?? this.category,
      mPesaReference: mPesaReference ?? this.mPesaReference,
      notes: notes ?? this.notes,
    );
  }

  @override
  String toString() {
    return 'Receipt(controlledInvoiceNumber: $controlledInvoiceNumber, traderSystemInvoiceNumber: $traderSystemInvoiceNumber, dateInvoice: $dateInvoice, supplier: $supplier, totalAmount: $totalAmount, vatRate: $vatRate, netAmount: $netAmount, currency: $currency, category: $category, mPesaReference: $mPesaReference, notes: $notes)';
  }
}
