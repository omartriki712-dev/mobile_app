import 'package:drift/drift.dart';
import './category_table.dart'; // Import CategoryTable for foreign key reference
import './supplier_table.dart'; // Import SupplierTable for foreign key reference

@DataClassName('InvoiceData')
class InvoiceTable extends Table {
  // Make controlledInvoiceNumber the primary key and auto-incrementing
  IntColumn get controlledInvoiceNumber => integer().named('id').autoIncrement()();
  
  IntColumn get traderSystemInvoiceNumber => integer().nullable()();
  DateTimeColumn get dateInvoice => dateTime()();

  // Foreign key to SupplierTable
  IntColumn get supplierId => integer().references(
    SupplierTable,
      #id,
      // Reference the table definition class directly
    onDelete: KeyAction.cascade
  )();
  
  // Foreign key to CategoryTable
  IntColumn get categoryId => integer().references(
    CategoryTable,
      #id,// Reference the table definition class directly
    onDelete: KeyAction.cascade
  )();

  RealColumn get totalAmount => real()();
  RealColumn get vatRate => real()();
  RealColumn get netAmount => real()();
  TextColumn get currency => text()();
  TextColumn get mPesaReference => text()();
  TextColumn get notes => text().nullable()();

  // Override primaryKey to explicitly use controlledInvoiceNumber as the primary key
  @override
  Set<Column> get primaryKey => {controlledInvoiceNumber};
}
