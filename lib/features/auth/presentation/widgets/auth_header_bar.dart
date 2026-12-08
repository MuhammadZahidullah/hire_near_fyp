import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hire_near_fyp/core/theme/app_colors.dart';
import 'package:hire_near_fyp/core/widgets/app_snack_bar.dart';

/// Back arrow on the left and an optional "Need Help?" link on the right.
class AuthHeaderBar extends StatelessWidget {
  final bool showHelp;
  final VoidCallback? onBack;

  const AuthHeaderBar({super.key, this.showHelp = true, this.onBack});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: Row(
        children: [
          IconButton(
            onPressed: onBack ?? () => Navigator.maybePop(context),
            icon: const Icon(Icons.arrow_back_ios_new, size: 22),
            color: Colors.black,
          ),
          const Spacer(),
          if (showHelp)
            TextButton.icon(
              onPressed: () =>
                  AppSnackBar.showWarning(context, 'Help is coming soon'),
              icon: const Icon(
                Icons.headset_mic_outlined,
                color: AppColors.authGreen,
                size: 22,
              ),
              label: Text(
                'Need Help?',
                style: GoogleFonts.poppins(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: AppColors.authGreenDark,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
