import 'package:flutter/material.dart';
import 'package:hire_near_fyp/core/widgets/hn_background.dart';
import 'package:hire_near_fyp/core/widgets/hn_logo.dart';
import 'package:hire_near_fyp/core/widgets/hn_widgets.dart';
import 'package:hire_near_fyp/features/booking/presentation/viewmodels/booking_view_model.dart';
import 'package:hire_near_fyp/features/booking/presentation/widgets/booking_widgets.dart';
import 'package:hire_near_fyp/features/booking/presentation/widgets/customer_booking_card.dart';
import 'package:hire_near_fyp/features/home/presentation/screens/main_screen.dart';
import 'package:hire_near_fyp/features/notifications/presentation/widgets/notification_bell.dart';
import 'package:provider/provider.dart';

/// The customer's "My Bookings" tab.
class BookingsScreen extends StatefulWidget {
  const BookingsScreen({super.key});

  @override
  State<BookingsScreen> createState() => _BookingsScreenState();
}

class _BookingsScreenState extends State<BookingsScreen> {
  BookingFilter _filter = BookingFilter.all;

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<BookingViewModel>();
    final list = vm.filtered(_filter);

    return HnBackground(
      child: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            const Row(
              children: [
                SizedBox(width: 46),
                Expanded(child: Center(child: HnWordmark())),
                NotificationBell(),
              ],
            ),
            const SizedBox(height: 10),
            const HnPageTitle(
              title: 'My Bookings',
              subtitle: 'Track your service requests',
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final f in BookingFilter.values)
                  HnChoiceChip(
                    label: '${f.label} (${vm.count(f)})',
                    selected: f == _filter,
                    onTap: () => setState(() => _filter = f),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            if (!vm.loaded)
              const HnLoader()
            else if (list.isEmpty)
              HnEmptyState(
                icon: Icons.calendar_month_outlined,
                title: _filter == BookingFilter.all
                    ? 'No bookings yet'
                    : 'No ${_filter.label.toLowerCase()} bookings',
                message: 'Book a trusted professional from Home.',
                action: _filter == BookingFilter.all
                    ? SizedBox(
                        width: 200,
                        child: HnPrimaryButton(
                          label: 'Find a Worker',
                          height: 48,
                          onTap: () => MainScreen.goToTab(context, 0),
                        ),
                      )
                    : null,
              )
            else
              for (final b in list) CustomerBookingCard(booking: b),
          ],
        ),
      ),
    );
  }
}
