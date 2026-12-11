import 'package:flutter/material.dart';
import 'package:hire_near_fyp/app/session.dart';
import 'package:hire_near_fyp/features/auth/presentation/viewmodels/auth_view_model.dart';
import 'package:hire_near_fyp/features/become_worker/presentation/screens/become_professional_screen.dart';
import 'package:hire_near_fyp/features/home/presentation/screens/main_screen.dart';
import 'package:hire_near_fyp/features/profile/presentation/viewmodels/profile_view_model.dart';
import 'package:hire_near_fyp/features/wallet/presentation/screens/earnings_screen.dart';
import 'package:hire_near_fyp/features/worker/presentation/screens/worker_bookings_screen.dart';
import 'package:hire_near_fyp/features/worker/presentation/screens/worker_dashboard_screen.dart';
import 'package:hire_near_fyp/features/worker/presentation/screens/worker_profile_screen.dart';
import 'package:hire_near_fyp/features/worker/presentation/viewmodels/worker_dashboard_view_model.dart';
import 'package:provider/provider.dart';

/// The worker app: Dashboard, Bookings, Earnings and Profile tabs.
class WorkerShell extends StatefulWidget {
  final int initialIndex;
  const WorkerShell({super.key, this.initialIndex = 0});

  static void goToTab(BuildContext context, int index) {
    context.findAncestorStateOfType<_WorkerShellState>()?.setTab(index);
  }

  @override
  State<WorkerShell> createState() => _WorkerShellState();
}

class _WorkerShellState extends State<WorkerShell> {
  late int _index = widget.initialIndex;

  void setTab(int i) => setState(() => _index = i);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      var uid = context.read<AuthViewModel>().currentUser?.id;
      if (uid == null) {
        await context.read<ProfileViewModel>().loadProfile();
        if (!mounted) return;
        uid = context.read<ProfileViewModel>().user?.id;
      }
      if (uid != null && mounted) {
        startSession(context, uid);
        context.read<ProfileViewModel>().setOnline(true);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final me = context.watch<ProfileViewModel>().user;
    // Workers must finish their profile before using the worker app.
    if (me != null && !me.hasWorkerProfile) {
      return const BecomeProfessionalScreen(onboarding: true);
    }
    final pending = context.watch<WorkerDashboardViewModel>().pendingBookings.length;
    return Scaffold(
      backgroundColor: Colors.white,
      body: IndexedStack(
        index: _index,
        children: const [
          WorkerDashboardScreen(),
          WorkerBookingsScreen(),
          EarningsScreen(),
          MyWorkerProfileScreen(),
        ],
      ),
      bottomNavigationBar: HnBottomNav(
        currentIndex: _index,
        onTap: setTab,
        items: [
          const HnNavItem(Icons.home_outlined, Icons.home_rounded, 'Dashboard'),
          HnNavItem(
            Icons.calendar_month_outlined,
            Icons.calendar_month,
            'Bookings',
            badge: pending,
          ),
          const HnNavItem(
            Icons.account_balance_wallet_outlined,
            Icons.account_balance_wallet,
            'Earnings',
          ),
          const HnNavItem(Icons.person_outline, Icons.person, 'Profile'),
        ],
      ),
    );
  }
}
