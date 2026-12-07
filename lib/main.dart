import 'package:flutter/material.dart';
import 'package:hire_near_fyp/core/theme/app_theme.dart';
import 'package:hire_near_fyp/features/auth/presentation/viewmodels/auth_view_model.dart';
import 'package:hire_near_fyp/features/booking/presentation/viewmodels/booking_view_model.dart';
import 'package:hire_near_fyp/features/category/presentation/viewmodels/category_view_model.dart';
import 'package:hire_near_fyp/features/favorites/presentation/viewmodels/favorites_view_model.dart';
import 'package:hire_near_fyp/features/notifications/presentation/viewmodels/notification_view_model.dart';
import 'package:hire_near_fyp/features/review/presentation/viewmodels/review_view_model.dart';
import 'package:hire_near_fyp/features/search/presentation/viewmodels/search_view_model.dart';
import 'package:hire_near_fyp/features/splash/presentation/screens/splash_screen.dart';
import 'package:hire_near_fyp/features/worker/presentation/viewmodels/worker_dashboard_view_model.dart';
import 'package:hire_near_fyp/features/profile/presentation/viewmodels/profile_view_model.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthViewModel()),
        ChangeNotifierProvider(create: (_) => ProfileViewModel()),
        ChangeNotifierProvider(create: (context) => BookingViewModel()),
        ChangeNotifierProvider(create: (context) => SearchViewModel()),
        ChangeNotifierProvider(create: (_) => CategoryViewModel()),
        ChangeNotifierProvider(create: (_) => WorkerDashboardViewModel()),

        ChangeNotifierProvider(create: (_) => NotificationViewModel()),
        ChangeNotifierProvider(create: (_) => ReviewViewModel()),
        ChangeNotifierProvider(create: (_) => FavoritesViewModel()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.theme,

        home: SplashScreen(),
      ),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).appBarTheme.backgroundColor,

        title: Text('HireNear', style: Theme.of(context).textTheme.bodyLarge),
        centerTitle: true,
      ),
      body: Text('Developer Muhammad Zahidullah'),
    );
  }
}
