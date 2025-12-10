import 'package:drift/drift.dart';
import 'package:flutter/cupertino.dart';
import 'package:mobile_app/screens/list_scanned_data_screen.dart';

import '../data/db/app_database.dart';
import '../data/api/invoice_api_repository.dart';
import '../data/db/daos/invoice_dao.dart';
import '../schema/receipt.dart'; // Assuming Receipt is the model for invoices
import 'network_service.dart';
import '../data/db/tables/invoice_table.dart' show InvoiceData;
import '../schema/category.dart';
import '../schema/supplier.dart';
import '../data/db/daos/category_dao.dart'; // Needed for fetching names
import '../data/db/daos/supplier_dao.dart'; // Needed for fetching names
import 'auth_service.dart'; // Import AuthService to get token

class InvoiceService {
  final InvoiceApiRepository apiRepo;
  /*final InvoiceDao invoiceDao;
  final CategoryDao categoryDao; // Needed for fetching category names
  final SupplierDao supplierDao; // Needed for fetching supplier names
  final AuthService authService; // Added AuthService
*/
  InvoiceService({
    required this.apiRepo,
  });

/*
  // Helper to convert Receipt to InvoiceTableCompanion
  Future<InvoiceTableCompanion> _toInvoiceCompanion(Receipt receipt) async {
*/
/*
    // Fetch IDs from DAOs based on names
    final category = await categoryDao.getCategoryByName(receipt.category.name);
    final supplier = await supplierDao.getSupplierByName(receipt.supplier.name);
*//*


    return InvoiceTableCompanion.insert(
      id: driftworthy(receipt.controlledInvoiceNumber), // Assuming controlledInvoiceNumber is unique and can be used as ID if no other ID is available for offline creation.
      controlledInvoiceNumber: driftworthy(receipt.controlledInvoiceNumber),
      traderSystemInvoiceNumber: driftworthy(receipt.traderSystemInvoiceNumber),
      dateInvoice: driftworthy(receipt.dateInvoice),
      supplierId: driftworthy(supplier?.id), // Use the fetched supplier ID
      totalAmount: driftworthy(receipt.totalAmount),
      vatRate: driftworthy(receipt.vatRate),
      netAmount: driftworthy(receipt.netAmount),
      currency: driftworthy(receipt.currency),
      categoryId: driftworthy(category?.id), // Use the fetched category ID
      mPesaReference: driftworthy(receipt.mPesaReference),
      notes: driftworthy(receipt.notes),
    );
  }
*/

/*
  // Helper to convert InvoiceData from DB to Receipt, fetching names using IDs
  Future<Receipt> _toReceipt(ReceiptData invoiceData) async {
    final category = await categoryDao.getCategoryById(invoiceData.categoryId);
    final supplier = await supplierDao.getSupplierById(invoiceData.supplierId);

    return Receipt(
      controlledInvoiceNumber: invoiceData.controlledInvoiceNumber,
      traderSystemInvoiceNumber: invoiceData.traderSystemInvoiceNumber,
      dateInvoice: invoiceData.dateInvoice,
      supplier: invoiceData.supplier != null ? Supplier.fromJson(invoiceData.supplier),
      totalAmount: invoiceData.totalAmount,
      vatRate: invoiceData.vatRate,
      netAmount: invoiceData.netAmount,
      currency: invoiceData.currency,
      category: Category(id: invoiceData.categoryId, name: category?.name ?? 'Uncategorized'),
      mPesaReference: invoiceData.mPesaReference,
      notes: invoiceData.notes,
    );
  }
*/

  // ------------------------------------------------------------
  // INTERNAL METHOD: Sync local → remote and clear local DB
  // ------------------------------------------------------------
/*
  Future<void> syncAllLocalToServer() async {
    final isOnline = await NetworkService.isOnline();
    if (!isOnline) return;

    final accessToken = await authService.getToken();
    if (accessToken == null) {
      print("Warning: No access token found for syncing local invoices.");
      return;
    }

    // 1. Get all local invoices
    final localInvoices = await invoiceDao.getAllInvoices();

    // 2. Push to API
    for (final invoiceData in localInvoices) {
      final receipt = await _toReceipt(invoiceData);
      try {
        await apiRepo.create(receipt, accessToken: accessToken);
      } catch (e) {
        debugPrint('Error syncing invoice ${invoiceData.id ?? invoiceData.controlledInvoiceNumber}: $e');
      }
    }

    // 3. Clear local DB after successful sync
    await invoiceDao.clearAll();
  }
*/

  // ------------------------------------------------------------
  // GET LIST
  // ------------------------------------------------------------
  Future<List<Receipt>> getInvoices() async {
    final isOnline = await NetworkService.isOnline();

    if (isOnline) {
      // Sync local data to server if online
      // Fetch from API
      /*final accessToken = await authService.getToken();
      if (accessToken == null) {
        // Fallback to offline if no token, or throw error based on UX needs
        debugPrint("Warning: No access token found for fetching invoices online. Falling back to offline.");
        final invoiceDataList = await invoiceDao.getAllInvoices();
        return Future.wait(invoiceDataList.map((data) async => await _toReceipt(data)));
      }*/
      return await apiRepo.list();
    } else {
      // Offline mode: fetch from local DB
      final invoiceDataList = await invoiceDao.getAllInvoices();
      return Future.wait(invoiceDataList.map((data) async => await _toReceipt(data)));
    }
  }

  // ------------------------------------------------------------
  // GET BY ID
  // ------------------------------------------------------------
  Future<Receipt?> getInvoice(int id) async {
    final isOnline = await NetworkService.isOnline();
    if (isOnline) {
      // Sync before fetching by ID if online
      await syncAllLocalToServer();
      final accessToken = await authService.getToken();
      if (accessToken == null) {
        print("Warning: No access token found for fetching invoice online. Falling back to offline.");
        final invoiceData = await invoiceDao.getInvoiceById(id);
        return invoiceData != null ? await _toReceipt(invoiceData) : null;
      }
      return await apiRepo.getById(id, accessToken: accessToken);
    } else {
      // Offline mode: fetch from local DB
      final invoiceData = await invoiceDao.getInvoiceById(id);
      return invoiceData != null ? await _toReceipt(invoiceData) : null;
    }
  }

  // ------------------------------------------------------------
  // CREATE
  // ------------------------------------------------------------
  Future<Receipt?> createInvoice(Receipt receipt) async {
    final isOnline = await NetworkService.isOnline();

    if (isOnline) {
      await syncAllLocalToServer();
      final accessToken = await authService.getToken();
      if (accessToken == null) {
        print("Warning: No access token found for creating invoice online. Saving offline.");
        final invoiceCompanion = await _toInvoiceCompanion(receipt);
        await invoiceDao.insertInvoice(invoiceCompanion);
        return receipt;
      }
      return await apiRepo.create(receipt, accessToken: accessToken);
    } else {
      // Save locally for later sync
      final invoiceCompanion = await _toInvoiceCompanion(receipt);
      await invoiceDao.insertInvoice(invoiceCompanion);
      // Return the receipt, acknowledging that the ID might be a local placeholder
      return receipt;
    }
  }

  // ------------------------------------------------------------
  // UPDATE
  // ------------------------------------------------------------
  Future<Receipt?> updateInvoice(Receipt receipt) async {
    final isOnline = await NetworkService.isOnline();

    if (isOnline) {
      await syncAllLocalToServer();
      final accessToken = await authService.getToken();
      if (accessToken == null) {
        print("Warning: No access token found for updating invoice online. Updating offline.");
        final localId = receipt.controlledInvoiceNumber;
        if (localId != null) {
          final invoiceCompanion = await _toInvoiceCompanion(receipt);
          final updatedCompanion = invoiceCompanion.copyWithExisting(id: Value(localId));
          await invoiceDao.updateInvoice(updatedCompanion);
        } else {
          print("Warning: Cannot update invoice offline without a known local ID (controlledInvoiceNumber).");
        }
        return receipt;
      }
      return await apiRepo.update(receipt, accessToken: accessToken);
    } else {
      // Update local record
      final localId = receipt.controlledInvoiceNumber;
      if (localId != null) {
        final invoiceCompanion = await _toInvoiceCompanion(receipt);
        final updatedCompanion = invoiceCompanion.copyWithExisting(id: Value(localId));
        await invoiceDao.updateInvoice(updatedCompanion);
      } else {
        print("Warning: Cannot update invoice offline without a known local ID (controlledInvoiceNumber).");
      }
      return receipt;
    }
  }

  // ------------------------------------------------------------
  // DELETE
  // ------------------------------------------------------------
  Future<void> deleteInvoice(int id) async {
    final isOnline = await NetworkService.isOnline();

    if (isOnline) {
      await syncAllLocalToServer();
      final accessToken = await authService.getToken();
      if (accessToken == null) {
        print("Warning: No access token found for deleting invoice online. Deleting offline.");
        await invoiceDao.deleteInvoice(id);
        return;
      }
      await apiRepo.delete(id, accessToken: accessToken);
    } else {
      // Delete local record
      await invoiceDao.deleteInvoice(id);
    }
  }

}

// Helper to make values compatible with Drift's Value types
Value<T?> driftworthy<T>(T? value) {
  return Value(value);
}
