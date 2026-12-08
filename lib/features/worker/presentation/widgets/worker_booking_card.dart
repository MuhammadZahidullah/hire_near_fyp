import 'package:flutter/material.dart';
import 'package:hire_near_fyp/core/constants/booking_status.dart';
import 'package:hire_near_fyp/core/constants/service_categories.dart';
import 'package:hire_near_fyp/core/theme/app_colors.dart';
import 'package:hire_near_fyp/core/theme/hn_text.dart';
import 'package:hire_near_fyp/core/utils/formatters.dart';
import 'package:hire_near_fyp/core/widgets/hn_avatar.dart';
import 'package:hire_near_fyp/core/widgets/hn_widgets.dart';
import 'package:hire_near_fyp/features/booking/domain/entities/booking_entity.dart';
import 'package:hire_near_fyp/features/booking/presentation/screens/booking_tracking_screen.dart';
import 'package:hire_near_fyp/features/booking/presentation/widgets/booking_widgets.dart';
import 'package:hire_near_fyp/features/worker/presentation/viewmodels/worker_dashboard_view_model.dart';
import 'package:provider/provider.dart';

/// A booking request as the worker sees it, with Accept / Decline or the
/// next step.
class WorkerBookingCard extends StatelessWidget {
  final BookingEntity booking;
  final bool compact;

  const WorkerBookingCard({
    super.key,
    required this.booking,
    this.compact = false,
  });

  Future<void> _run(BuildContext context, Future<bool> Function() action) async {
    final ok = await action();
    if (!ok && context.mounted) {
      showHnMessage(context, 'Could not update the booking', error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final b = booking;
    final vm = context.watch<WorkerDashboardViewModel>();
    final busy = vm.isBusy(b.id);

    return HnCard(
      margin: const EdgeInsets.only(bottom: 12),
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => BookingTrackingScreen(
            bookingId: b.id,
            initial: b,
            asWorker: true,
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              HnAvatar(
                name: b.customerName,
                imageUrl: b.customerAvatar,
                size: compact ? 62 : 80,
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
                            b.customerName,
                            overflow: TextOverflow.ellipsis,
                            style: hnStyle(
                              compact ? 15.5 : 17,
                              weight: FontWeight.w700,
                              color: Colors.black,
                            ),
                          ),
                        ),
                        if (compact && b.createdAt != null)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.authGreenMint,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              Fmt.timeAgo(b.createdAt!),
                              style: hnStyle(11, color: AppColors.authGreenDark),
                            ),
                          )
                        else if (!compact)
                          HnStatusPill(status: b.status, small: true),
                      ],
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: BookingInfoLine(
                            icon: ServiceCategories.iconFor(b.workerSkill),
                            text: b.service,
                            size: 12.5,
                          ),
                        ),
                        Text(
                          Fmt.pkr(b.price),
                          style: hnStyle(
                            compact ? 14.5 : 16,
                            weight: FontWeight.w700,
                            color: Colors.black,
                          ),
                        ),
                      ],
                    ),
                    BookingInfoLine(
                      icon: Icons.location_on_outlined,
                      text: b.location,
                      size: 12.5,
                    ),
                    BookingInfoLine(
                      icon: Icons.calendar_today_outlined,
                      text: '${Fmt.date(b.date)} • ${b.timeSlot}',
                      size: 12.5,
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (!compact && b.description.isNotEmpty) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.authSurface,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  const Icon(Icons.chat, color: AppColors.authGreen, size: 22),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '"${b.description}"',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: hnStyle(13),
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (b.isPending) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: HnOutlineButton(
                    label: 'Decline',
                    icon: Icons.close,
                    height: compact ? 40 : 48,
                    fontSize: compact ? 13.5 : 15,
                    color: AppColors.statusRedFg,
                    onTap: busy ? null : () => _run(context, () => vm.decline(b)),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: HnPrimaryButton(
                    label: 'Accept',
                    icon: Icons.check,
                    height: compact ? 40 : 48,
                    isLoading: busy,
                    onTap: () => _run(context, () => vm.accept(b)),
                  ),
                ),
              ],
            ),
          ] else if (nextWorkerStatus(b.status) != null && !compact) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: HnMintCard(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 10,
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.check_circle,
                          color: AppColors.authGreen,
                          size: 20,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            b.status == BookingStatus.accepted
                                ? 'Customer is waiting for you.'
                                : b.status == BookingStatus.onTheWay
                                ? 'You are on the way.'
                                : 'Service in progress.',
                            style: hnStyle(12.5),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  width: 150,
                  child: HnPrimaryButton(
                    label: nextWorkerActionLabel(b.status),
                    height: 44,
                    isLoading: busy,
                    onTap: () => _run(context, () => vm.advance(b)),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
