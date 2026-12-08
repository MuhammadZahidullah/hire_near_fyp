import 'package:flutter/material.dart';
import 'package:hire_near_fyp/core/theme/app_colors.dart';
import 'package:hire_near_fyp/core/theme/hn_text.dart';
import 'package:hire_near_fyp/core/utils/contact_launcher.dart';
import 'package:hire_near_fyp/core/widgets/hn_avatar.dart';
import 'package:hire_near_fyp/core/widgets/hn_background.dart';
import 'package:hire_near_fyp/core/widgets/hn_logo.dart';
import 'package:hire_near_fyp/core/widgets/hn_widgets.dart';
import 'package:hire_near_fyp/features/auth/domain/entities/user_entity.dart';
import 'package:hire_near_fyp/features/booking/domain/entities/booking_entity.dart';
import 'package:hire_near_fyp/features/booking/presentation/screens/booking_tracking_screen.dart';
import 'package:hire_near_fyp/features/booking/presentation/widgets/booking_widgets.dart';
import 'package:hire_near_fyp/features/chat/domain/entities/chat_entity.dart';
import 'package:hire_near_fyp/features/chat/presentation/chat_navigation.dart';
import 'package:hire_near_fyp/features/notifications/presentation/widgets/notification_bell.dart';
import 'package:hire_near_fyp/features/profile/presentation/widgets/info_sheets.dart';

/// "Booking Request Sent!" shown right after a booking is made.
class BookingRequestSentScreen extends StatelessWidget {
  final BookingEntity booking;
  final UserEntity worker;

  const BookingRequestSentScreen({
    super.key,
    required this.booking,
    required this.worker,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: HnBackground(
        footer: HnFooter.skyline,
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 140),
            children: [
              Row(
                children: [
                  HnCircleButton(
                    icon: Icons.arrow_back_ios_new,
                    size: 44,
                    onTap: () => Navigator.pop(context),
                  ),
                  const Expanded(
                    child: Center(child: HnWordmark(tagline: '', scale: 0.9)),
                  ),
                  const NotificationBell(size: 44),
                ],
              ),
              const SizedBox(height: 10),
              const Center(
                child: BookingSuccessIllustration(size: 210),
              ),
              const SizedBox(height: 8),
              Text(
                'Booking Request Sent!',
                textAlign: TextAlign.center,
                style: hnStyle(26, weight: FontWeight.w700, color: Colors.black),
              ),
              const SizedBox(height: 6),
              Text(
                'Your booking request has been sent to ${worker.name}. '
                "You'll be notified soon.",
                textAlign: TextAlign.center,
                style: hnStyle(15.5, color: Colors.black87, height: 1.4),
              ),
              const SizedBox(height: 18),
              HnCard(
                child: Row(
                  children: [
                    HnAvatar(
                      name: worker.name,
                      imageUrl: worker.avatarUrl,
                      size: 70,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  worker.name,
                                  overflow: TextOverflow.ellipsis,
                                  style: hnStyle(
                                    18,
                                    weight: FontWeight.w700,
                                    color: Colors.black,
                                  ),
                                ),
                              ),
                              if (worker.isVerified) ...[
                                const SizedBox(width: 4),
                                const HnVerifiedIcon(size: 20),
                              ],
                            ],
                          ),
                          Text(
                            worker.professionTitle,
                            style: hnStyle(13.5),
                          ),
                          HnRating(
                            rating: worker.rating,
                            count: worker.reviewCount,
                            size: 13,
                          ),
                        ],
                      ),
                    ),
                    HnCircleButton(
                      icon: Icons.call,
                      iconColor: AppColors.authGreen,
                      size: 46,
                      onTap: () async {
                        final ok = await callPhoneNumber(worker.phone);
                        if (!ok && context.mounted) {
                          showHnMessage(context, 'No phone number available');
                        }
                      },
                    ),
                    const SizedBox(width: 8),
                    HnCircleButton(
                      icon: Icons.chat,
                      iconColor: AppColors.authGreen,
                      size: 46,
                      onTap: () => openChatWith(
                        context,
                        ChatPerson(
                          id: worker.id,
                          name: worker.name,
                          avatarUrl: worker.avatarUrl,
                          phone: worker.phone,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              HnMintCard(
                padding: const EdgeInsets.all(18),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.schedule,
                      color: AppColors.authGreenDark,
                      size: 44,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Expected Response',
                            style: hnStyle(
                              17,
                              weight: FontWeight.w600,
                              color: Colors.black,
                            ),
                          ),
                          Text(
                            'Within 30 minutes',
                            style: hnStyle(
                              17,
                              weight: FontWeight.w700,
                              color: AppColors.authGreen,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            "You'll get a notification once the worker "
                            'accepts your request.',
                            style: hnStyle(13.5, color: Colors.black87),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              HnOutlineButton(
                label: 'View Booking Status',
                trailingArrow: true,
                height: 56,
                fontSize: 17,
                onTap: () => Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (_) => BookingTrackingScreen(
                      bookingId: booking.id,
                      initial: booking,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 22),
              Text(
                'Need Help?',
                textAlign: TextAlign.center,
                style: hnStyle(17, weight: FontWeight.w600, color: Colors.black),
              ),
              Text(
                'Our support team is here for you',
                textAlign: TextAlign.center,
                style: hnStyle(13.5, color: Colors.black54),
              ),
              const SizedBox(height: 10),
              Center(
                child: HnOutlineButton(
                  label: 'Contact Support',
                  icon: Icons.headset_mic_outlined,
                  color: Colors.black87,
                  onTap: () => showContactSupport(context),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
