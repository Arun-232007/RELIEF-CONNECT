import 'package:drift/drift.dart';

class Locations extends Table {
  TextColumn get id => text()();

  TextColumn get name => text()();

  RealColumn get latitude => real()();

  RealColumn get longitude => real()();

  @override
  Set<Column> get primaryKey => {id};
}