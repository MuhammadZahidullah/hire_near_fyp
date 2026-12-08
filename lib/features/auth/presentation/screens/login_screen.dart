import 'package:flutter/material.dart';
import 'package:hire_near_fyp/app/session.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hire_near_fyp/core/theme/app_colors.dart';
import 'package:hire_near_fyp/core/widgets/app_snack_bar.dart';
import 'package:hire_near_fyp/features/auth/presentation/screens/forgot_password_screen.dart';
import 'package:hire_near_fyp/features/auth/presentation/screens/register_screen.dart';
import 'package:hire_near_fyp/features/auth/presentation/viewmodels/auth_view_model.dart';
import 'package:hire_near_fyp/features/auth/presentation/widgets/auth_background.dart';
import 'package:hire_near_fyp/features/auth/presentation/widgets/auth_buttons.dart';
import 'package:hire_near_fyp/features/auth/presentation/widgets/auth_role_toggle.dart';
import 'package:hire_near_fyp/features/auth/presentation/widgets/auth_text_field.dart';
import 'package:hire_near_fyp/features/auth/presentation/widgets/hire_near_logo.dart';
import 'package:hire_near_fyp/features/auth/presentation/widgets/social_login_buttons.dart';
import 'package:hire_near_fyp/features/auth/presentation/widgets/terms_checkbox.dart';
import 'package:hire_near_fyp/features/profile/presentation/viewmodels/profile_view_model.dart';
import 'package:provider/provider.dart';

/// "Welcome Back" sign-in screen.
class LoginScreen extends StatefulWidget {
  /// 'user' (customer) or 'worker'; used when opening Sign Up from here.
  final String initialRole;

  const LoginScreen({super.key, this.initialRole = 'user'});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  late String _role = widget.initialRole;
  bool _hidePassword = true;
  bool _rememberMe = true;
  String? _formError;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<AuthViewModel>().clearError();
    });
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    final login = emailController.text.trim();
    final password = passwordController.text;

    String? problem;
    if (login.isEmpty || password.isEmpty) {
      problem = 'Enter your email and password';
    } else if (!login.contains('@')) {
      problem = 'Phone sign-in is coming soon. Please use your email';
    }
    setState(() => _formError = problem);
    if (problem != null) return;

    final authViewModel = context.read<AuthViewModel>();
    final profileViewModel = context.read<ProfileViewModel>();

    await authViewModel.login(login, password);
    if (!authViewModel.isLoggedIn) return;
    await profileViewModel.loadProfile();

    if (!mounted) return;
    goHome(context, authViewModel.currentUser?.activeRole);
  }

  void _openSignUp() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => RegisterScreen(initialRole: _role, cameFromLogin: true),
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
        footer: AuthFooter.skyline,
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 130),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Center(
                  child: HireNearLogo(scale: 0.8, showTagline: false),
                ),
                const SizedBox(height: 18),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Welcome Back ',
                      style: GoogleFonts.poppins(
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                        color: Colors.black,
                      ),
                    ),
                    const Text('👋', style: TextStyle(fontSize: 26)),
                  ],
                ),
                Text(
                  'Sign in to your account',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    color: Colors.black54,
                  ),
                ),
                const SizedBox(height: 20),
                AuthRoleToggle(
                  role: _role,
                  onChanged: (role) => setState(() => _role = role),
                ),
                const SizedBox(height: 22),
                AuthTextField(
                  icon: Icons.mail_outline,
                  hint: 'Email or Phone Number',
                  controller: emailController,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                ),
                AuthTextField(
                  icon: Icons.lock_outline,
                  hint: 'Password',
                  controller: passwordController,
                  obscureText: _hidePassword,
                  textInputAction: TextInputAction.done,
                  trailing: PasswordEyeToggle(
                    hidden: _hidePassword,
                    onTap: () => setState(() => _hidePassword = !_hidePassword),
                  ),
                ),
                Row(
                  children: [
                    Expanded(
                      child: AuthCheckbox(
                        value: _rememberMe,
                        onChanged: (v) => setState(() => _rememberMe = v),
                        label: Text(
                          'Remember me',
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            color: Colors.black87,
                          ),
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ForgotPasswordScreen(
                            initialEmail: emailController.text.trim(),
                          ),
                        ),
                      ),
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                      ),
                      child: Text(
                        'Forgot Password?',
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.authGreenDark,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                AuthPrimaryButton(
                  label: 'Sign In',
                  isLoading: authViewModel.isLoading,
                  onTap: _signIn,
                ),
                if (error != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: Text(
                      error,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(
                        color: AppColors.authRequired,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                const SizedBox(height: 22),
                const OrDivider(text: 'Or continue with'),
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (final p in const [
                      SocialProvider.google,
                      SocialProvider.apple,
                      SocialProvider.facebook,
                    ])
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: SocialButton(
                          provider: p,
                          width: 84,
                          height: 56,
                          circle: true,
                          onTap: () => AppSnackBar.showWarning(
                            context,
                            'Social sign-in is coming soon',
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 14),
                AuthFooterLink(
                  text: "Don't have an account?",
                  linkText: 'Sign Up',
                  onTap: _openSignUp,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
