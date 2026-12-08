import 'package:flutter/material.dart';
import 'package:hire_near_fyp/core/widgets/hn_widgets.dart';
import 'package:hire_near_fyp/features/notifications/presentation/screens/notifications_screen.dart';
import 'package:hire_near_fyp/features/notifications/presentation/viewmodels/notification_view_model.dart';
import 'package:provider/provider.dart';

/// Bell button with the unread count; opens Notifications.
class NotificationBell extends StatelessWidget {
  final double size;
  const NotificationBell({super.key, this.size = 46});

  @override
  Widget build(BuildContext context) {
    final unread = context.watch<NotificationViewModel>().unreadCount;
    return HnCircleButton(
      icon: Icons.notifications_none_rounded,
      size: size,
      badge: unread,
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const NotificationsScreen()),
      ),
    );
  }
}
