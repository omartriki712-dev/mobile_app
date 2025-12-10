import 'package:drift/drift.dart';
import '../tables/category_table.dart';

import '../../../schema/category.dart';
import '../app_database.dart';
part 'category_dao.g.dart';

@DriftAccessor(tables: [CategoryTable])
class CategoryDao extends DatabaseAccessor<AppDatabase> with _$CategoryDaoMixin {
  final AppDatabase db;

  CategoryDao(this.db) : super(db);

  Future<int> insertCategory(CategoryTableCompanion entry) async {
    return into(categoryTable).insert(entry);
  }

  // 🔹 Read all
  Future<List<Category>> getAllCategories() async {
    final rows = await select(categoryTable).get();
    return rows
        .map((row) => Category(id: row.id, name: row.name))
        .toList();
  }

  // 🔹 Read by ID
  Future<Category?> getCategoryById(int id) async {
    final query = await (select(categoryTable)..where((tbl) => tbl.id.equals(id))).getSingleOrNull();
    if (query == null) return null;
    return Category(id: query.id, name: query.name);
  }

  // 🔹 Update
  Future<bool> updateCategory(Category category) async {
    return update(categoryTable).replace(CategoryTableCompanion(
      id: Value(category.id!),
      name: Value(category.name),
    ));
  }

  // 🔹 Delete
  Future<int> deleteCategory(int id) async {
    return (delete(categoryTable)..where((tbl) => tbl.id.equals(id))).go();
  }

  Future<void> replaceAll(List<Category> remote) async {}

  Future<void> clearAll() async {}
}
