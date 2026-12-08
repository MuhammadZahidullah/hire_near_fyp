import 'package:hire_near_fyp/features/notifications/domain/entities/notification_entity.dart';
import 'package:hire_near_fyp/features/notifications/domain/repositories/notification_repository.dart';

class WatchNotifications {
  final NotificationRepository _repo;
  WatchNotifications(this._repo);
  Stream<List<NotificationEntity>> call(String uid) => _repo.watchFor(uid);
}

class SendNotification {
  final NotificationRepository _repo;
  SendNotification(this._repo);
  Future<void> call(NotificationEntity notification) =>
      _repo.send(notification);
}

class MarkNotificationRead {
  final NotificationRepository _repo;
  MarkNotificationRead(this._repo);
  Future<void> call(String id) => _repo.markRead(id);
}

class MarkAllNotificationsRead {
  final NotificationRepository _repo;
  MarkAllNotificationsRead(this._repo);
  Future<void> call(List<String> ids) => _repo.markAllRead(ids);
}
