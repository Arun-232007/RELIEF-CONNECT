import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/notifications_table.dart';

part 'notification_dao.g.dart';

@DriftAccessor(tables: [Notifications])
class NotificationDao extends DatabaseAccessor<AppDatabase>
    with _$NotificationDaoMixin {
  NotificationDao(super.db);

  Future<List<Notification>> getAllNotifications() {
    return (select(notifications)
          ..orderBy([
            (tbl) => OrderingTerm.desc(tbl.createdAt),
          ]))
        .get();
  }

  Stream<List<Notification>> watchNotifications() {
    return (select(notifications)
          ..orderBy([
            (tbl) => OrderingTerm.desc(tbl.createdAt),
          ]))
        .watch();
  }

  Future<Notification?> getNotificationById(String id) {
    return (select(notifications)
          ..where((tbl) => tbl.id.equals(id)))
        .getSingleOrNull();
  }

  Future<void> insertNotification(
    NotificationsCompanion notification,
  ) async {
    await into(notifications).insert(notification);
  }

  Future<void> markAsRead(String id) async {
    await (update(notifications)
          ..where((tbl) => tbl.id.equals(id)))
        .write(
      const NotificationsCompanion(
        isRead: Value(true),
      ),
    );
  }

  Future<void> markAllAsRead() async {
    await update(notifications).write(
      const NotificationsCompanion(
        isRead: Value(true),
      ),
    );
  }

  Future<int> deleteNotification(String id) {
    return (delete(notifications)
          ..where((tbl) => tbl.id.equals(id)))
        .go();
  }

  Future<List<Notification>> getUnreadNotifications() {
    return (select(notifications)
          ..where((tbl) => tbl.isRead.equals(false))
          ..orderBy([
            (tbl) => OrderingTerm.desc(tbl.createdAt),
          ]))
        .get();
  }
}