import 'package:flutter/material.dart';
import 'package:hire_near_fyp/core/theme/hn_text.dart';
import 'package:hire_near_fyp/core/widgets/hn_background.dart';
import 'package:hire_near_fyp/core/widgets/hn_widgets.dart';
import 'package:hire_near_fyp/features/booking/presentation/widgets/booking_widgets.dart';
import 'package:hire_near_fyp/features/notifications/presentation/widgets/notification_bell.dart';
import 'package:hire_near_fyp/features/worker/presentation/viewmodels/worker_dashboard_view_model.dart';
import 'package:hire_near_fyp/features/worker/presentation/widgets/worker_booking_card.dart';
import 'package:provider/provider.dart';

/// The worker's "My Bookings" tab.
class WorkerBookingsScreen extends StatefulWidget {
  const WorkerBookingsScreen({super.key});

  @override
  State<WorkerBookingsScreen> createState() => _WorkerBookingsScreenState();
}

class _WorkerBookingsScreenState extends State<WorkerBookingsScreen> {
  WorkerBookingTab _tab = WorkerBookingTab.pending;

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<WorkerDashboardViewModel>();
    final list = vm.tab(_tab);

    return HnBackground(
      child: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Row(
                children: [
                  const SizedBox(width: 46),
                  Expanded(
                    child: Text(
                      'My Bookings',
                      textAlign: TextAlign.center,
                      style: hnStyle(26, weight: FontWeight.w700, color: Colors.black),
                    ),
                  ),
                  const NotificationBell(),
                ],
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 48,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                children: [
                  for (final t in WorkerBookingTab.values)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: HnChoiceChip(
                        label: '${t.label} (${vm.tab(t).length})',
                        selected: t == _tab,
                        onTap: () => setState(() => _tab = t),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: !vm.loaded
                  ? const HnLoader()
                  : list.isEmpty
                  ? SingleChildScrollView(
                      child: HnEmptyState(
                        icon: Icons.event_available_outlined,
                        title: 'No ${_tab.label.toLowerCase()} bookings',
                        message: _tab == WorkerBookingTab.pending
                            ? 'New requests from customers show up here.'
                            : null,
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                      itemCount: list.length,
                      itemBuilder: (_, i) => WorkerBookingCard(booking: list[i]),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
