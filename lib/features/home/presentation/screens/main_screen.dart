import 'package:flutter/material.dart';
import 'package:hire_near_fyp/features/booking/presentation/screens/bookings_screen.dart';
import 'package:hire_near_fyp/features/home/presentation/screens/home_screen.dart';
import 'package:hire_near_fyp/features/chat/presentation/screens/messages_screen.dart';
import 'package:hire_near_fyp/features/home/presentation/widgets/bottom_nav_bar.dart';
import 'package:hire_near_fyp/features/profile/presentation/screens/profile_screen.dart';
//import 'package:hire_near_fyp/features/home/screens/home_screen.dart';
//import 'package:hire_near_fyp/features/become_worker/screens/become_worker_screen.dart';
//import 'package:hire_near_fyp/features/home/presentation/screens/home_screen.dart';
//import 'package:hire_near_fyp/feature/auth/screens/profile_screen.dart';

//import 'package:hire_near_fyp/features/home/presentation/widgets/bottom_nav_bar.dart';
class MainScreen extends StatefulWidget {
  final int initialIndex;
  const MainScreen({super.key, this.initialIndex = 0});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  late int currentIndex;

  List<Widget> screens = [
    HomeScreen(),
    BookingsScreen(),
    MessagesScreen(),
    ProfileScreen(),
  ];

  @override
  void initState() {
    super.initState();
    currentIndex = widget.initialIndex;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: screens[currentIndex],
      bottomNavigationBar: BottomNavBar(
        currentIndex: currentIndex,
        onTap: (index) {
          setState(() {
            currentIndex = index;
          });
        },
      ),
    );
  }
}
