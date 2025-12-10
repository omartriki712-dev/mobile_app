import 'package:drift/drift.dart';
import 'supplier_table.dart';
import 'category_table.dart';

class ReceiptTable extends Table {
  @override
  String get tableName => 'receipts';

  IntColumn get id => integer().autoIncrement()(); // Auto-increment primary key
  IntColumn get controlledInvoiceNumber => integer().nullable()();
  IntColumn get traderSystemInvoiceNumber => integer().nullable()();
  DateTimeColumn get dateInvoice => dateTime()();

  IntColumn get supplierId => integer().references(SupplierTable, #id)();
  IntColumn get categoryId => integer().references(CategoryTable, #id)();

  RealColumn get totalAmount => real()();
  RealColumn get vatRate => real()();
  RealColumn get netAmount => real()();

  TextColumn get currency => text()();
  TextColumn get mPesaReference => text()();
  TextColumn get notes => text().nullable()();
}
