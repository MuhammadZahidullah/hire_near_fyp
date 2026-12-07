import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hire_near_fyp/core/theme/app_colors.dart';
import 'package:hire_near_fyp/core/widgets/app_snack_bar.dart';
import 'package:hire_near_fyp/features/auth/presentation/screens/login_screen.dart';
import 'package:hire_near_fyp/features/auth/presentation/screens/register_screen.dart';
import 'package:hire_near_fyp/features/auth/presentation/widgets/hire_near_logo.dart';
import 'package:hire_near_fyp/features/auth/presentation/widgets/role_card.dart';
import 'package:hire_near_fyp/features/auth/presentation/widgets/social_login_buttons.dart';

/// Welcome screen shown to signed-out users: pick Customer or Worker,
/// then continue to Create Account with that role selected.
class RoleSelectionScreen extends StatefulWidget {
  const RoleSelectionScreen({super.key});

  @override
  State<RoleSelectionScreen> createState() => _RoleSelectionScreenState();
}

class _RoleSelectionScreenState extends State<RoleSelectionScreen> {
  String _selectedRole = 'user';

  void _continueAs(String role) {
    setState(() => _selectedRole = role);
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => RegisterScreen(initialRole: role, cameFromLogin: false),
      ),
    );
  }

  void _skip() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  void _comingSoon(String what) {
    AppSnackBar.showWarning(context, '$what is coming soon');
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.sizeOf(context).height;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // Soft green wash behind the top half.
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.white,
                    AppColors.authGreenMint.withValues(alpha: 0.6),
                    Colors.white,
                  ],
                  stops: const [0, 0.45, 0.6],
                ),
              ),
            ),
          ),
          Positioned(
            top: -60,
            right: -50,
            child: Container(
              width: 170,
              height: 170,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.authGreenMint.withValues(alpha: 0.8),
              ),
            ),
          ),
          SafeArea(
            bottom: false,
            child: SingleChildScrollView(
              child: Column(
                children: [
                  // Skip
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: _skip,
                      style: TextButton.styleFrom(
                        foregroundColor: Colors.black,
                        padding: const EdgeInsets.fromLTRB(16, 8, 20, 0),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Skip',
                            style: GoogleFonts.poppins(
                              fontSize: 18,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Icon(Icons.chevron_right, size: 24),
                        ],
                      ),
                    ),
                  ),
                  const HireNearLogo(),

                  // Illustration, with the white card overlapping its bottom.
                  SizedBox(
                    height: screenHeight * 0.30,
                    width: double.infinity,
                    child: Image.asset(
                      'assets/images/welcome_hero.png',
                      fit: BoxFit.cover,
                      alignment: Alignment.topCenter,
                    ),
                  ),
                  Transform.translate(
                    offset: const Offset(0, -34),
                    child: _buildRoleCard(),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRoleCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 24),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.elliptical(220, 44)),
      ),
      child: Column(
        children: [
          Text(
            'Choose Your Role',
            style: GoogleFonts.poppins(
              fontSize: 28,
              fontWeight: FontWeight.w700,
              color: Colors.black,
            ),
          ),
          Text(
            'Get the best experience\naccording to your needs',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 16,
              height: 1.3,
              color: Colors.black54,
            ),
          ),
          const SizedBox(height: 18),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: RoleCard(
                    icon: Icons.person,
                    title: "I'm a Customer",
                    subtitle: 'Find skilled professionals for your tasks',
                    selected: _selectedRole == 'user',
                    onSelect: () => setState(() => _selectedRole = 'user'),
                    onContinue: () => _continueAs('user'),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: RoleCard(
                    icon: Icons.engineering,
                    title: "I'm a Worker",
                    subtitle: 'Offer your skills and earn money',
                    selected: _selectedRole == 'worker',
                    onSelect: () => setState(() => _selectedRole = 'worker'),
                    onContinue: () => _continueAs('worker'),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          const OrDivider(text: 'Or continue with'),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (final p in SocialProvider.values)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: SocialButton(
                    provider: p,
                    width: 58,
                    height: 58,
                    circle: true,
                    onTap: () => _comingSoon(_providerName(p)),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 22),
          Text(
            'By continuing, you agree to our',
            style: GoogleFonts.poppins(fontSize: 13, color: Colors.black54),
          ),
          RichText(
            text: TextSpan(
              style: GoogleFonts.poppins(fontSize: 13, color: Colors.black54),
              children: const [
                TextSpan(
                  text: 'Terms & Conditions',
                  style: TextStyle(
                    color: AppColors.authGreenDark,
                    decoration: TextDecoration.underline,
                  ),
                ),
                TextSpan(text: ' and '),
                TextSpan(
                  text: 'Privacy Policy',
                  style: TextStyle(
                    color: AppColors.authGreenDark,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _providerName(SocialProvider p) {
    switch (p) {
      case SocialProvider.google:
        return 'Google sign-in';
      case SocialProvider.apple:
        return 'Apple sign-in';
      case SocialProvider.facebook:
        return 'Facebook sign-in';
      case SocialProvider.phone:
        return 'Phone sign-in';
    }
  }
}
