import 'package:mobile_app/dashboard/plugins/qrcode_scanner/apis/category_api_repository.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/apis/invoice_api_repository.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/apis/supplier_api_repository.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner_statistics/actions/expenses_api_repository.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner_statistics/schema/year_statistics.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner_statistics/schema/statistics.dart';

/// Coordinates the existing domain repositories for statistics queries.
class StatisticsApiRepository {
  final InvoiceApiRepository invoices;
  final ExpensesApiRepository expenses;
  final SupplierApiRepository suppliers;
  final CategoryApiRepository categories;

  const StatisticsApiRepository({
    required this.invoices,
    required this.expenses,
    required this.suppliers,
    required this.categories,
  });

  Future<List<int>> getYearsWithData() async {
    final records = await expenses.getExpenseTotalsPerYear();
    final years = records.map((record) => record.dateYear).toSet().toList()
      ..sort((a, b) => b.compareTo(a));
    return years;
  }

  Future<Map<String, dynamic>> getGlobalStatistics(int year) async {
    final perYearFuture = expenses.getExpenseTotalsPerYear();
    final perMonthFuture = expenses.getExpenseTotalsPerMonth(year);
    final records = await perYearFuture;
    final monthlyRecords = await perMonthFuture;
    final yearStatistics = records.where((record) => record.dateYear == year);
    final yearRecord = yearStatistics.isEmpty ? null : yearStatistics.first;
    final monthNames = kMonthNames;
    final monthsTotal = <String, double>{for (final m in monthNames) m: 0};
    final monthsNet = <String, double>{for (final m in monthNames) m: 0};
    final monthsVat = <String, double>{for (final m in monthNames) m: 0};

    for (final record in monthlyRecords) {
      final month = int.tryParse(record.dateMonth);
      if (month == null || month < 1 || month > 12) {
        throw FormatException(
          'Expected expense statistics month to be between 1 and 12; got ${record.dateMonth}.',
        );
      }
      final monthName = monthNames[month - 1];
      monthsTotal[monthName] = record.totalAmount ?? 0;
      monthsNet[monthName] = record.netAmount ?? 0;
      monthsVat[monthName] = record.vat ?? 0;
    }

    return {
      'totalAmount': yearRecord?.totalAmount ?? 0.0,
      'netAmount': yearRecord?.netAmount ?? 0.0,
      'totalVat': yearRecord?.vat ?? 0.0,
      'months': monthsTotal,
      'monthsNet': monthsNet,
      'monthsVat': monthsVat,
    };
  }

  Future<List<CategoryOrSupplierExpense>> getSupplierExpenses(int year) =>
      suppliers.expenseStatistics(params: {'year': year});

  Future<List<CategoryOrSupplierExpense>> getCategoryExpenses(int year) =>
      categories.expenseStatistics(params: {'year': year});

  Future<String> exportInvoices(String currency, String type) =>
      invoices.exportInvoices(currency, type);
}
