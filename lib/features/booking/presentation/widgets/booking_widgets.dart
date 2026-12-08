import 'package:flutter/material.dart';
import 'package:hire_near_fyp/core/constants/booking_status.dart';
import 'package:hire_near_fyp/core/theme/app_colors.dart';
import 'package:hire_near_fyp/core/theme/hn_text.dart';
import 'package:hire_near_fyp/core/utils/formatters.dart';
import 'package:hire_near_fyp/core/widgets/hn_widgets.dart';
import 'package:hire_near_fyp/features/booking/domain/entities/booking_entity.dart';

/// Calendar with a big green tick and confetti.
class BookingSuccessIllustration extends StatelessWidget {
  final double size;
  const BookingSuccessIllustration({super.key, this.size = 200});

  @override
  Widget build(BuildContext context) {
    const confetti = <(double, double, Color)>[
      (0.10, 0.18, AppColors.authConfettiYellow),
      (0.06, 0.48, AppColors.authGreen),
      (0.16, 0.78, AppColors.authGreen),
      (0.85, 0.10, AppColors.authGreen),
      (0.92, 0.42, AppColors.authConfettiYellow),
      (0.88, 0.72, AppColors.authGreen),
      (0.30, 0.02, AppColors.authConfettiYellow),
    ];
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: size * 0.78,
            height: size * 0.78,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.authGreenMint,
            ),
          ),
          Icon(
            Icons.calendar_month,
            size: size * 0.5,
            color: AppColors.authGreenDark,
          ),
          Positioned(
            right: size * 0.16,
            bottom: size * 0.18,
            child: Container(
              width: size * 0.34,
              height: size * 0.34,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  colors: [AppColors.authGreenLight, AppColors.authGreenDark],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                border: Border.all(color: Colors.white, width: 4),
              ),
              child: Icon(Icons.check, color: Colors.white, size: size * 0.2),
            ),
          ),
          for (final c in confetti)
            Positioned(
              left: c.$1 * size,
              top: c.$2 * size,
              child: Transform.rotate(
                angle: 0.7,
                child: Container(width: 9, height: 9, color: c.$3),
              ),
            ),
        ],
      ),
    );
  }
}

/// Icon + text line used inside booking cards.
class BookingInfoLine extends StatelessWidget {
  final IconData icon;
  final String text;
  final double size;
  const BookingInfoLine({
    super.key,
    required this.icon,
    required this.text,
    this.size = 13.5,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 3),
      child: Row(
        children: [
          Icon(icon, size: size + 3, color: Colors.black87),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              text,
              overflow: TextOverflow.ellipsis,
              style: hnStyle(size, color: Colors.black87),
            ),
          ),
        ],
      ),
    );
  }
}

/// The step-by-step timeline of a booking.
class BookingTimeline extends StatelessWidget {
  final BookingEntity booking;
  const BookingTimeline({super.key, required this.booking});

  @override
  Widget build(BuildContext context) {
    final b = booking;
    if (b.isClosed) {
      return _Step(
        title: b.status == BookingStatus.cancelled
            ? 'Booking Cancelled'
            : 'Declined by Worker',
        subtitle: b.closedAt == null ? '' : Fmt.dateTime(b.closedAt!),
        state: _StepState.failed,
        isLast: true,
      );
    }
    final order = [
      BookingStatus.pending,
      BookingStatus.accepted,
      BookingStatus.onTheWay,
      BookingStatus.inProgress,
      BookingStatus.completed,
    ];
    final current = order.indexOf(b.status);
    final steps = [
      ('Booking Requested', b.createdAt),
      ('Worker Accepted', b.acceptedAt),
      ('On the Way', b.onTheWayAt),
      ('Service In Progress', b.startedAt),
      ('Completed', b.completedAt),
    ];
    return Column(
      children: [
        for (var i = 0; i < steps.length; i++)
          _Step(
            title: steps[i].$1,
            subtitle: steps[i].$2 != null
                ? Fmt.dateTime(steps[i].$2!)
                : (i == current + 1 && i == 2
                      ? 'Waiting for the worker to set off'
                      : ''),
            state: i < current || (i == current && b.isCompleted)
                ? _StepState.done
                : i == current
                ? _StepState.current
                : _StepState.upcoming,
            isLast: i == steps.length - 1,
          ),
      ],
    );
  }
}

enum _StepState { done, current, upcoming, failed }

class _Step extends StatelessWidget {
  final String title;
  final String subtitle;
  final _StepState state;
  final bool isLast;

  const _Step({
    required this.title,
    required this.subtitle,
    required this.state,
    required this.isLast,
  });

  @override
  Widget build(BuildContext context) {
    Widget dot;
    switch (state) {
      case _StepState.done:
        dot = const CircleAvatar(
          radius: 14,
          backgroundColor: AppColors.authGreen,
          child: Icon(Icons.check, color: Colors.white, size: 18),
        );
        break;
      case _StepState.current:
        dot = Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.authGreenMint,
            border: Border.all(color: AppColors.authGreen, width: 3),
          ),
          child: const Icon(
            Icons.circle,
            color: AppColors.authGreen,
            size: 14,
          ),
        );
        break;
      case _StepState.failed:
        dot = const CircleAvatar(
          radius: 14,
          backgroundColor: AppColors.statusRedFg,
          child: Icon(Icons.close, color: Colors.white, size: 18),
        );
        break;
      case _StepState.upcoming:
        dot = Container(
          width: 22,
          height: 22,
          margin: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.authFieldBorder,
            border: Border.all(color: Colors.white, width: 4),
          ),
        );
    }
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 36,
            child: Column(
              children: [
                dot,
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 3,
                      color: state == _StepState.done
                          ? AppColors.authGreen
                          : AppColors.authFieldBorder,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 16, top: 2),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: hnStyle(
                      15,
                      weight: state == _StepState.upcoming
                          ? FontWeight.w400
                          : FontWeight.w600,
                      color: state == _StepState.upcoming
                          ? Colors.black54
                          : Colors.black,
                    ),
                  ),
                  if (subtitle.isNotEmpty)
                    Text(subtitle, style: hnStyle(12.5, color: Colors.black54)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Four-step progress bar (Booked, Accepted, On the Way, Completed).
class BookingProgressBar extends StatelessWidget {
  final String status;
  const BookingProgressBar({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    const labels = ['Booked', 'Accepted', 'On the Way', 'Completed'];
    final reached = switch (status) {
      BookingStatus.pending => 0,
      BookingStatus.accepted => 1,
      BookingStatus.onTheWay || BookingStatus.inProgress => 2,
      BookingStatus.completed => 3,
      _ => 0,
    };
    return Column(
      children: [
        Row(
          children: [
            for (var i = 0; i < labels.length; i++) ...[
              if (i > 0)
                Expanded(
                  child: Container(
                    height: 3,
                    color: i <= reached
                        ? AppColors.authGreen
                        : AppColors.authFieldBorder,
                  ),
                ),
              CircleAvatar(
                radius: 12,
                backgroundColor: i <= reached
                    ? AppColors.authGreen
                    : AppColors.authFieldBorder,
                child: Icon(
                  i == reached && i == 2 ? Icons.directions_walk : Icons.check,
                  size: 15,
                  color: Colors.white,
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 4),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            for (var i = 0; i < labels.length; i++)
              Text(
                labels[i],
                style: hnStyle(
                  11.5,
                  weight: i == reached ? FontWeight.w600 : FontWeight.w400,
                  color: i == reached ? Colors.black : Colors.black54,
                ),
              ),
          ],
        ),
      ],
    );
  }
}

/// Simple receipt dialog for a finished booking.
Future<void> showBookingReceipt(BuildContext context, BookingEntity b) {
  Widget row(String a, String v, {bool bold = false}) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      children: [
        Expanded(child: Text(a, style: hnStyle(14, color: Colors.black54))),
        Text(
          v,
          style: hnStyle(
            14,
            weight: bold ? FontWeight.w700 : FontWeight.w500,
            color: Colors.black,
          ),
        ),
      ],
    ),
  );
  return showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      title: Row(
        children: [
          const Icon(Icons.receipt_long, color: AppColors.authGreen),
          const SizedBox(width: 8),
          Text('Receipt', style: hnStyle(20, weight: FontWeight.w700)),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          row('Booking', '#${b.code}'),
          row('Worker', b.workerName),
          row('Service', b.service),
          row('Date', Fmt.date(b.date)),
          row('Time', b.timeRange),
          const Divider(),
          row('Total', Fmt.pkr(b.price), bold: true),
          row('Status', BookingStatus.label(b.status)),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: Text(
            'Close',
            style: hnStyle(15, weight: FontWeight.w600, color: AppColors.authGreen),
          ),
        ),
      ],
    ),
  );
}

/// Asks before cancelling a booking.
Future<bool> confirmCancelBooking(BuildContext context) async {
  final yes = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: Colors.white,
      title: const Text('Cancel this booking?'),
      content: const Text('The worker will be told that you cancelled.'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('Keep Booking'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: const Text(
            'Cancel Booking',
            style: TextStyle(color: AppColors.statusRedFg),
          ),
        ),
      ],
    ),
  );
  return yes == true;
}

/// A small loading spinner in brand green.
class HnLoader extends StatelessWidget {
  const HnLoader({super.key});

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.all(30),
    child: Center(child: CircularProgressIndicator(color: AppColors.authGreen)),
  );
}

/// Mint note about safe payment.
class SecurePaymentNote extends StatelessWidget {
  final String text;
  const SecurePaymentNote({
    super.key,
    this.text = 'Pay the worker after the job is done. '
        'Never pay before the work starts.',
  });

  @override
  Widget build(BuildContext context) {
    return HnMintCard(
      child: Row(
        children: [
          const Icon(Icons.verified_user, color: AppColors.authGreen, size: 38),
          const SizedBox(width: 12),
          Expanded(
            child: Text(text, style: hnStyle(13.5, color: Colors.black87)),
          ),
        ],
      ),
    );
  }
}
