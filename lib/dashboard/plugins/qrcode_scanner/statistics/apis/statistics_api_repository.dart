import 'package:mobile_app/dashboard/plugins/qrcode_scanner/apis/category_api_repository.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/apis/invoice_api_repository.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/apis/supplier_api_repository.dart';
import 'package:mobile_app/schema/statistics.dart';

/// Coordinates the existing domain repositories for statistics queries.
class StatisticsApiRepository {
  final InvoiceApiRepository invoices;
  final SupplierApiRepository suppliers;
  final CategoryApiRepository categories;

  const StatisticsApiRepository({
    required this.invoices,
    required this.suppliers,
    required this.categories,
  });

  Future<List<int>> getYearsWithData() => invoices.getYearsWithData();

  Future<Map<String, dynamic>> getGlobalStatistics(int year) async {
    final records = await invoices.listAll();
    const monthNames = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December',
    ];
    final monthsTotal = <String, double>{for (final m in monthNames) m: 0};
    final monthsNet   = <String, double>{for (final m in monthNames) m: 0};
    final monthsVat   = <String, double>{for (final m in monthNames) m: 0};
    var totalAmount = 0.0;
    var netAmount   = 0.0;
    var totalVat    = 0.0;

    for (final invoice in records.where(
      (invoice) => invoice.dateInvoice.year == year,
    )) {
      totalAmount += invoice.totalAmount;
      netAmount   += invoice.netAmount;
      totalVat    += invoice.vat;
      final month = monthNames[invoice.dateInvoice.month - 1];
      monthsTotal[month] = monthsTotal[month]! + invoice.totalAmount;
      monthsNet[month]   = monthsNet[month]!   + invoice.netAmount;
      monthsVat[month]   = monthsVat[month]!   + invoice.vat;
    }

    return {
      'totalAmount': totalAmount,
      'netAmount':   netAmount,
      'totalVat':    totalVat,
      'months':      monthsTotal,
      'monthsNet':   monthsNet,
      'monthsVat':   monthsVat,
    };
  }

  Future<List<CategoryOrSupplierExpense>> getSupplierExpenses(int year) =>
      suppliers.expenseStatistics(params: {'year': year});

  Future<List<CategoryOrSupplierExpense>> getCategoryExpenses(int year) =>
      categories.expenseStatistics(params: {'year': year});

  Future<String> exportInvoices(String currency, String type) =>
      invoices.exportInvoices(currency, type);
}
