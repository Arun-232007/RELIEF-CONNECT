import 'dart:async';
import 'dart:convert';

import 'package:connectivity_plus/connectivity_plus.dart';

import '../database/app_database.dart';
import '../database/database_provider.dart';
import 'api_service.dart';

class SyncService {
  SyncService({
    AppDatabase? database,
    required this.apiService,
  }) : _database = database ?? DatabaseProvider.instance;

  final AppDatabase _database;
  final ApiService apiService;

  StreamSubscription<List<ConnectivityResult>>?
      _connectivitySubscription;

  bool _isSyncing = false;

  // ==========================================
  // START NETWORK LISTENER
  // ==========================================

  void start() {
    _connectivitySubscription =
        Connectivity().onConnectivityChanged.listen((results) async {
      final hasInternet = results.any(
        (result) => result != ConnectivityResult.none,
      );

      if (hasInternet) {
        print('INTERNET AVAILABLE');
        print('STARTING AUTOMATIC SYNC');

        await syncPendingItems();
      }
    });

    print('SYNC SERVICE STARTED');
  }

  // ==========================================
  // STOP NETWORK LISTENER
  // ==========================================

  Future<void> stop() async {
    await _connectivitySubscription?.cancel();

    _connectivitySubscription = null;

    print('SYNC SERVICE STOPPED');
  }

  // ==========================================
  // SYNC PENDING ITEMS
  // ==========================================

  Future<void> syncPendingItems() async {
    if (_isSyncing) {
      print('SYNC ALREADY RUNNING');
      return;
    }

    _isSyncing = true;

    print('================================');
    print('CHECKING PENDING OFFLINE REQUESTS');
    print('================================');

    try {
      final pendingItems =
          await _database.syncQueueDao.getPendingItems();

      print('PENDING ITEMS: ${pendingItems.length}');

      if (pendingItems.isEmpty) {
        print('NO ITEMS TO SYNC');
        return;
      }

      for (final item in pendingItems) {
        await _syncItem(item);
      }
    } catch (e) {
      print('SYNC ERROR: $e');
    } finally {
      _isSyncing = false;

      print('================================');
      print('SYNC PROCESS FINISHED');
      print('================================');
    }
  }

  // ==========================================
  // SYNC ONE ITEM
  // ==========================================

  Future<void> _syncItem(SyncQueueData item) async {
    try {
      print('================================');
      print('SYNCING ITEM');
      print('ID: ${item.id}');
      print('ENTITY: ${item.entityType}');
      print('OPERATION: ${item.operation}');
      print('================================');

      await _database.syncQueueDao.markSyncing(item.id);

      // ------------------------------------------
      // RELIEF REQUEST CREATE
      // ------------------------------------------

      if (item.entityType == 'relief_request' &&
          item.operation == 'create') {
        final decodedPayload = jsonDecode(item.payload);

        final payload =
            Map<String, dynamic>.from(decodedPayload as Map);

        print('OFFLINE PAYLOAD: $payload');

        // ------------------------------------------
        // SEND TO BACKEND SYNC ENDPOINT
        // ------------------------------------------

        final success = await apiService.syncRequests(
          deviceId: 'flutter-emulator',
          requests: [payload],
        );

        // ------------------------------------------
        // SUCCESS
        // ------------------------------------------

        if (success) {
          print('SYNC SUCCESS: ${item.id}');

          await _database.syncQueueDao.markSynced(item.id);
        }

        // ------------------------------------------
        // FAILURE
        // ------------------------------------------

        else {
          print('SYNC FAILED: ${item.id}');

          await _database.syncQueueDao.markFailed(
            item.id,
            'Server rejected the sync request',
          );
        }

        return;
      }

      // ------------------------------------------
      // UNKNOWN ITEM
      // ------------------------------------------

      print(
        'SYNC SKIPPED: Unsupported entity/operation '
        '${item.entityType}/${item.operation}',
      );
    } catch (e) {
      print('SYNC ITEM ERROR: ${item.id}');
      print('ERROR: $e');

      await _database.syncQueueDao.markFailed(
        item.id,
        e.toString(),
      );
    }
  }
}