import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hire_near_fyp/core/theme/app_colors.dart';
import 'package:hire_near_fyp/core/widgets/app_snack_bar.dart';
import 'package:hire_near_fyp/features/auth/presentation/screens/login_screen.dart';
import 'package:hire_near_fyp/features/auth/presentation/viewmodels/auth_view_model.dart';
import 'package:hire_near_fyp/features/auth/presentation/widgets/auth_background.dart';
import 'package:hire_near_fyp/features/auth/presentation/widgets/labeled_input_field.dart';
import 'package:hire_near_fyp/features/auth/presentation/widgets/social_login_buttons.dart';
import 'package:hire_near_fyp/features/home/presentation/screens/main_screen.dart';
import 'package:hire_near_fyp/features/profile/presentation/viewmodels/profile_view_model.dart';
import 'package:hire_near_fyp/features/worker/presentation/screens/worker_dashboard_screen.dart';
import 'package:provider/provider.dart';

class RegisterScreen extends StatefulWidget {
  /// 'user' (customer) or 'worker'.
  final String initialRole;

  /// True when opened from the Login screen, so "Sign In" just goes back.
  final bool cameFromLogin;

  const RegisterScreen({
    super.key,
    this.initialRole = 'user',
    this.cameFromLogin = true,
  });

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  final phoneController = TextEditingController();

  late String _selectedRole = widget.initialRole;
  bool _showRoleInfo = true;
  bool _hidePassword = true;
  bool _hideConfirmPassword = true;
  String? _formError;

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    phoneController.dispose();
    super.dispose();
  }

  void _comingSoon(String what) {
    AppSnackBar.showWarning(context, '$what is coming soon');
  }

  void _goToSignIn() {
    if (widget.cameFromLogin) {
      Navigator.pop(context);
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
    }
  }

  Future<void> _signUp() async {
    if (passwordController.text != confirmPasswordController.text) {
      setState(() => _formError = 'Passwords do not match');
      return;
    }
    setState(() => _formError = null);

    final authViewModel = context.read<AuthViewModel>();
    final profileViewModel = context.read<ProfileViewModel>();

    await authViewModel.register(
      nameController.text.trim(),
      emailController.text.trim(),
      passwordController.text.trim(),
      phoneController.text.trim(),
      _selectedRole,
    );
    await profileViewModel.loadProfile();

    if (!mounted || !authViewModel.isLoggedIn) return;

    final user = authViewModel.currentUser;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => user?.activeRole == 'worker'
            ? const WorkerDashboardScreen()
            : const MainScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authViewModel = context.watch<AuthViewModel>();
    final error = _formError ?? authViewModel.errorMessage;

    return Scaffold(
      backgroundColor: Colors.white,
      body: AuthBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildHeader(),
                const SizedBox(height: 24),
                Text(
                  'Create Your Account',
                  style: GoogleFonts.poppins(
                    fontSize: 30,
                    fontWeight: FontWeight.w700,
                    color: Colors.black,
                    height: 1.1,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Join HireNear and get started today',
                  style: GoogleFonts.poppins(
                    fontSize: 17,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 20),
                _buildRoleToggle(),
                if (_showRoleInfo) ...[
                  const SizedBox(height: 14),
                  _buildRoleInfo(),
                ],
                const SizedBox(height: 14),
                LabeledInputField(
                  icon: Icons.person_outline,
                  label: 'Full Name',
                  hint: 'Enter your full name',
                  controller: nameController,
                ),
                LabeledInputField(
                  icon: Icons.mail_outline,
                  label: 'Email Address',
                  hint: 'you@example.com',
                  controller: emailController,
                  keyboardType: TextInputType.emailAddress,
                ),
                LabeledInputField(
                  icon: Icons.phone_outlined,
                  label: 'Phone Number',
                  hint: '+92 300 1234567',
                  controller: phoneController,
                  keyboardType: TextInputType.phone,
                  trailing: _VerifyButton(
                    onTap: () => _comingSoon('Phone verification'),
                  ),
                ),
                LabeledInputField(
                  icon: Icons.lock_outline,
                  label: 'Password',
                  hint: 'Create a strong password',
                  controller: passwordController,
                  obscureText: _hidePassword,
                  trailing: _EyeToggle(
                    hidden: _hidePassword,
                    onTap: () => setState(() => _hidePassword = !_hidePassword),
                  ),
                ),
                LabeledInputField(
                  icon: Icons.lock_outline,
                  label: 'Confirm Password',
                  hint: 'Confirm your password',
                  controller: confirmPasswordController,
                  obscureText: _hideConfirmPassword,
                  trailing: _EyeToggle(
                    hidden: _hideConfirmPassword,
                    onTap: () => setState(
                      () => _hideConfirmPassword = !_hideConfirmPassword,
                    ),
                  ),
                ),
                const SizedBox(height: 2),
                const _WelcomeBonusCard(),
                const SizedBox(height: 16),
                _SignUpButton(
                  isLoading: authViewModel.isLoading,
                  onTap: authViewModel.isLoading ? null : _signUp,
                ),
                if (error != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: Text(
                      error,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(
                        color: Colors.red,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                const SizedBox(height: 18),
                const OrDivider(text: 'Or sign up with'),
                const SizedBox(height: 14),
                Row(
                  children: [
                    for (final p in const [
                      SocialProvider.google,
                      SocialProvider.apple,
                      SocialProvider.facebook,
                    ]) ...[
                      if (p != SocialProvider.google) const SizedBox(width: 12),
                      Expanded(
                        child: SocialButton(
                          provider: p,
                          width: double.infinity,
                          height: 54,
                          onTap: () => _comingSoon(
                            '${p.name[0].toUpperCase()}${p.name.substring(1)} sign-up',
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 22),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Already have an account?',
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        color: Colors.black87,
                      ),
                    ),
                    TextButton(
                      onPressed: _goToSignIn,
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                      ),
                      child: Text(
                        'Sign In',
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: AppColors.authGreen,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Material(
          color: AppColors.authSurface,
          shape: const CircleBorder(),
          elevation: 1,
          shadowColor: Colors.black26,
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: () => Navigator.maybePop(context),
            child: const SizedBox(
              width: 56,
              height: 56,
              child: Icon(Icons.chevron_left, size: 32, color: Colors.black),
            ),
          ),
        ),
        const Spacer(),
        TextButton.icon(
          onPressed: () => _comingSoon('Help'),
          icon: const Icon(
            Icons.headset_mic_outlined,
            color: AppColors.authGreen,
            size: 26,
          ),
          label: Text(
            'Need Help?',
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: AppColors.authGreenDark,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRoleToggle() {
    Widget option(String role, IconData icon, String label) {
      final selected = _selectedRole == role;
      return Expanded(
        child: GestureDetector(
          onTap: () => setState(() {
            _selectedRole = role;
            _showRoleInfo = true;
          }),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            height: 56,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(30),
              gradient: selected
                  ? const LinearGradient(
                      colors: [AppColors.authGreen, AppColors.authGreenDark],
                    )
                  : null,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  size: 30,
                  color: selected ? Colors.white : Colors.black,
                ),
                const SizedBox(width: 10),
                Text(
                  label,
                  style: GoogleFonts.poppins(
                    fontSize: 17,
                    fontWeight: FontWeight.w500,
                    color: selected ? Colors.white : Colors.black,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: AppColors.authSurface,
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: AppColors.authFieldBorder),
      ),
      child: Row(
        children: [
          option('user', Icons.person, 'Customer'),
          option('worker', Icons.engineering, 'Worker'),
        ],
      ),
    );
  }

  Widget _buildRoleInfo() {
    final text = _selectedRole == 'worker'
        ? 'As a worker, you can offer your skills and get hired by customers nearby.'
        : 'As a customer, you can find and book verified professionals easily.';

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
      decoration: BoxDecoration(
        color: AppColors.authGreenMint,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.authGreenBorder),
      ),
      child: Row(
        children: [
          const Icon(Icons.verified_user, color: AppColors.authGreen, size: 34),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              text,
              style: GoogleFonts.poppins(
                fontSize: 14,
                height: 1.35,
                color: Colors.black87,
              ),
            ),
          ),
          IconButton(
            onPressed: () => setState(() => _showRoleInfo = false),
            icon: const Icon(Icons.close, color: Colors.black54),
          ),
        ],
      ),
    );
  }
}

class _VerifyButton extends StatelessWidget {
  final VoidCallback onTap;
  const _VerifyButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.authGreen,
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
          child: Text(
            'Verify',
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}

class _EyeToggle extends StatelessWidget {
  final bool hidden;
  final VoidCallback onTap;
  const _EyeToggle({required this.hidden, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onTap,
      icon: Icon(
        hidden ? Icons.visibility_off_outlined : Icons.visibility_outlined,
        size: 28,
        color: Colors.black87,
      ),
    );
  }
}

class _WelcomeBonusCard extends StatelessWidget {
  const _WelcomeBonusCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        color: AppColors.authGreenMint,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.authGreenBorder),
      ),
      child: Row(
        children: [
          const Icon(Icons.card_giftcard, color: AppColors.authGreen, size: 40),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Welcome Bonus',
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Colors.black,
                  ),
                ),
                Text(
                  'Get 10% discount on your first booking!',
                  style: GoogleFonts.poppins(
                    fontSize: 13.5,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
          ),
          const Text('🎉', style: TextStyle(fontSize: 30)),
        ],
      ),
    );
  }
}

class _SignUpButton extends StatelessWidget {
  final bool isLoading;
  final VoidCallback? onTap;
  const _SignUpButton({required this.isLoading, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(
            color: AppColors.authGreen.withValues(alpha: 0.3),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(32),
          onTap: onTap,
          child: Ink(
            height: 58,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(32),
              gradient: const LinearGradient(
                colors: [AppColors.authGreen, AppColors.authGreenDark],
              ),
            ),
            child: Center(
              child: isLoading
                  ? const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2.5,
                      ),
                    )
                  : Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Sign Up',
                          style: GoogleFonts.poppins(
                            fontSize: 19,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(width: 10),
                        const Icon(
                          Icons.arrow_forward,
                          color: Colors.white,
                          size: 24,
                        ),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
