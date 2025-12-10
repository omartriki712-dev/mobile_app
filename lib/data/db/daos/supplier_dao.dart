import 'package:drift/drift.dart';
import '../tables/supplier_table.dart';
import '../../../schema/supplier.dart';
import '../app_database.dart';
part 'supplier_dao.g.dart';

@DriftAccessor(tables: [SupplierTable])
class SupplierDao extends DatabaseAccessor<AppDatabase>
    with _$SupplierDaoMixin {
  final AppDatabase db;

  SupplierDao(this.db) : super(db);

  Future<int> insertSupplier(SupplierTableCompanion entry) async {
    return into(supplierTable).insert(entry);
  }

  // 🔹 Read all
  Future<List<Supplier>> getAllSuppliers() async {
    final rows = await select(supplierTable).get();
    return rows.map((row) => Supplier(id: row.id, name: row.name)).toList();
  }

  // 🔹 Read by ID
  Future<Supplier?> getSupplierById(int id) async {
    final query = await (select(
      supplierTable,
    )..where((tbl) => tbl.id.equals(id))).getSingleOrNull();
    if (query == null) return null;
    return Supplier(id: query.id, name: query.name);
  }

  // 🔹 Update
  Future<bool> updateSupplier(Supplier category) async {
    return update(supplierTable).replace(
      SupplierTableCompanion(
        id: Value(category.id!),
        name: Value(category.name),
      ),
    );
  }

  // 🔹 Delete
  Future<int> deleteSupplier(int id) async {
    return (delete(supplierTable)..where((tbl) => tbl.id.equals(id))).go();
  }

  Future<void> clearAll() async {}
}
