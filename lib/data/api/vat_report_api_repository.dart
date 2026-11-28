import 'package:mobile_app/data/api/api_client.dart';
import 'package:mobile_app/data/api/utils.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/schema/receipt.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/schema/vat_report_item.dart';

class VatReportApiRepository {
  final ApiClient apiClient;

  VatReportApiRepository(this.apiClient);

  Future<List<VatReportItem>> getVatReport({
    required String type,
    required int year,
    int? month,
  }) async {
    final headers = await getHeaders();
    final response = await apiClient.get('/invoices', headers: headers);
    if (response is! Iterable) {
      throw const FormatException(
        'Expected invoices endpoint to return a list.',
      );
    }

    final invoices = response
        .map((item) => Receipt.fromJson(Map<String, dynamic>.from(item as Map)))
        .where((invoice) => invoice.dateInvoice.year == year);
    final groupedVat = <String, double>{};

    for (final invoice in invoices) {
      final date = invoice.dateInvoice;
      late final String label;
      switch (type) {
        case 'monthly':
          if (month != null && date.month != month) continue;
          label =
              '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
        case 'semester':
          final selectedSemester = ((month ?? date.month) - 1) ~/ 6;
          if ((date.month - 1) ~/ 6 != selectedSemester) continue;
          label = DateTime(
            date.year,
            date.month,
          ).toIso8601String().substring(0, 7);
        case 'yearly':
          label = DateTime(
            date.year,
            date.month,
          ).toIso8601String().substring(0, 7);
        default:
          throw ArgumentError.value(
            type,
            'type',
            'Unsupported VAT report type',
          );
      }
      groupedVat[label] = (groupedVat[label] ?? 0) + invoice.vat;
    }

    return groupedVat.entries
        .map((entry) => VatReportItem(month: entry.key, vat: entry.value))
        .toList()
      ..sort((a, b) => a.month.compareTo(b.month));
  }
}
