import 'package:flutter/material.dart';
import 'package:hire_near_fyp/core/theme/app_colors.dart';
import 'package:hire_near_fyp/core/theme/hn_text.dart';
import 'package:hire_near_fyp/core/utils/contact_launcher.dart';
import 'package:hire_near_fyp/core/utils/formatters.dart';
import 'package:hire_near_fyp/core/widgets/hn_avatar.dart';
import 'package:hire_near_fyp/core/widgets/hn_background.dart';
import 'package:hire_near_fyp/core/widgets/hn_widgets.dart';
import 'package:hire_near_fyp/features/booking/domain/entities/booking_entity.dart';
import 'package:hire_near_fyp/features/booking/presentation/screens/booking_tracking_screen.dart';
import 'package:hire_near_fyp/features/booking/presentation/viewmodels/booking_view_model.dart';
import 'package:hire_near_fyp/features/booking/presentation/widgets/booking_widgets.dart';
import 'package:hire_near_fyp/features/chat/domain/entities/chat_entity.dart';
import 'package:hire_near_fyp/features/chat/presentation/chat_navigation.dart';
import 'package:hire_near_fyp/features/notifications/domain/entities/notification_entity.dart';
import 'package:hire_near_fyp/features/notifications/presentation/screens/notifications_screen.dart';
import 'package:hire_near_fyp/features/profile/presentation/viewmodels/profile_view_model.dart';
import 'package:provider/provider.dart';

/// One notification. Booking notifications show the booking and the
/// other person, with chat and call buttons.
class NotificationDetailScreen extends StatelessWidget {
  final NotificationEntity notification;
  const NotificationDetailScreen({super.key, required this.notification});

  @override
  Widget build(BuildContext context) {
    final n = notification;
    final (icon, _, fg) = notificationStyle(n.type);
    return Scaffold(
      body: HnBackground(
        footer: HnFooter.wave,
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 110),
            children: [
              Row(
                children: [
                  HnCircleButton(
                    icon: Icons.arrow_back_ios_new,
                    size: 44,
                    onTap: () => Navigator.pop(context),
                  ),
                  Expanded(
                    child: Text(
                      'Notification',
                      textAlign: TextAlign.center,
                      style: hnStyle(21, weight: FontWeight.w700, color: Colors.black),
                    ),
                  ),
                  const SizedBox(width: 44),
                ],
              ),
              const SizedBox(height: 10),
              Center(
                child: n.type == NotificationEntity.typeBooking
                    ? const BookingSuccessIllustration(size: 190)
                    : HnIconCircle(icon: icon, size: 130, color: fg),
              ),
              const SizedBox(height: 12),
              HnMintCard(
                child: Column(
                  children: [
                    Text(
                      n.title,
                      textAlign: TextAlign.center,
                      style: hnStyle(23, weight: FontWeight.w700, color: Colors.black),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      n.body,
                      textAlign: TextAlign.center,
                      style: hnStyle(14.5, color: Colors.black87),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      Fmt.dateTime(n.createdAt),
                      style: hnStyle(12, color: Colors.black45),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              if (n.bookingId != null && n.bookingId!.isNotEmpty)
                StreamBuilder<BookingEntity?>(
                  stream: context.read<BookingViewModel>().watch(n.bookingId!),
                  builder: (context, snap) {
                    final b = snap.data;
                    if (b == null) {
                      return snap.connectionState == ConnectionState.waiting
                          ? const HnLoader()
                          : const SizedBox.shrink();
                    }
                    return _BookingPart(booking: b);
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BookingPart extends StatelessWidget {
  final BookingEntity booking;
  const _BookingPart({required this.booking});

  @override
  Widget build(BuildContext context) {
    final b = booking;
    final me = context.watch<ProfileViewModel>().user?.id;
    final iAmWorker = me == b.workerId;
    final otherName = iAmWorker ? b.customerName : b.workerName;
    final otherAvatar = iAmWorker ? b.customerAvatar : b.workerAvatar;
    final otherPhone = iAmWorker ? b.customerPhone : b.workerPhone;
    final otherId = iAmWorker ? b.customerId : b.workerId;

    Widget detail(IconData icon, String label, String value) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Icon(icon, size: 22),
          const SizedBox(width: 10),
          SizedBox(width: 90, child: Text(label, style: hnStyle(14))),
          Expanded(
            child: Text(
              value,
              style: hnStyle(14, weight: FontWeight.w500, color: Colors.black),
            ),
          ),
        ],
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HnCard(
          child: Row(
            children: [
              HnAvatar(
                name: otherName,
                imageUrl: otherAvatar,
                size: 74,
                showVerified: !iAmWorker,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      otherName,
                      overflow: TextOverflow.ellipsis,
                      style: hnStyle(18, weight: FontWeight.w700, color: Colors.black),
                    ),
                    Text(
                      iAmWorker ? 'Customer' : b.workerSkill,
                      style: hnStyle(13.5),
                    ),
                    if (!iAmWorker)
                      HnRating(
                        rating: b.workerRating,
                        count: b.workerReviewCount,
                        size: 13,
                      ),
                  ],
                ),
              ),
              Container(width: 1, height: 60, color: AppColors.authFieldBorder),
              const SizedBox(width: 10),
              Text(
                Fmt.pkr(b.price),
                style: hnStyle(16, weight: FontWeight.w700, color: Colors.black),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        HnCard(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => BookingTrackingScreen(
                bookingId: b.id,
                initial: b,
                asWorker: iAmWorker,
              ),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.calendar_month, size: 24),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Booking Details',
                      style: hnStyle(16, weight: FontWeight.w700, color: Colors.black),
                    ),
                  ),
                  HnStatusPill(status: b.status, small: true),
                ],
              ),
              const Divider(height: 18),
              detail(Icons.calendar_today_outlined, 'Date', Fmt.date(b.date)),
              detail(Icons.access_time, 'Time', b.timeRange),
              detail(Icons.location_on_outlined, 'Location', b.location),
              detail(Icons.build_outlined, 'Service', b.service),
            ],
          ),
        ),
        const SizedBox(height: 12),
        const SecurePaymentNote(),
        const SizedBox(height: 14),
        HnPrimaryButton(
          label: iAmWorker ? 'Chat with Customer' : 'Chat with Worker',
          icon: Icons.chat_outlined,
          onTap: () => openChatWith(
            context,
            ChatPerson(
              id: otherId,
              name: otherName,
              avatarUrl: otherAvatar,
              phone: otherPhone,
            ),
          ),
        ),
        const SizedBox(height: 10),
        HnOutlineButton(
          label: iAmWorker ? 'Call Customer' : 'Call Worker',
          icon: Icons.call,
          height: 54,
          onTap: () async {
            final ok = await callPhoneNumber(otherPhone);
            if (!ok && context.mounted) {
              showHnMessage(context, 'No phone number available');
            }
          },
        ),
      ],
    );
  }
}
