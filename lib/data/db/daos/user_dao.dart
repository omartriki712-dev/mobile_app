import 'package:drift/drift.dart';
import 'package:mobile_app/data/db/app_database.dart';
import 'package:mobile_app/data/db/tables/user_table.dart';

part 'user_dao.g.dart';

@DriftAccessor(tables: [UserTable])
class UserDao extends DatabaseAccessor<AppDatabase> with _$UserDaoMixin {
  UserDao(super.db);

  Future<void> saveUser(UserTableCompanion user) =>
      into(userTable).insert(user);
  Future<UserData?> getUserByEmail(String email) =>
      (select(userTable)..where((u) => u.email.equals(email))).getSingleOrNull();
  Future<void> updateUser(UserData user) => update(userTable).replace(user);
}
