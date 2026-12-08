import 'package:flutter/material.dart';
import 'package:hire_near_fyp/core/constants/booking_status.dart';
import 'package:hire_near_fyp/core/theme/app_colors.dart';
import 'package:hire_near_fyp/core/theme/hn_text.dart';
import 'package:hire_near_fyp/core/utils/formatters.dart';
import 'package:hire_near_fyp/core/widgets/hn_avatar.dart';
import 'package:hire_near_fyp/core/widgets/hn_widgets.dart';
import 'package:hire_near_fyp/features/booking/domain/entities/booking_entity.dart';
import 'package:hire_near_fyp/features/booking/presentation/screens/booking_tracking_screen.dart';
import 'package:hire_near_fyp/features/booking/presentation/viewmodels/booking_view_model.dart';
import 'package:hire_near_fyp/features/booking/presentation/widgets/booking_widgets.dart';
import 'package:hire_near_fyp/features/review/domain/entities/review_entity.dart';
import 'package:hire_near_fyp/features/review/presentation/widgets/review_widgets.dart';
import 'package:provider/provider.dart';

void openBooking(BuildContext context, BookingEntity b) {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => BookingTrackingScreen(bookingId: b.id, initial: b),
    ),
  );
}

/// Asks the customer to rate the worker of a finished booking.
Future<void> rateBooking(BuildContext context, BookingEntity b) async {
  final ok = await showRateWorkerSheet(
    context,
    workerName: b.workerName,
    build: (rating, comment) => ReviewEntity(
      workerId: b.workerId,
      workerName: b.workerName,
      customerId: b.customerId,
      customerName: b.customerName,
      customerAvatar: b.customerAvatar,
      bookingId: b.id,
      rating: rating,
      comment: comment,
      createdAt: DateTime.now(),
    ),
  );
  if (ok == true && context.mounted) {
    showHnMessage(context, 'Thanks for your review!');
  }
}

/// One booking on the customer's My Bookings list.
class CustomerBookingCard extends StatelessWidget {
  final BookingEntity booking;
  const CustomerBookingCard({super.key, required this.booking});

  Future<void> _cancel(BuildContext context) async {
    if (!await confirmCancelBooking(context)) return;
    if (!context.mounted) return;
    final ok = await context.read<BookingViewModel>().cancel(booking);
    if (context.mounted) {
      showHnMessage(
        context,
        ok ? 'Booking cancelled' : 'Could not cancel the booking',
        error: !ok,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final b = booking;
    return HnCard(
      margin: const EdgeInsets.only(bottom: 12),
      onTap: () => openBooking(context, b),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              HnAvatar(
                name: b.workerName,
                imageUrl: b.workerAvatar,
                size: 78,
                showVerified: true,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            b.workerName,
                            overflow: TextOverflow.ellipsis,
                            style: hnStyle(
                              17,
                              weight: FontWeight.w700,
                              color: Colors.black,
                            ),
                          ),
                        ),
                        HnStatusPill(status: b.status, small: true),
                      ],
                    ),
                    Text(
                      '${b.workerSkill} • ${b.service}',
                      overflow: TextOverflow.ellipsis,
                      style: hnStyle(13.5, color: Colors.black54),
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: BookingInfoLine(
                            icon: Icons.calendar_today_outlined,
                            text: '${Fmt.date(b.date)} • ${b.timeSlot}',
                            size: 12.5,
                          ),
                        ),
                        Text(
                          Fmt.pkr(b.price),
                          style: hnStyle(
                            15,
                            weight: FontWeight.w700,
                            color: Colors.black,
                          ),
                        ),
                        const Icon(Icons.chevron_right),
                      ],
                    ),
                    BookingInfoLine(
                      icon: Icons.location_on_outlined,
                      text: b.location,
                      size: 12.5,
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (b.isActive) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: b.status == BookingStatus.accepted
                          ? 0.35
                          : b.status == BookingStatus.onTheWay
                          ? 0.6
                          : 0.85,
                      minHeight: 7,
                      color: AppColors.authGreen,
                      backgroundColor: AppColors.authFieldBorder,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  b.status == BookingStatus.accepted
                      ? 'Worker confirmed'
                      : b.status == BookingStatus.onTheWay
                      ? 'Worker on the way...'
                      : 'Service in progress...',
                  style: hnStyle(12, color: Colors.black54),
                ),
              ],
            ),
          ],
          if (b.isPending || (b.isCompleted)) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                const SizedBox(width: 90),
                if (b.isPending) ...[
                  Expanded(
                    child: HnOutlineButton(
                      label: 'View Details',
                      icon: Icons.visibility_outlined,
                      height: 40,
                      fontSize: 13.5,
                      onTap: () => openBooking(context, b),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: HnOutlineButton(
                      label: 'Cancel',
                      icon: Icons.close,
                      height: 40,
                      fontSize: 13.5,
                      onTap: () => _cancel(context),
                    ),
                  ),
                ] else ...[
                  Expanded(
                    child: HnOutlineButton(
                      label: b.reviewed ? 'Rated' : 'Rate Worker',
                      icon: Icons.star_outline_rounded,
                      height: 40,
                      fontSize: 13.5,
                      onTap: b.reviewed ? null : () => rateBooking(context, b),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: HnOutlineButton(
                      label: 'Receipt',
                      icon: Icons.receipt_long_outlined,
                      height: 40,
                      fontSize: 13.5,
                      onTap: () => showBookingReceipt(context, b),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ],
      ),
    );
  }
}
