import 'package:drift/drift.dart';

class Users extends Table {
  TextColumn get id => text()();

  TextColumn get name => text()();

  TextColumn get phoneNumber => text().unique()();

  TextColumn get email => text().nullable().unique()();

  TextColumn get role => text()();

  TextColumn get preferredLanguage =>
      text().withDefault(const Constant('en'))();

  BoolColumn get isActive =>
      boolean().withDefault(const Constant(true))();

  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}