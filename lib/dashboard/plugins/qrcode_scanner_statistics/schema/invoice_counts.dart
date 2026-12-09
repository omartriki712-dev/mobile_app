import 'package:mobile_app/schema/serializer_utils.dart';

class InvoiceCountPerDate {
  final DateTime dateInvoice;
  final int invoiceCount;

  const InvoiceCountPerDate({
    required this.dateInvoice,
    required this.invoiceCount,
  });

  factory InvoiceCountPerDate.fromJson(Map<String, dynamic> json) {
    final date = asDateTime(json['date_invoice']);
    final count = asInt(json['invoice_count']);
    if (date == null || count == null) {
      throw const FormatException('Expected date_invoice and invoice_count.');
    }
    return InvoiceCountPerDate(dateInvoice: date, invoiceCount: count);
  }

  Map<String, dynamic> toJson() => {
    'date_invoice': dateInvoice.toIso8601String().split('T').first,
    'invoice_count': invoiceCount,
  };
}

class InvoiceCountPerMonth {
  final int month;
  final int invoiceCount;

  const InvoiceCountPerMonth({required this.month, required this.invoiceCount});

  factory InvoiceCountPerMonth.fromJson(Map<String, dynamic> json) {
    final month = asInt(json['month']);
    final count = asInt(json['invoice_count']);
    if (month == null || count == null) {
      throw const FormatException('Expected month and invoice_count.');
    }
    return InvoiceCountPerMonth(month: month, invoiceCount: count);
  }

  Map<String, dynamic> toJson() => {
    'month': month,
    'invoice_count': invoiceCount,
  };
}
