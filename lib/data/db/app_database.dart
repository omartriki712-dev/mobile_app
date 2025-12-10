import 'dart:io';
import './daos/category_dao.dart';
import './daos/supplier_dao.dart';
import './daos/user_dao.dart';
import './daos/invoice_dao.dart'; // New import
import 'package:path_provider/path_provider.dart';
import 'package:drift/drift.dart';
import './tables/category_table.dart';
import './tables/supplier_table.dart';
import './tables/user_table.dart';
import './tables/invoice_table.dart'; // New import
import 'package:path/path.dart' as p;
import 'package:drift/native.dart';
part 'app_database.g.dart';

@DriftDatabase(
  tables: [CategoryTable, SupplierTable, UserTable, InvoiceTable], // Added InvoiceTable
  daos: [CategoryDao, SupplierDao, UserDao, InvoiceDao],
)
class AppDatabase extends _$AppDatabase {
  // <-- This will be generated
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 1;
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File(p.join(dir.path, 'app.db'));
    return NativeDatabase(file);
  });
}
