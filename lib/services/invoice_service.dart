import '../data/api/invoice_api_repository.dart';
import '../schema/receipt.dart'; // Assuming Receipt is the model for invoices
import 'network_service.dart';

class InvoiceService {
  InvoiceApiRepository apiRepo;

  InvoiceService({required this.apiRepo});

  Future<List<Receipt>> getInvoices() async {
    final isOnline = await NetworkService.isOnline();

    if (isOnline) {
      return await apiRepo.list();
    } else {
      return [];
    }
  }


  Future<List<Receipt>> getExpenses() async {
    final isOnline = await NetworkService.isOnline();

    if (isOnline) {
      return await apiRepo.list();
    } else {
      return [];
    }
  }

  // ------------------------------------------------------------
  // GET BY ID
  // ------------------------------------------------------------
  Future<Receipt?> getInvoice(int id) async {
    final isOnline = await NetworkService.isOnline();
    if (isOnline) {
      return await apiRepo.getById(id);
    } else {
      // Offline mode: fetch from local DB
      return null;
    }
  }

  // ------------------------------------------------------------
  // CREATE
  // ------------------------------------------------------------
  Future<Map<String, dynamic>?> createInvoice(Receipt receipt) async {
    final isOnline = await NetworkService.isOnline();
    if (isOnline) {
      return await apiRepo.create(receipt);
    } else {
      return null;
    }
  }

  // ------------------------------------------------------------
  // UPDATE
  // ------------------------------------------------------------
  Future<Map<String, dynamic>?> updateInvoice(Receipt receipt) async {
    final isOnline = await NetworkService.isOnline();
    if (isOnline) {
      return await apiRepo.update(receipt);
    } else {
      return null;
    }
  }

  // ------------------------------------------------------------
  // DELETE
  // ------------------------------------------------------------
  Future<void> deleteInvoice(int id) async {
    final isOnline = await NetworkService.isOnline();
    if (isOnline) {
      await apiRepo.delete(id);
    } else {}
  }

  Future<Map<String, dynamic>?>? getFormMetadata() async {
    final isOnline = await NetworkService.isOnline();
    if (isOnline) {
      return await apiRepo.getFormMetaData();
    } else {
      return null;
    }
  }

  Future<Map<String, dynamic>> getGlobalStats(int selectedYear) async {
    final isOnline = await NetworkService.isOnline();
    if (isOnline) {
      return await apiRepo.getGlobalStatistics(params: {'year': selectedYear});
    } else {
      return {};
    }
  }

  Future<Map<String, dynamic>> getVatReport(
      {int? year, int? month, int? quarter}) async {
    final isOnline = await NetworkService.isOnline();
    if (isOnline) {
      return await apiRepo.getVatReport(
          year: year, month: month, quarter: quarter);
    } else {
      return {};
    }
  }
}
