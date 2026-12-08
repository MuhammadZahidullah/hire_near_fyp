import 'package:flutter/material.dart';
import 'package:hire_near_fyp/app/session.dart';
import 'package:hire_near_fyp/core/theme/app_colors.dart';
import 'package:hire_near_fyp/core/theme/hn_text.dart';
import 'package:hire_near_fyp/core/widgets/hn_widgets.dart';
import 'package:hire_near_fyp/features/auth/presentation/viewmodels/auth_view_model.dart';
import 'package:hire_near_fyp/features/booking/presentation/screens/bookings_screen.dart';
import 'package:hire_near_fyp/features/chat/presentation/screens/messages_screen.dart';
import 'package:hire_near_fyp/features/chat/presentation/viewmodels/chat_view_model.dart';
import 'package:hire_near_fyp/features/home/presentation/screens/home_screen.dart';
import 'package:hire_near_fyp/features/profile/presentation/screens/profile_screen.dart';
import 'package:hire_near_fyp/features/profile/presentation/viewmodels/profile_view_model.dart';
import 'package:provider/provider.dart';

/// The customer app: Home, Bookings, Messages and Profile tabs.
class MainScreen extends StatefulWidget {
  final int initialIndex;
  const MainScreen({super.key, this.initialIndex = 0});

  /// Switches tab from anywhere inside the customer app.
  static void goToTab(BuildContext context, int index) {
    context.findAncestorStateOfType<_MainScreenState>()?.setTab(index);
  }

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  late int _index = widget.initialIndex;

  void setTab(int index) => setState(() => _index = index);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final auth = context.read<AuthViewModel>();
      var uid = auth.currentUser?.id;
      if (uid == null) {
        await context.read<ProfileViewModel>().loadProfile();
        if (!mounted) return;
        uid = context.read<ProfileViewModel>().user?.id;
      }
      if (uid != null && mounted) startSession(context, uid);
    });
  }

  @override
  Widget build(BuildContext context) {
    final unread = context.watch<ChatViewModel>().totalUnread;
    return Scaffold(
      backgroundColor: Colors.white,
      body: IndexedStack(
        index: _index,
        children: const [
          HomeScreen(),
          BookingsScreen(),
          MessagesScreen(),
          ProfileScreen(),
        ],
      ),
      bottomNavigationBar: HnBottomNav(
        currentIndex: _index,
        onTap: setTab,
        items: [
          const HnNavItem(Icons.home_outlined, Icons.home_rounded, 'Home'),
          const HnNavItem(
            Icons.calendar_month_outlined,
            Icons.calendar_month,
            'Bookings',
          ),
          HnNavItem(
            Icons.chat_bubble_outline,
            Icons.chat_bubble,
            'Messages',
            badge: unread,
          ),
          const HnNavItem(Icons.person_outline, Icons.person, 'Profile'),
        ],
      ),
    );
  }
}

class HnNavItem {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final int badge;
  const HnNavItem(this.icon, this.activeIcon, this.label, {this.badge = 0});
}

/// Rounded white bottom bar with a green underline on the active tab.
class HnBottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final List<HnNavItem> items;

  const HnBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.07),
            blurRadius: 16,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 70,
          child: Row(
            children: [
              for (var i = 0; i < items.length; i++)
                Expanded(child: _item(i, items[i])),
            ],
          ),
        ),
      ),
    );
  }

  Widget _item(int i, HnNavItem item) {
    final active = i == currentIndex;
    final color = active ? AppColors.authGreenDark : Colors.black87;
    return InkWell(
      onTap: () => onTap(i),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Icon(active ? item.activeIcon : item.icon, color: color, size: 27),
              if (item.badge > 0)
                Positioned(
                  right: -12,
                  top: -8,
                  child: HnCountBadge(count: item.badge),
                ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            item.label,
            style: hnStyle(
              12.5,
              weight: active ? FontWeight.w600 : FontWeight.w500,
              color: color,
            ),
          ),
          const SizedBox(height: 3),
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            height: 3,
            width: active ? 44 : 0,
            decoration: BoxDecoration(
              color: AppColors.authGreen,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ],
      ),
    );
  }
}
