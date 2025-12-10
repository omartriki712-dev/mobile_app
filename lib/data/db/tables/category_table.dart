import 'package:drift/drift.dart';

class CategoryTable extends Table {
  @override
  String get tableName => 'categories';
  IntColumn get id => integer().autoIncrement()();  // Primary Key
  TextColumn get name => text()();                  // Required field
}
