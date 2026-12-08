import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:hire_near_fyp/features/notifications/domain/entities/notification_entity.dart';

class NotificationModel {
  NotificationModel._();

  static Map<String, dynamic> toMap(NotificationEntity n) => {
    'userId': n.userId,
    'title': n.title,
    'body': n.body,
    'type': n.type,
    'bookingId': n.bookingId,
    'chatId': n.chatId,
    'read': n.read,
    'createdAt': FieldValue.serverTimestamp(),
  };

  static NotificationEntity fromMap(Map<String, dynamic> map, String id) {
    final created = map['createdAt'];
    return NotificationEntity(
      id: id,
      userId: map['userId'] ?? '',
      title: map['title'] ?? '',
      body: map['body'] ?? '',
      type: map['type'] ?? NotificationEntity.typeAccount,
      bookingId: map['bookingId'],
      chatId: map['chatId'],
      read: map['read'] ?? false,
      createdAt: created is Timestamp ? created.toDate() : DateTime.now(),
    );
  }
}
