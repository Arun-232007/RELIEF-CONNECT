import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'tables/alerts_table.dart';
import 'tables/assignments_table.dart';
import 'tables/hospitals_table.dart';
import 'tables/locations_table.dart';
import 'tables/notifications_table.dart';
import 'tables/relief_centres_table.dart';
import 'tables/relief_requests_table.dart';
import 'tables/shelters_table.dart';
import 'tables/sync_queue_table.dart';
import 'tables/users_table.dart';

import 'daos/notification_dao.dart';
import 'daos/relief_request_dao.dart';
import 'daos/sync_queue_dao.dart';
import 'daos/user_dao.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    Users,
    ReliefRequests,
    Assignments,
    Locations,
    Shelters,
    Hospitals,
    ReliefCentres,
    Alerts,
    Notifications,
    SyncQueue,
  ],
  daos: [
    ReliefRequestDao,
    SyncQueueDao,
    NotificationDao,
    UserDao,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase()
      : super(
          driftDatabase(
            name: 'relief_connect',
            web: DriftWebOptions(
              sqlite3Wasm: Uri.parse('sqlite3.wasm'),
              driftWorker: Uri.parse('drift_worker.dart.js'),
            ),
          ),
        );

  @override
  int get schemaVersion => 1;
}