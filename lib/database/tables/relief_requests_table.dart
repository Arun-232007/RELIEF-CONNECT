import 'package:drift/drift.dart';

class ReliefRequests extends Table {
  TextColumn get id => text()();

  TextColumn get reportedBy => text().nullable()();

  TextColumn get category => text()();

  TextColumn get description => text().nullable()();

  RealColumn get latitude => real().nullable()();

  RealColumn get longitude => real().nullable()();

  TextColumn get pincode => text().nullable()();

  TextColumn get photoUrl => text().nullable()();

  TextColumn get status => text()();

  TextColumn get urgency => text()();

  TextColumn get source =>
      text().withDefault(const Constant('app'))();

  TextColumn get isDuplicateOf => text().nullable()();

  DateTimeColumn get createdAt => dateTime()();

  DateTimeColumn get syncedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}