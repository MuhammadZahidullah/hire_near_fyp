import 'package:flutter/material.dart';
import 'package:hire_near_fyp/app/session.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hire_near_fyp/features/auth/presentation/widgets/auth_background.dart';
import 'package:hire_near_fyp/features/auth/presentation/widgets/auth_buttons.dart';
import 'package:hire_near_fyp/features/auth/presentation/widgets/auth_illustration.dart';
import 'package:hire_near_fyp/features/auth/presentation/viewmodels/auth_view_model.dart';
import 'package:provider/provider.dart';

/// "Welcome to HireNear!" shown once after an account is created.
///
/// To use the illustration from the design, save it as
/// `assets/images/welcome_success.png`; until then a green check is shown.
class WelcomeSuccessScreen extends StatelessWidget {
  const WelcomeSuccessScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.sizeOf(context).height;

    return Scaffold(
      backgroundColor: Colors.white,
      body: AuthBackground(
        footer: AuthFooter.skyline,
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 140),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  height: height * 0.38,
                  child: Image.asset(
                    'assets/images/welcome_success.png',
                    fit: BoxFit.contain,
                    errorBuilder: (_, _, _) => const Center(
                      child: SuccessCheckIllustration(size: 240),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Welcome to HireNear!',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Your account has been created\nsuccessfully.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    height: 1.4,
                    color: Colors.black54,
                  ),
                ),
                const SizedBox(height: 30),
                AuthPrimaryButton(
                  label: 'Go to Home',
                  onTap: () => goHome(
                    context,
                    context.read<AuthViewModel>().currentUser?.activeRole,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
