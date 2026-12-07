import 'package:flutter/material.dart';
import 'package:hire_near_fyp/features/notifications/domain/entities/notification_entity.dart';

class NotificationViewModel extends ChangeNotifier {
  // State
  List<NotificationEntity> _notifications = [];
  NotificationViewModel() {
    _notifications = [
      NotificationEntity(
        id: 1,
        title: 'Booking Confirmed',
        message: 'Your booking with Usman Ali is confirmed',
        type: 'booking',
        time: DateTime.now().subtract(Duration(hours: 1)),
        isRead: false,
      ),
      NotificationEntity(
        id: 2,
        title: 'Worker Nearby',
        message: 'Hamza Khan is 2.5 KM away from you',
        type: 'general',
        time: DateTime.now().subtract(Duration(hours: 2)),
        isRead: false,
      ),
      NotificationEntity(
        id: 3,
        title: 'Booking Cancelled',
        message: 'Your booking has been cancelled',
        type: 'cancel',
        time: DateTime.now().subtract(Duration(hours: 3)),
        isRead: true,
      ),
    ];
  }
  // Getters
  List<NotificationEntity> get notifications => _notifications;

  int get unreadCount => _notifications.where((n) => !n.isRead).length;

  bool get hasUnread => unreadCount > 0;

  // Methods
  void addNotification(String title, String message, String type) {
    _notifications.insert(
      0, // ← insert at top
      NotificationEntity(
        id: DateTime.now().millisecondsSinceEpoch,
        title: title,
        message: message,
        type: type,
        time: DateTime.now(),
      ),
    );
    notifyListeners();
  }

  void markAsRead(int id) {
    int index = _notifications.indexWhere((n) => n.id == id);
    if (index != -1) {
      _notifications[index] = _notifications[index].copyWith(isRead: true);
      notifyListeners();
    }
  }

  void markAllAsRead() {
    _notifications = _notifications
        .map((n) => n.copyWith(isRead: true))
        .toList();
    notifyListeners();
  }

  void clearAll() {
    _notifications.clear();
    notifyListeners();
  }
}
