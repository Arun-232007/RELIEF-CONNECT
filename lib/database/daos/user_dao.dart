import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/users_table.dart';

part 'user_dao.g.dart';

@DriftAccessor(tables: [Users])
class UserDao extends DatabaseAccessor<AppDatabase> with _$UserDaoMixin {
  UserDao(super.db);

  /// Get the single locally cached user record (the signed-in user).
  /// Offline-first apps like this one only ever cache the current
  /// user's own row, not a full user table.
  Future<User?> getCurrentUser() {
    return select(users).getSingleOrNull();
  }

  Stream<User?> watchCurrentUser() {
    return select(users).watchSingleOrNull();
  }

  Future<User?> getUserById(String id) {
    return (select(users)..where((tbl) => tbl.id.equals(id)))
        .getSingleOrNull();
  }

  Future<void> upsertUser(UsersCompanion user) async {
    await into(users).insertOnConflictUpdate(user);
  }

  Future<void> updatePreferredLanguage(String id, String language) async {
    await (update(users)..where((tbl) => tbl.id.equals(id))).write(
      UsersCompanion(preferredLanguage: Value(language)),
    );
  }

  Future<void> clearUser() async {
    await delete(users).go();
  }
}
