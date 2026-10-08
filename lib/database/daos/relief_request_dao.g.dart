// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'relief_request_dao.dart';

// ignore_for_file: type=lint
mixin _$ReliefRequestDaoMixin on DatabaseAccessor<AppDatabase> {
  $ReliefRequestsTable get reliefRequests => attachedDatabase.reliefRequests;
  ReliefRequestDaoManager get managers => ReliefRequestDaoManager(this);
}

class ReliefRequestDaoManager {
  final _$ReliefRequestDaoMixin _db;
  ReliefRequestDaoManager(this._db);
  $$ReliefRequestsTableTableManager get reliefRequests =>
      $$ReliefRequestsTableTableManager(
          _db.attachedDatabase, _db.reliefRequests);
}
