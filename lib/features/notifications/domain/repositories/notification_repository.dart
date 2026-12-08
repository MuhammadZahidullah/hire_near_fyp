import 'package:hire_near_fyp/features/notifications/domain/entities/notification_entity.dart';

abstract class NotificationRepository {
  Stream<List<NotificationEntity>> watchFor(String uid);
  Future<void> send(NotificationEntity notification);
  Future<void> markRead(String id);
  Future<void> markAllRead(List<String> ids);
}
