import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hire_near_fyp/core/theme/app_colors.dart';
import 'package:hire_near_fyp/core/widgets/app_snack_bar.dart';
import 'package:hire_near_fyp/features/auth/presentation/widgets/auth_background.dart';
import 'package:hire_near_fyp/features/auth/presentation/widgets/auth_buttons.dart';
import 'package:hire_near_fyp/features/auth/presentation/widgets/auth_header_bar.dart';
import 'package:hire_near_fyp/features/auth/presentation/widgets/auth_illustration.dart';
import 'package:hire_near_fyp/features/auth/presentation/widgets/otp_code_input.dart';

/// "Verify Your Number": enter the 6-digit code sent by SMS.
///
/// The screen is ready, but sending and checking SMS codes needs
/// Firebase Phone Auth, which is not set up yet. Until then Verify and
/// Resend show a "coming soon" message.
class VerifyOtpScreen extends StatefulWidget {
  final String phoneNumber;

  const VerifyOtpScreen({super.key, required this.phoneNumber});

  @override
  State<VerifyOtpScreen> createState() => _VerifyOtpScreenState();
}

class _VerifyOtpScreenState extends State<VerifyOtpScreen> {
  static const _codeLength = 6;
  static const _resendSeconds = 45;

  String _code = '';
  int _secondsLeft = _resendSeconds;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startTimer() {
    _timer?.cancel();
    setState(() => _secondsLeft = _resendSeconds);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsLeft <= 1) {
        timer.cancel();
        setState(() => _secondsLeft = 0);
      } else {
        setState(() => _secondsLeft--);
      }
    });
  }

  void _verify() {
    if (_code.length < _codeLength) {
      AppSnackBar.showWarning(context, 'Enter the 6-digit code');
      return;
    }
    AppSnackBar.showWarning(context, 'Phone verification is coming soon');
  }

  void _resend() {
    _startTimer();
    AppSnackBar.showWarning(context, 'Phone verification is coming soon');
  }

  @override
  Widget build(BuildContext context) {
    final seconds = _secondsLeft.toString().padLeft(2, '0');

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
                  child: AuthIconBadge(icon: Icons.verified_user, size: 130),
                ),
                const SizedBox(height: 22),
                Text(
                  'Verify Your Number',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Enter the 6-digit code sent to\n${widget.phoneNumber}',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    height: 1.4,
                    color: Colors.black54,
                  ),
                ),
                const SizedBox(height: 28),
                OtpCodeInput(
                  length: _codeLength,
                  onChanged: (code) => setState(() => _code = code),
                ),
                const SizedBox(height: 22),
                Center(
                  child: Text(
                    _secondsLeft > 0
                        ? 'Resend code in 00:$seconds'
                        : "Didn't get the code?",
                    style: GoogleFonts.poppins(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppColors.authGreenDark,
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                AuthPrimaryButton(label: 'Verify', onTap: _verify),
                const SizedBox(height: 14),
                AuthOutlineButton(
                  label: 'Resend Code',
                  onTap: _secondsLeft > 0 ? null : _resend,
                ),
                const SizedBox(height: 10),
                Center(
                  child: TextButton.icon(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back, size: 18),
                    label: Text(
                      'Change Number',
                      style: GoogleFonts.poppins(
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    style: TextButton.styleFrom(
                      foregroundColor: Colors.black87,
                    ),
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
