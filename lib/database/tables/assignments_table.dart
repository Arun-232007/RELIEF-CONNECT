import 'package:drift/drift.dart';

class Assignments extends Table {
  TextColumn get id => text()();

  TextColumn get requestId => text()();

  TextColumn get volunteerId => text()();

  TextColumn get status =>
      text().withDefault(const Constant('accepted'))();

  DateTimeColumn get acceptedAt => dateTime()();

  DateTimeColumn get completedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}