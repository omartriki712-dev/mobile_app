import 'package:mobile_app/dashboard/plugins/qrcode_scanner/apis/invoice_api_repository.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/pages/schema/invoice_page.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/schema/receipt.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner_statistics/schema/invoice_counts.dart';
import 'package:mobile_app/services/network_service.dart';

class InvoicesActions {
  final InvoiceApiRepository apiRepo;

  InvoicesActions({required this.apiRepo});

  Future<InvoicePage> getInvoices({
    Map<String, dynamic>? filter,
    int pageSize = 10,
    int currentPage = 1,
  }) async {
    if (!await NetworkService.isOnline()) {
      return InvoicePage(
        items: const [],
        currentPage: currentPage,
        pageSize: pageSize,
        hasMore: false,
      );
    }
    return apiRepo.getPage(
      filter: filter,
      pageSize: pageSize,
      currentPage: currentPage,
    );
  }

  Future<Receipt?> getInvoice(int id) async {
    if (!await NetworkService.isOnline()) return null;
    return apiRepo.getById(id);
  }

  Future<Map<String, dynamic>?> createInvoice(Receipt receipt) async {
    if (!await NetworkService.isOnline()) return null;
    return apiRepo.createInvoice(receipt);
  }

  Future<Map<String, dynamic>?> updateInvoice(Receipt receipt) async {
    if (!await NetworkService.isOnline()) return null;
    return apiRepo.updateInvoice(receipt);
  }

  Future<void> deleteInvoice(int id) async {
    if (await NetworkService.isOnline()) {
      await apiRepo.delete(id);
    }
  }

  Future<Map<String, dynamic>> getGlobalStats(int selectedYear) async {
    if (!await NetworkService.isOnline()) return {};

    final invoices = await apiRepo.listAll();
    const monthNames = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    final months = <String, double>{for (final name in monthNames) name: 0};
    var totalAmount = 0.0;
    var netAmount = 0.0;
    var totalVat = 0.0;

    for (final invoice in invoices.where(
      (invoice) => invoice.dateInvoice.year == selectedYear,
    )) {
      totalAmount += invoice.totalAmount;
      netAmount += invoice.netAmount;
      totalVat += invoice.vat;
      final monthName = monthNames[invoice.dateInvoice.month - 1];
      months[monthName] = months[monthName]! + invoice.totalAmount;
    }

    return {
      'totalAmount': totalAmount,
      'netAmount': netAmount,
      'totalVat': totalVat,
      'months': months,
    };
  }

  Future<List<int>> getYearsWithData() async {
    if (!await NetworkService.isOnline()) return [];
    return apiRepo.getYearsWithData();
  }

  Future<List<InvoiceCountPerDate>> getInvoiceCountsPerDate({
    Map<String, dynamic>? params,
  }) async {
    if (!await NetworkService.isOnline()) return [];
    return apiRepo.getInvoiceCountsPerDate(params: params);
  }

  Future<List<InvoiceCountPerMonth>> getInvoiceCountsPerMonth({
    Map<String, dynamic>? params,
  }) async {
    if (!await NetworkService.isOnline()) return [];
    return apiRepo.getInvoiceCountsPerMonth(params: params);
  }

  Future<String?> exportInvoices(String currency, String type) async {
    if (!await NetworkService.isOnline()) return null;
    return apiRepo.exportInvoices(currency, type);
  }
}
