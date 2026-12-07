import 'dart:async';

import 'package:flutter/material.dart';
import 'package:hire_near_fyp/features/auth/presentation/viewmodels/auth_view_model.dart';
import 'package:hire_near_fyp/features/auth/presentation/screens/role_selection_screen.dart';
import 'package:hire_near_fyp/features/home/presentation/screens/main_screen.dart';
import 'package:provider/provider.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();

    Future.delayed(const Duration(seconds: 2), () async {
      final authProvider = context.read<AuthViewModel>();

      await authProvider.checkAuthState();

      if (!mounted) return;

      if (authProvider.isLoggedIn) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => MainScreen()),
        );
      } else {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const RoleSelectionScreen()),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white, // ← white background
      body: Center(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: Image.asset(
            'assets/images/splash_image.png',
            fit: BoxFit.contain, // ← shows full image
            width: double.infinity,
          ),
        ),
      ),
    );
  }
}
