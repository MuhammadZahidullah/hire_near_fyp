import 'package:hire_near_fyp/features/notifications/data/datasources/notification_remote_data_source.dart';
import 'package:hire_near_fyp/features/notifications/data/models/notification_model.dart';
import 'package:hire_near_fyp/features/notifications/domain/entities/notification_entity.dart';
import 'package:hire_near_fyp/features/notifications/domain/repositories/notification_repository.dart';

class NotificationRepositoryImpl implements NotificationRepository {
  final NotificationRemoteDataSource _remote;
  NotificationRepositoryImpl(this._remote);

  @override
  Stream<List<NotificationEntity>> watchFor(String uid) =>
      _remote.watchFor(uid).map((snap) {
        final list = [
          for (final doc in snap.docs)
            NotificationModel.fromMap(doc.data(), doc.id),
        ];
        list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        return list;
      });

  @override
  Future<void> send(NotificationEntity notification) =>
      _remote.add(NotificationModel.toMap(notification));

  @override
  Future<void> markRead(String id) => _remote.markRead(id);

  @override
  Future<void> markAllRead(List<String> ids) =>
      ids.isEmpty ? Future.value() : _remote.markManyRead(ids);
}
