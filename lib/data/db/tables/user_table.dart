import 'package:drift/drift.dart';

@DataClassName('UserData')
class UserTable extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get firstname => text()();
  TextColumn get lastname => text()();
  TextColumn get email => text().unique()();
  TextColumn get password => text()();
  BoolColumn get isConnected => boolean().withDefault(const Constant(false))();
}
