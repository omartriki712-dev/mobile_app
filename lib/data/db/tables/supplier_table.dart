import 'package:drift/drift.dart';

class SupplierTable extends Table {
  @override
  String get tableName => 'suppliers';
  IntColumn get id => integer().autoIncrement()();  // Primary Key
  TextColumn get name => text()();                  // Required field
}
