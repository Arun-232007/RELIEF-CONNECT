import 'dart:convert';

import 'package:drift/drift.dart';

import '../database/app_database.dart';
import '../database/database_provider.dart';
import '../database/daos/relief_request_dao.dart';
import '../database/daos/sync_queue_dao.dart';
import '../models/relief_request.dart' as model;

class ReliefRequestRepository {
  ReliefRequestRepository({
    AppDatabase? database,
  }) : _database = database ?? DatabaseProvider.instance;

  final AppDatabase _database;

  ReliefRequestDao get _requestDao => _database.reliefRequestDao;

  SyncQueueDao get _syncDao => _database.syncQueueDao;

  /// Convert RequestStatus enum to the backend status string.
  String _statusToString(dynamic status) {
    switch (status.toString().split('.').last) {
      case 'pending':
        return 'pending';
      case 'verified':
        return 'verified';
      case 'assigned':
        return 'assigned';
      case 'inProgress':
        return 'in_progress';
      case 'resolved':
        return 'resolved';
      case 'rejected':
        return 'rejected';
      default:
        return 'pending';
    }
  }

  /// Convert Priority enum to the backend urgency string.
  String _priorityToString(dynamic priority) {
    switch (priority.toString().split('.').last) {
      case 'low':
        return 'low';
      case 'medium':
        return 'medium';
      case 'high':
        return 'high';
      default:
        return 'medium';
    }
  }

  /// Save a relief request locally and add it to the offline sync queue.
  Future<void> createOfflineRequest(
    model.ReliefRequest request,
  ) async {
    await _requestDao.insertRequest(
      ReliefRequestsCompanion.insert(
        id: request.id,
        category: request.category,
        description: Value(request.description),
        latitude: Value(request.latitude),
        longitude: Value(request.longitude),
        pincode: Value(request.pincode),
        photoUrl: Value(request.photoUrl),
        status: _statusToString(request.status),
        urgency: _priorityToString(request.urgency),
        source: const Value('app'),
        reportedBy: Value(request.reportedBy),
        isDuplicateOf: Value(request.isDuplicateOf),
        createdAt: request.createdAt,
        syncedAt: const Value(null),
      ),
    );

    await _syncDao.addToQueue(
      SyncQueueCompanion.insert(
        id: '${request.id}_create',
        entityType: 'relief_request',
        entityId: request.id,
        operation: 'create',
        payload: jsonEncode(request.toJson()),
        status: const Value('pending_sync'),
        retryCount: const Value(0),
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
    );
  }

  /// Get all relief requests stored locally.
  Future<List<ReliefRequest>> getLocalRequests() {
    return _requestDao.getAllRequests();
  }

  /// Watch local relief requests for UI updates.
  Stream<List<ReliefRequest>> watchLocalRequests() {
    return _requestDao.watchAllRequests();
  }
}