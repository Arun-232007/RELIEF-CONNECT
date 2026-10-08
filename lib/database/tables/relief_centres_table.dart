import 'package:drift/drift.dart';

class ReliefCentres extends Table {
  TextColumn get id => text()();

  TextColumn get name => text()();

  RealColumn get latitude => real()();

  RealColumn get longitude => real()();

  IntColumn get capacity => integer().nullable()();

  TextColumn get contactNumber => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}