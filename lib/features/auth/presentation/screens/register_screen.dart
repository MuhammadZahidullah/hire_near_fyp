import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hire_near_fyp/core/constants/service_categories.dart';
import 'package:hire_near_fyp/core/constants/worker_options.dart';
import 'package:hire_near_fyp/core/theme/app_colors.dart';
import 'package:hire_near_fyp/core/widgets/app_snack_bar.dart';
import 'package:hire_near_fyp/features/auth/presentation/screens/login_screen.dart';
import 'package:hire_near_fyp/features/auth/presentation/screens/verify_otp_screen.dart';
import 'package:hire_near_fyp/features/auth/presentation/screens/welcome_success_screen.dart';
import 'package:hire_near_fyp/features/auth/presentation/viewmodels/auth_view_model.dart';
import 'package:hire_near_fyp/features/auth/presentation/widgets/auth_background.dart';
import 'package:hire_near_fyp/features/auth/presentation/widgets/auth_buttons.dart';
import 'package:hire_near_fyp/features/auth/presentation/widgets/auth_header_bar.dart';
import 'package:hire_near_fyp/features/auth/presentation/widgets/auth_illustration.dart';
import 'package:hire_near_fyp/features/auth/presentation/widgets/auth_info_banner.dart';
import 'package:hire_near_fyp/features/auth/presentation/widgets/auth_role_toggle.dart';
import 'package:hire_near_fyp/features/auth/presentation/widgets/labeled_dropdown_field.dart';
import 'package:hire_near_fyp/features/auth/presentation/widgets/labeled_input_field.dart';
import 'package:hire_near_fyp/features/auth/presentation/widgets/social_login_buttons.dart';
import 'package:hire_near_fyp/features/auth/presentation/widgets/terms_checkbox.dart';
import 'package:hire_near_fyp/features/profile/presentation/viewmodels/profile_view_model.dart';
import 'package:provider/provider.dart';

/// Create Account, for customers and workers. Workers also pick their
/// profession, city and experience.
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
  final phoneController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  late String _role = widget.initialRole;
  bool _showDiscount = true;
  bool _hidePassword = true;
  bool _hideConfirmPassword = true;
  bool _agreedToTerms = true;
  String? _profession;
  String? _city;
  String? _experience;
  String? _formError;

  bool get _isWorker => _role == 'worker';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<AuthViewModel>().clearError();
    });
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  void _goToSignIn() {
    if (widget.cameFromLogin) {
      Navigator.pop(context);
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => LoginScreen(initialRole: _role)),
      );
    }
  }

  void _verifyPhone() {
    final phone = phoneController.text.trim();
    if (phone.isEmpty) {
      AppSnackBar.showWarning(context, 'Enter your phone number first');
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => VerifyOtpScreen(phoneNumber: phone)),
    );
  }

  /// Returns a message for the first problem in the form, or null.
  String? _validate() {
    final name = nameController.text.trim();
    final email = emailController.text.trim();
    final phone = phoneController.text.trim();
    final password = passwordController.text;

    if (name.isEmpty || email.isEmpty || phone.isEmpty || password.isEmpty) {
      return 'Please fill in all required fields';
    }
    if (!email.contains('@') || !email.contains('.')) {
      return 'Enter a valid email address';
    }
    if (_isWorker &&
        (_profession == null || _city == null || _experience == null)) {
      return 'Choose your profession, city and experience';
    }
    if (password.length < 6) {
      return 'Password must be at least 6 characters';
    }
    if (password != confirmPasswordController.text) {
      return 'Passwords do not match';
    }
    if (!_agreedToTerms) {
      return 'Please agree to the Terms & Conditions';
    }
    return null;
  }

  Future<void> _signUp() async {
    final problem = _validate();
    setState(() => _formError = problem);
    if (problem != null) return;

    final authViewModel = context.read<AuthViewModel>();
    final profileViewModel = context.read<ProfileViewModel>();

    await authViewModel.register(
      nameController.text.trim(),
      emailController.text.trim(),
      passwordController.text,
      phoneController.text.trim(),
      _role,
    );
    if (!authViewModel.isLoggedIn) return;

    await profileViewModel.loadProfile();
    final user = profileViewModel.user ?? authViewModel.currentUser;
    if (_isWorker && user != null) {
      await profileViewModel.saveWorkerProfile(
        user.copyWith(
          skill: _profession,
          experience: _experience,
          city: _city,
          services: ServiceCategories.servicesFor(_profession),
          price: 0,
          priceType: 'hourly',
        ),
      );
    }

    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const WelcomeSuccessScreen()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final authViewModel = context.watch<AuthViewModel>();
    final error = _formError ?? authViewModel.errorMessage;

    return Scaffold(
      backgroundColor: Colors.white,
      body: AuthBackground(
        footer: _isWorker ? AuthFooter.skyline : AuthFooter.wave,
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 110),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const AuthHeaderBar(),
                Center(
                  child: AuthIconBadge(
                    icon: _isWorker ? Icons.engineering : Icons.home_work,
                    size: 96,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Create Your Account',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                    color: Colors.black,
                    height: 1.15,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _isWorker
                      ? 'Join HireNear as a Worker'
                      : 'Join HireNear as a Customer',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 18),
                AuthRoleToggle(
                  role: _role,
                  onChanged: (role) => setState(() {
                    _role = role;
                    _formError = null;
                  }),
                ),
                const SizedBox(height: 14),
                if (_isWorker)
                  const AuthInfoBanner(
                    icon: Icons.verified_user,
                    text:
                        'Your profile will be reviewed by our team for verification.',
                    trailing: Icon(
                      Icons.info_outline,
                      color: AppColors.authGreen,
                      size: 24,
                    ),
                  )
                else if (_showDiscount)
                  AuthInfoBanner(
                    icon: Icons.card_giftcard,
                    text: 'Get 10% discount on your first booking!',
                    onClose: () => setState(() => _showDiscount = false),
                  ),
                if (_isWorker || _showDiscount) const SizedBox(height: 14),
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
                  trailing: FieldPillButton(
                    label: 'Verify',
                    onTap: _verifyPhone,
                  ),
                ),
                if (_isWorker) ...[
                  LabeledDropdownField(
                    icon: Icons.work_outline,
                    label: 'Profession / Service Category',
                    hint: 'Select category',
                    items: WorkerOptions.professions,
                    value: _profession,
                    onChanged: (v) => setState(() => _profession = v),
                  ),
                  LabeledDropdownField(
                    icon: Icons.location_on_outlined,
                    label: 'City & Service Area',
                    hint: 'Select city',
                    items: WorkerOptions.cities,
                    value: _city,
                    onChanged: (v) => setState(() => _city = v),
                  ),
                  LabeledDropdownField(
                    icon: Icons.star_border,
                    label: 'Experience Level',
                    hint: 'Select experience',
                    items: WorkerOptions.experienceLevels,
                    value: _experience,
                    onChanged: (v) => setState(() => _experience = v),
                  ),
                ],
                LabeledInputField(
                  icon: Icons.lock_outline,
                  label: 'Password',
                  hint: 'Create a strong password',
                  controller: passwordController,
                  obscureText: _hidePassword,
                  trailing: PasswordEyeToggle(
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
                  trailing: PasswordEyeToggle(
                    hidden: _hideConfirmPassword,
                    onTap: () => setState(
                      () => _hideConfirmPassword = !_hideConfirmPassword,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                TermsCheckbox(
                  value: _agreedToTerms,
                  onChanged: (v) => setState(() => _agreedToTerms = v),
                ),
                const SizedBox(height: 20),
                AuthPrimaryButton(
                  label: _isWorker ? 'Sign Up as Worker' : 'Sign Up',
                  isLoading: authViewModel.isLoading,
                  onTap: _signUp,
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
                if (!_isWorker) ...[
                  const SizedBox(height: 20),
                  const OrDivider(text: 'Or sign up with'),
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
                              'Social sign-up is coming soon',
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
                const SizedBox(height: 14),
                AuthFooterLink(
                  text: 'Already have an account?',
                  linkText: 'Sign In',
                  onTap: _goToSignIn,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
