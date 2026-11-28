import 'package:mobile_app/dashboard/plugins/qrcode_scanner/schema/supplier_or_category.dart';

import '../../../../schema/serializer_utils.dart';

class Expense {
  final int id;
  final DateTime date;
  final double totalAmount;
  final double netAmount;
  final double vat;
  final SupplierOrCategory? supplier;
  final SupplierOrCategory? category;
  final Map<String, dynamic>? employee;

  const Expense({
    required this.id,
    required this.date,
    required this.totalAmount,
    required this.netAmount,
    required this.vat,
    this.supplier,
    this.category,
    this.employee,
  });

  factory Expense.fromJson(Map<String, dynamic> json) {
    final id = asInt(json['id']);
    final date = asDateTime(json['date']);
    final totalAmount = asDouble(
      jsonValue(json, 'total_amount', 'totalAmount'),
    );
    final netAmount = asDouble(jsonValue(json, 'net_amount', 'netAmount'));
    final vat = asDouble(json['vat']);
    if (id == null ||
        date == null ||
        totalAmount == null ||
        netAmount == null ||
        vat == null) {
      throw const FormatException(
        'Expense is missing required id, date, or amount fields.',
      );
    }
    return Expense(
      id: id,
      date: date,
      totalAmount: totalAmount,
      netAmount: netAmount,
      vat: vat,
      supplier: _relatedEntity(json['supplier']),
      category: _relatedEntity(json['category']),
      employee: _asMap(json['employee']),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'date': date.toIso8601String().split('T').first,
    'total_amount': totalAmount,
    'net_amount': netAmount,
    'vat': vat,
    'supplier': supplier?.toJson(),
    'category': category?.toJson(),
    'employee': employee,
  };
}

SupplierOrCategory? _relatedEntity(dynamic value) {
  if (value == null) return null;
  if (value is! Map) {
    throw const FormatException('Expected supplier/category to be an object.');
  }
  return SupplierOrCategory.fromJson(Map<String, dynamic>.from(value));
}

Map<String, dynamic>? _asMap(dynamic value) {
  if (value == null) return null;
  if (value is! Map) {
    throw const FormatException('Expected employee to be an object.');
  }
  return Map<String, dynamic>.from(value);
}
