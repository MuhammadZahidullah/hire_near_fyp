import 'package:flutter/material.dart';
import 'package:hire_near_fyp/core/theme/app_colors.dart';
import 'package:hire_near_fyp/core/theme/hn_text.dart';
import 'package:hire_near_fyp/core/utils/formatters.dart';
import 'package:hire_near_fyp/core/widgets/hn_background.dart';
import 'package:hire_near_fyp/core/widgets/hn_logo.dart';
import 'package:hire_near_fyp/core/widgets/hn_widgets.dart';
import 'package:hire_near_fyp/features/notifications/domain/entities/notification_entity.dart';
import 'package:hire_near_fyp/features/notifications/presentation/screens/notification_detail_screen.dart';
import 'package:hire_near_fyp/features/notifications/presentation/viewmodels/notification_view_model.dart';
import 'package:provider/provider.dart';

/// All notifications, filterable by type.
class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  NotificationTab _tab = NotificationTab.all;

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<NotificationViewModel>();
    final list = vm.filtered(_tab);

    return Scaffold(
      body: HnBackground(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              Row(
                children: [
                  HnCircleButton(
                    icon: Icons.arrow_back_ios_new,
                    size: 44,
                    onTap: () => Navigator.pop(context),
                  ),
                  const Expanded(child: Center(child: HnWordmark())),
                  HnCircleButton(
                    icon: Icons.done_all,
                    size: 44,
                    iconColor: AppColors.authGreen,
                    onTap: vm.hasUnread ? vm.markAllAsRead : null,
                  ),
                ],
              ),
              const SizedBox(height: 10),
              const HnPageTitle(
                title: 'Notifications',
                subtitle: 'Stay updated with your activity',
              ),
              const SizedBox(height: 14),
              SizedBox(
                height: 46,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    for (final t in NotificationTab.values)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: HnChoiceChip(
                          label: t == NotificationTab.all
                              ? 'All (${vm.notifications.length})'
                              : t.label,
                          selected: t == _tab,
                          onTap: () => setState(() => _tab = t),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              if (!vm.loaded)
                const Padding(
                  padding: EdgeInsets.all(30),
                  child: Center(
                    child: CircularProgressIndicator(color: AppColors.authGreen),
                  ),
                )
              else if (list.isEmpty)
                const HnEmptyState(
                  icon: Icons.notifications_none,
                  title: 'No notifications',
                  message: 'Booking updates will show up here.',
                )
              else
                for (final n in list) NotificationTile(notification: n),
            ],
          ),
        ),
      ),
    );
  }
}

/// Icon and colours for each notification type.
(IconData, Color, Color) notificationStyle(String type) {
  switch (type) {
    case NotificationEntity.typeMessage:
      return (Icons.chat_bubble, AppColors.statusBlueBg, AppColors.infoBlue);
    case NotificationEntity.typeOffer:
      return (Icons.local_offer, AppColors.authGreenMint, AppColors.authGreen);
    case NotificationEntity.typeReview:
      return (Icons.star_rounded, AppColors.statusPendingBg, AppColors.star);
    case NotificationEntity.typeAccount:
      return (Icons.info, AppColors.statusBlueBg, AppColors.infoBlue);
    case NotificationEntity.typeCancel:
      return (Icons.cancel, AppColors.statusRedBg, AppColors.statusRedFg);
    default:
      return (
        Icons.check_circle,
        AppColors.authGreenMint,
        AppColors.authGreen,
      );
  }
}

class NotificationTile extends StatelessWidget {
  final NotificationEntity notification;
  const NotificationTile({super.key, required this.notification});

  @override
  Widget build(BuildContext context) {
    final n = notification;
    final (icon, bg, fg) = notificationStyle(n.type);
    return HnCard(
      margin: const EdgeInsets.only(bottom: 10),
      color: n.read ? Colors.white : AppColors.authGreenMint,
      borderColor: n.read ? AppColors.authFieldBorder : AppColors.authGreenBorder,
      onTap: () {
        context.read<NotificationViewModel>().markAsRead(n.id);
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => NotificationDetailScreen(notification: n),
          ),
        );
      },
      child: Row(
        children: [
          HnIconCircle(icon: icon, size: 52, background: bg, color: fg),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        n.title,
                        overflow: TextOverflow.ellipsis,
                        style: hnStyle(
                          15.5,
                          weight: FontWeight.w600,
                          color: Colors.black,
                        ),
                      ),
                    ),
                    Text(
                      Fmt.timeAgo(n.createdAt),
                      style: hnStyle(12, color: Colors.black45),
                    ),
                  ],
                ),
                Text(
                  n.body,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: hnStyle(13.5, color: Colors.black87),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: Colors.black54),
        ],
      ),
    );
  }
}
