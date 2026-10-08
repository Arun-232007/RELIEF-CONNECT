import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/sync_queue_table.dart';

part 'sync_queue_dao.g.dart';

@DriftAccessor(tables: [SyncQueue])
class SyncQueueDao extends DatabaseAccessor<AppDatabase>
    with _$SyncQueueDaoMixin {
  SyncQueueDao(super.db);

  /// Add a new item to the offline sync queue.
  Future<void> addToQueue(SyncQueueCompanion item) async {
    await into(syncQueue).insert(item);
  }

  /// Get all items waiting to be synchronized.
  Future<List<SyncQueueData>> getPendingItems() {
    return (select(syncQueue)
          ..where((tbl) => tbl.status.equals('pending_sync'))
          ..orderBy([
            (tbl) => OrderingTerm.asc(tbl.createdAt),
          ]))
        .get();
  }

  /// Get all failed items that can be retried.
  Future<List<SyncQueueData>> getFailedItems() {
    return (select(syncQueue)
          ..where((tbl) => tbl.status.equals('failed'))
          ..orderBy([
            (tbl) => OrderingTerm.asc(tbl.createdAt),
          ]))
        .get();
  }

  /// Mark an item as currently syncing.
  Future<void> markSyncing(String id) async {
    await (update(syncQueue)..where((tbl) => tbl.id.equals(id))).write(
      SyncQueueCompanion(
        status: const Value('syncing'),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  /// Mark an item as successfully synchronized.
  Future<void> markSynced(String id) async {
    await (update(syncQueue)..where((tbl) => tbl.id.equals(id))).write(
      SyncQueueCompanion(
        status: const Value('synced'),
        updatedAt: Value(DateTime.now()),
        lastError: const Value(null),
      ),
    );
  }

  /// Mark an item as failed and increase retry count.
  Future<void> markFailed(String id, String error) async {
    final item = await (select(syncQueue)
          ..where((tbl) => tbl.id.equals(id)))
        .getSingleOrNull();

    if (item == null) return;

    await (update(syncQueue)..where((tbl) => tbl.id.equals(id))).write(
      SyncQueueCompanion(
        status: const Value('failed'),
        retryCount: Value(item.retryCount + 1),
        lastError: Value(error),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  /// Delete a successfully synchronized item.
  Future<int> deleteSyncedItem(String id) {
    return (delete(syncQueue)..where((tbl) => tbl.id.equals(id))).go();
  }

  /// Get one queue item by ID.
  Future<SyncQueueData?> getById(String id) {
    return (select(syncQueue)
          ..where((tbl) => tbl.id.equals(id)))
        .getSingleOrNull();
  }

  /// Watch pending queue items.
  Stream<List<SyncQueueData>> watchPendingItems() {
    return (select(syncQueue)
          ..where((tbl) => tbl.status.equals('pending_sync'))
          ..orderBy([
            (tbl) => OrderingTerm.asc(tbl.createdAt),
          ]))
        .watch();
  }
}