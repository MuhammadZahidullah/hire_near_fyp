import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hire_near_fyp/core/theme/app_colors.dart';

/// Green checkbox with a short label, e.g. "Remember me".
class AuthCheckbox extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;
  final Widget label;

  const AuthCheckbox({
    super.key,
    required this.value,
    required this.onChanged,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => onChanged(!value),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            width: 26,
            height: 26,
            decoration: BoxDecoration(
              color: value ? AppColors.authGreen : Colors.white,
              borderRadius: BorderRadius.circular(7),
              border: Border.all(
                color: value ? AppColors.authGreen : AppColors.authFieldBorder,
                width: 1.6,
              ),
            ),
            child: value
                ? const Icon(Icons.check, size: 18, color: Colors.white)
                : null,
          ),
          const SizedBox(width: 12),
          Flexible(child: label),
        ],
      ),
    );
  }
}

/// "I agree to the Terms & Conditions and Privacy Policy" checkbox.
class TermsCheckbox extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;

  const TermsCheckbox({
    super.key,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    const link = TextStyle(
      color: AppColors.authGreen,
      decoration: TextDecoration.underline,
      decorationColor: AppColors.authGreen,
      fontWeight: FontWeight.w500,
    );
    return AuthCheckbox(
      value: value,
      onChanged: onChanged,
      label: RichText(
        text: TextSpan(
          style: GoogleFonts.poppins(
            fontSize: 14,
            height: 1.4,
            color: Colors.black87,
          ),
          children: const [
            TextSpan(text: 'I agree to the '),
            TextSpan(text: 'Terms & Conditions', style: link),
            TextSpan(text: '\nand '),
            TextSpan(text: 'Privacy Policy', style: link),
          ],
        ),
      ),
    );
  }
}
