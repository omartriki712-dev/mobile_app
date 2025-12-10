import 'package:drift/drift.dart';
import '../app_database.dart';
import '../tables/invoice_table.dart';
import '../tables/category_table.dart';
import '../tables/supplier_table.dart';

part 'invoice_dao.g.dart';

// Helper data class for joined results
class InvoiceWithDetails {
  final InvoiceData invoice;
  final CategoryData? category;
  final SupplierData? supplier;

  InvoiceWithDetails({
    required this.invoice,
    this.category,
    this.supplier,
  });
}

@DriftAccessor(tables: [InvoiceTable, CategoryTable, SupplierTable])
class InvoiceDao extends DatabaseAccessor<AppDatabase> with _$InvoiceDaoMixin {
  InvoiceDao(AppDatabase db) : super(db);

  // Get all invoices
  Future<List<InvoiceData>> getAllInvoices() => select(invoiceTable).get();

  // Get invoice by its primary key (controlledInvoiceNumber)
  Future<InvoiceData?> getInvoiceById(int id) =>
      (select(invoiceTable)..where((tbl) => tbl.controlledInvoiceNumber.equals(id))).getSingleOrNull();

  // Insert an invoice
  Future<int> insertInvoice(Insertable<InvoiceData> invoice) =>
      into(invoiceTable).insert(invoice);

  // Update an invoice. Requires the Insertable to have the primary key (controlledInvoiceNumber).
  Future<bool> updateInvoice(Insertable<InvoiceData> invoice) {
    return update(invoiceTable).replace(invoice);
  }

  // Delete an invoice by its primary key (controlledInvoiceNumber)
  Future<void> deleteInvoice(int id) =>
      (delete(invoiceTable)..where((tbl) => tbl.controlledInvoiceNumber.equals(id))).go();

  // Clear all invoices
  Future<void> clearAll() => delete(invoiceTable).go();

  // Stream of invoices with joined supplier and category data (for UI reactivity)
  Stream<List<InvoiceWithDetails>> getInvoicesWithDetailsStream() {
    final query = select(invoiceTable).join([
      leftOuterJoin(
        categoryTable,
        on: categoryTable.id.equalsExp(invoiceTable.categoryId),
      ),
      leftOuterJoin(
        supplierTable,
        on: supplierTable.id.equalsExp(invoiceTable.supplierId),
      ),
    ]);

    return query.map((row) {
      return InvoiceWithDetails(
        invoice: row.readTable(invoiceTable),
        category: row.readTableOrNull(categoryTable),
        supplier: row.readTableOrNull(supplierTable),
      );
    }).watch();
  }

  // One-time fetch for invoices with details
  Future<List<InvoiceWithDetails>> getInvoicesWithDetailsOnce() {
    final query = select(invoiceTable).join([
      leftOuterJoin(
        categoryTable,
        on: categoryTable.id.equalsExp(invoiceTable.categoryId),
      ),
      leftOuterJoin(
        supplierTable,
        on: supplierTable.id.equalsExp(invoiceTable.supplierId),
      ),
    ]);

    return query.map((row) {
      return InvoiceWithDetails(
        invoice: row.readTable(invoiceTable),
        category: row.readTableOrNull(categoryTable),
        supplier: row.readTableOrNull(supplierTable),
      );
    }).get();
  }
}
