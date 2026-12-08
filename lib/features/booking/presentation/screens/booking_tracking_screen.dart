import 'package:flutter/material.dart';
import 'package:hire_near_fyp/core/constants/booking_status.dart';
import 'package:hire_near_fyp/core/theme/app_colors.dart';
import 'package:hire_near_fyp/core/theme/hn_text.dart';
import 'package:hire_near_fyp/core/utils/contact_launcher.dart';
import 'package:hire_near_fyp/core/utils/formatters.dart';
import 'package:hire_near_fyp/core/widgets/hn_avatar.dart';
import 'package:hire_near_fyp/core/widgets/hn_widgets.dart';
import 'package:hire_near_fyp/features/booking/domain/entities/booking_entity.dart';
import 'package:hire_near_fyp/features/booking/presentation/viewmodels/booking_view_model.dart';
import 'package:hire_near_fyp/features/booking/presentation/widgets/booking_widgets.dart';
import 'package:hire_near_fyp/features/booking/presentation/widgets/customer_booking_card.dart';
import 'package:hire_near_fyp/features/chat/domain/entities/chat_entity.dart';
import 'package:hire_near_fyp/features/chat/presentation/chat_navigation.dart';
import 'package:hire_near_fyp/features/worker/presentation/viewmodels/worker_dashboard_view_model.dart';
import 'package:provider/provider.dart';

/// Live status of one booking. Customers see the worker; with
/// [asWorker] the worker sees the customer and the next-step buttons.
class BookingTrackingScreen extends StatelessWidget {
  final String bookingId;
  final BookingEntity? initial;
  final bool asWorker;

  const BookingTrackingScreen({
    super.key,
    required this.bookingId,
    this.initial,
    this.asWorker = false,
  });

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<BookingEntity?>(
      stream: context.read<BookingViewModel>().watch(bookingId),
      initialData: initial,
      builder: (context, snap) {
        final b = snap.data;
        if (b == null) {
          return Scaffold(
            backgroundColor: Colors.white,
            appBar: AppBar(backgroundColor: Colors.white, elevation: 0),
            body: snap.connectionState == ConnectionState.waiting
                ? const HnLoader()
                : const HnEmptyState(
                    icon: Icons.event_busy,
                    title: 'Booking not found',
                  ),
          );
        }
        return _TrackingView(booking: b, asWorker: asWorker);
      },
    );
  }
}

class _TrackingView extends StatelessWidget {
  final BookingEntity booking;
  final bool asWorker;
  const _TrackingView({required this.booking, required this.asWorker});

  String get _otherName => asWorker ? booking.customerName : booking.workerName;
  String? get _otherAvatar =>
      asWorker ? booking.customerAvatar : booking.workerAvatar;
  String get _otherPhone =>
      asWorker ? booking.customerPhone : booking.workerPhone;
  String get _otherId => asWorker ? booking.customerId : booking.workerId;

  Future<void> _call(BuildContext context) async {
    final ok = await callPhoneNumber(_otherPhone);
    if (!ok && context.mounted) {
      showHnMessage(context, 'No phone number available');
    }
  }

  void _chat(BuildContext context) => openChatWith(
    context,
    ChatPerson(
      id: _otherId,
      name: _otherName,
      avatarUrl: _otherAvatar,
      phone: _otherPhone,
    ),
  );

  Future<void> _cancel(BuildContext context) async {
    if (!await confirmCancelBooking(context)) return;
    if (!context.mounted) return;
    final ok = await context.read<BookingViewModel>().cancel(booking);
    if (context.mounted && !ok) {
      showHnMessage(context, 'Could not cancel the booking', error: true);
    }
  }

  Future<void> _workerAction(BuildContext context, String status) async {
    final ok = await context.read<WorkerDashboardViewModel>().setStatus(
      booking,
      status,
    );
    if (context.mounted && !ok) {
      showHnMessage(context, 'Could not update the booking', error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final b = booking;
    final top = MediaQuery.paddingOf(context).top;
    final busy = context.watch<WorkerDashboardViewModel>().isBusy(b.id);

    return Scaffold(
      backgroundColor: Colors.white,
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          SizedBox(
            height: top + 250,
            child: Stack(
              children: [
                Container(
                  height: top + 160,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [AppColors.authGreenDark, AppColors.authGreenLight],
                    ),
                  ),
                  child: Align(
                    alignment: Alignment.bottomRight,
                    child: Icon(
                      Icons.home_repair_service,
                      size: 170,
                      color: Colors.white.withValues(alpha: 0.12),
                    ),
                  ),
                ),
                Positioned(
                  top: top + 125,
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: Container(
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(32),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: top + 8,
                  left: 16,
                  right: 16,
                  child: Row(
                    children: [
                      HnCircleButton(
                        icon: Icons.arrow_back_ios_new,
                        size: 44,
                        onTap: () => Navigator.pop(context),
                      ),
                      const Spacer(),
                      HnCircleButton(
                        icon: Icons.receipt_long_outlined,
                        size: 44,
                        onTap: () => showBookingReceipt(context, b),
                      ),
                    ],
                  ),
                ),
                Positioned(
                  top: top + 85,
                  left: 16,
                  child: HnAvatar(
                    name: _otherName,
                    imageUrl: _otherAvatar,
                    size: 120,
                    showBorder: true,
                    showVerified: !asWorker,
                  ),
                ),
                Positioned(
                  top: top + 140,
                  left: 148,
                  right: 12,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _otherName,
                        overflow: TextOverflow.ellipsis,
                        style: hnStyle(
                          22,
                          weight: FontWeight.w700,
                          color: Colors.black,
                        ),
                      ),
                      Text(
                        asWorker ? 'Customer' : 'Professional ${b.workerSkill}',
                        style: hnStyle(14.5),
                      ),
                      if (!asWorker)
                        HnRating(
                          rating: b.workerRating,
                          count: b.workerReviewCount,
                          size: 13,
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                HnMintCard(
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Booking #${b.code}',
                              style: hnStyle(
                                15.5,
                                weight: FontWeight.w600,
                                color: Colors.black,
                              ),
                            ),
                          ),
                          HnStatusPill(status: b.status, small: true),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: BookingInfoLine(
                              icon: Icons.calendar_today_outlined,
                              text: '${Fmt.relativeDay(b.date)}, '
                                  '${Fmt.dayMonth(b.date)}',
                            ),
                          ),
                          Expanded(
                            child: BookingInfoLine(
                              icon: Icons.access_time,
                              text: b.timeRange,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Expanded(
                            child: BookingInfoLine(
                              icon: Icons.location_on_outlined,
                              text: b.location,
                            ),
                          ),
                          Expanded(
                            child: BookingInfoLine(
                              icon: Icons.account_balance_wallet_outlined,
                              text: Fmt.pkr(b.price),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      BookingInfoLine(
                        icon: Icons.build_outlined,
                        text: b.service,
                      ),
                    ],
                  ),
                ),
                if (b.description.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  HnCard(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.chat_outlined,
                          color: AppColors.authGreen,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            '"${b.description}"',
                            style: hnStyle(13.5, color: Colors.black87),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                HnCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Booking Progress',
                              style: hnStyle(
                                16,
                                weight: FontWeight.w700,
                                color: Colors.black,
                              ),
                            ),
                          ),
                          if (b.status == BookingStatus.onTheWay && !asWorker)
                            HnOutlineButton(
                              label: 'Live Map',
                              icon: Icons.location_on,
                              height: 38,
                              fontSize: 13,
                              onTap: () => showComingSoon(context, 'Live map'),
                            ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      BookingTimeline(booking: b),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                if (!b.isClosed)
                  Row(
                    children: [
                      Expanded(
                        child: HnOutlineButton(
                          label: asWorker ? 'Call Customer' : 'Call Worker',
                          icon: Icons.call,
                          onTap: () => _call(context),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: HnOutlineButton(
                          label: 'Chat',
                          icon: Icons.chat_bubble_outline,
                          onTap: () => _chat(context),
                        ),
                      ),
                    ],
                  ),
                const SizedBox(height: 12),
                ..._actions(context, busy),
                const SizedBox(height: 12),
                const SecurePaymentNote(
                  text: 'Your payment is safe. Pay the worker only after the '
                      'service is completed.',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _actions(BuildContext context, bool busy) {
    final b = booking;
    if (asWorker) {
      if (b.isPending) {
        return [
          Row(
            children: [
              Expanded(
                child: HnOutlineButton(
                  label: 'Decline',
                  icon: Icons.close,
                  color: AppColors.statusRedFg,
                  onTap: busy
                      ? null
                      : () => _workerAction(context, BookingStatus.rejected),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: HnPrimaryButton(
                  label: 'Accept',
                  icon: Icons.check,
                  height: 50,
                  isLoading: busy,
                  onTap: () => _workerAction(context, BookingStatus.accepted),
                ),
              ),
            ],
          ),
        ];
      }
      final next = nextWorkerStatus(b.status);
      if (next != null) {
        return [
          HnPrimaryButton(
            label: nextWorkerActionLabel(b.status),
            trailingArrow: true,
            isLoading: busy,
            onTap: () => _workerAction(context, next),
          ),
        ];
      }
      return [];
    }
    if (b.canCancel) {
      return [
        HnPrimaryButton(
          label: 'Cancel Booking',
          icon: Icons.delete_outline,
          onTap: () => _cancel(context),
        ),
      ];
    }
    if (b.isCompleted && !b.reviewed) {
      return [
        HnPrimaryButton(
          label: 'Rate Worker',
          icon: Icons.star_rounded,
          onTap: () => rateBooking(context, b),
        ),
      ];
    }
    return [];
  }
}
