import 'package:hire_near_fyp/core/theme/app_colors.dart';
import 'package:flutter/material.dart';

class BottomNavBar extends StatelessWidget {
  final Function(int) onTap;
  final int currentIndex;
  const BottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    // int currentIndex = 0;
    // final List<Widget> screens = [
    //   HomeScreen(),
    //   //BookingScreen(),
    //   //MessagesScreen(),
    //   ProfileScreen(),
    // ];
    return BottomNavigationBar(
      //currentIndex=currentIndex;
      onTap: onTap,
      currentIndex: currentIndex,
      selectedItemColor: AppColors.primary,
      unselectedItemColor: Colors.grey,
      backgroundColor: Colors.white,
      type: BottomNavigationBarType.fixed,

      items: [
        BottomNavigationBarItem(label: 'Home', icon: Icon(Icons.home)),
        BottomNavigationBarItem(
          label: 'Booking',
          icon: Icon(Icons.calendar_month_outlined),
        ),
        BottomNavigationBarItem(label: 'Messages', icon: Icon(Icons.chat)),
        BottomNavigationBarItem(
          label: 'Profile',
          icon: Icon(Icons.person_2_outlined),
        ),
      ],
    );
  }
}
