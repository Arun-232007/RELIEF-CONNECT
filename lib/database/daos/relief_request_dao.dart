import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/relief_requests_table.dart';

part 'relief_request_dao.g.dart';

@DriftAccessor(tables: [ReliefRequests])
class ReliefRequestDao extends DatabaseAccessor<AppDatabase>
    with _$ReliefRequestDaoMixin {
  ReliefRequestDao(super.db);

  Future<List<ReliefRequest>> getAllRequests() {
    return select(reliefRequests).get();
  }

  Stream<List<ReliefRequest>> watchAllRequests() {
    return select(reliefRequests).watch();
  }

  Future<ReliefRequest?> getRequestById(String id) {
    return (select(reliefRequests)
          ..where((tbl) => tbl.id.equals(id)))
        .getSingleOrNull();
  }

  Future<void> insertRequest(ReliefRequestsCompanion request) async {
    await into(reliefRequests).insert(request);
  }

  Future<bool> updateRequest(ReliefRequestsCompanion request) {
    return update(reliefRequests).replace(request);
  }

  Future<int> deleteRequest(String id) {
    return (delete(reliefRequests)
          ..where((tbl) => tbl.id.equals(id)))
        .go();
  }

  Future<void> updateStatus(String id, String status) async {
    await (update(reliefRequests)
          ..where((tbl) => tbl.id.equals(id)))
        .write(
      ReliefRequestsCompanion(
        status: Value(status),
      ),
    );
  }

  Future<List<ReliefRequest>> getPendingRequests() {
    return (select(reliefRequests)
          ..where((tbl) => tbl.status.equals('pending')))
        .get();
  }
}