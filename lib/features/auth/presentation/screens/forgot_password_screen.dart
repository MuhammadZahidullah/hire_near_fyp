import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hire_near_fyp/core/theme/app_colors.dart';
import 'package:hire_near_fyp/features/auth/presentation/screens/reset_link_sent_screen.dart';
import 'package:hire_near_fyp/features/auth/presentation/viewmodels/auth_view_model.dart';
import 'package:hire_near_fyp/features/auth/presentation/widgets/auth_background.dart';
import 'package:hire_near_fyp/features/auth/presentation/widgets/auth_buttons.dart';
import 'package:hire_near_fyp/features/auth/presentation/widgets/auth_header_bar.dart';
import 'package:hire_near_fyp/features/auth/presentation/widgets/auth_illustration.dart';
import 'package:hire_near_fyp/features/auth/presentation/widgets/auth_text_field.dart';
import 'package:provider/provider.dart';

/// "Forgot Password?": emails a password reset link through Firebase.
class ForgotPasswordScreen extends StatefulWidget {
  final String initialEmail;

  const ForgotPasswordScreen({super.key, this.initialEmail = ''});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  late final emailController = TextEditingController(
    text: widget.initialEmail.contains('@') ? widget.initialEmail : '',
  );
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
    super.dispose();
  }

  Future<void> _send() async {
    final email = emailController.text.trim();
    if (!email.contains('@') || !email.contains('.')) {
      setState(() => _formError = 'Enter a valid email address');
      return;
    }
    setState(() => _formError = null);

    final sent = await context.read<AuthViewModel>().sendPasswordReset(email);
    if (!sent || !mounted) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => ResetLinkSentScreen(email: email)),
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
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 110),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const AuthHeaderBar(showHelp: false),
                const SizedBox(height: 8),
                const Center(
                  child: AuthIconBadge(icon: Icons.lock_reset, size: 140),
                ),
                const SizedBox(height: 24),
                Text(
                  'Forgot Password?',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  "Enter your email address and\nwe'll send you a reset link",
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    height: 1.4,
                    color: Colors.black54,
                  ),
                ),
                const SizedBox(height: 28),
                AuthTextField(
                  icon: Icons.mail_outline,
                  hint: 'Email Address',
                  controller: emailController,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.done,
                ),
                const SizedBox(height: 8),
                AuthPrimaryButton(
                  label: 'Send Reset Link',
                  isLoading: authViewModel.isLoading,
                  onTap: _send,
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
                const SizedBox(height: 16),
                AuthFooterLink(
                  text: 'Remember your password?',
                  linkText: 'Sign In',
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
