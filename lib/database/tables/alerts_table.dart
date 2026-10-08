import 'package:drift/drift.dart';

class Alerts extends Table {
  TextColumn get id => text()();

  TextColumn get title => text()();

  TextColumn get message => text()();

  TextColumn get severity =>
      text().withDefault(const Constant('info'))();

  TextColumn get zone => text().nullable()();

  TextColumn get publishedBy => text()();

  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}