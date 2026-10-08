import 'package:drift/drift.dart';

class Notifications extends Table {
  TextColumn get id => text()();

  TextColumn get userId => text()();

  TextColumn get title => text()();

  TextColumn get body => text()();

  BoolColumn get isRead =>
      boolean().withDefault(const Constant(false))();

  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}