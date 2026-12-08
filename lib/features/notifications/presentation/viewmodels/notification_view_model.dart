import 'dart:async';

import 'package:flutter/material.dart';
import 'package:hire_near_fyp/features/notifications/domain/entities/notification_entity.dart';
import 'package:hire_near_fyp/features/notifications/domain/usecases/notification_usecases.dart';

enum NotificationTab { all, bookings, messages, offers }

extension NotificationTabX on NotificationTab {
  String get label {
    switch (this) {
      case NotificationTab.all:
        return 'All';
      case NotificationTab.bookings:
        return 'Bookings';
      case NotificationTab.messages:
        return 'Messages';
      case NotificationTab.offers:
        return 'Offers';
    }
  }

  bool matches(NotificationEntity n) {
    switch (this) {
      case NotificationTab.all:
        return true;
      case NotificationTab.bookings:
        return n.type == NotificationEntity.typeBooking ||
            n.type == NotificationEntity.typeCancel;
      case NotificationTab.messages:
        return n.type == NotificationEntity.typeMessage;
      case NotificationTab.offers:
        return n.type == NotificationEntity.typeOffer;
    }
  }
}

/// The signed-in user's notifications, kept live from Firestore.
class NotificationViewModel extends ChangeNotifier {
  final WatchNotifications _watch;
  final MarkNotificationRead _markRead;
  final MarkAllNotificationsRead _markAllRead;

  NotificationViewModel({
    required WatchNotifications watch,
    required MarkNotificationRead markRead,
    required MarkAllNotificationsRead markAllRead,
  }) : _watch = watch,
       _markRead = markRead,
       _markAllRead = markAllRead;

  List<NotificationEntity> _items = [];
  StreamSubscription<List<NotificationEntity>>? _sub;
  bool _loaded = false;

  List<NotificationEntity> get notifications => _items;
  bool get loaded => _loaded;
  int get unreadCount => _items.where((n) => !n.read).length;
  bool get hasUnread => unreadCount > 0;

  List<NotificationEntity> filtered(NotificationTab tab) =>
      _items.where(tab.matches).toList();

  void start(String uid) {
    _sub?.cancel();
    _sub = _watch(uid).listen((list) {
      _items = list;
      _loaded = true;
      notifyListeners();
    }, onError: (Object e) => debugPrint('Notifications error: $e'));
  }

  void stop() {
    _sub?.cancel();
    _sub = null;
    _items = [];
    _loaded = false;
  }

  Future<void> markAsRead(String id) async {
    try {
      await _markRead(id);
    } catch (e) {
      debugPrint('Mark read error: $e');
    }
  }

  Future<void> markAllAsRead() async {
    try {
      await _markAllRead([
        for (final n in _items)
          if (!n.read) n.id,
      ]);
    } catch (e) {
      debugPrint('Mark all read error: $e');
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
