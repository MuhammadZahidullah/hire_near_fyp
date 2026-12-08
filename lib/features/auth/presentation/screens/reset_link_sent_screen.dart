import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hire_near_fyp/core/theme/app_colors.dart';
import 'package:hire_near_fyp/features/auth/presentation/widgets/auth_background.dart';
import 'package:hire_near_fyp/features/auth/presentation/widgets/auth_buttons.dart';
import 'package:hire_near_fyp/features/auth/presentation/widgets/auth_illustration.dart';

/// "Password Reset Sent!" shown after the reset email goes out.
/// It replaces Forgot Password, so "Back to Sign In" just pops.
class ResetLinkSentScreen extends StatelessWidget {
  final String email;

  const ResetLinkSentScreen({super.key, required this.email});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: AuthBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 40, 20, 110),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Center(child: SuccessCheckIllustration(size: 220)),
                const SizedBox(height: 18),
                Text(
                  'Password Reset Sent!',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 27,
                    fontWeight: FontWeight.w700,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  "We've sent a password reset link\nto $email",
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    height: 1.4,
                    color: Colors.black54,
                  ),
                ),
                const SizedBox(height: 24),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.authGreenMint,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppColors.authGreenBorder),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 54,
                        height: 54,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(
                          Icons.mail_outline,
                          color: AppColors.authGreen,
                          size: 32,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Text(
                          'Check your inbox and follow the link to reset your password.',
                          style: GoogleFonts.poppins(
                            fontSize: 14.5,
                            height: 1.4,
                            color: Colors.black87,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                AuthPrimaryButton(
                  label: 'Back to Sign In',
                  showArrow: false,
                  onTap: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
