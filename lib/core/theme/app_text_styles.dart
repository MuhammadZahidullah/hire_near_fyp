import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hire_near_fyp/core/theme/app_colors.dart';

/// Shared text styles. Screens should use these (or
/// `Theme.of(context).textTheme`) instead of building their own.
class AppTextStyles {
  AppTextStyles._();

  // Used by the app theme's text theme.
  static TextStyle get displayBold => GoogleFonts.poppins(
    fontSize: 32,
    fontWeight: FontWeight.bold,
    color: Colors.black,
  );
  static TextStyle get body => GoogleFonts.poppins(color: Colors.black87);
  static TextStyle get appBarTitle =>
      GoogleFonts.lato(fontSize: 18, fontWeight: FontWeight.w600);

  // Common screen styles.
  static const TextStyle screenTitle = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.bold,
    color: AppColors.textPrimary,
  );
  static const TextStyle sectionTitle = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.bold,
    color: AppColors.textPrimary,
  );
  static const TextStyle subtitle = TextStyle(fontSize: 13, color: Colors.grey);
  static const TextStyle button = TextStyle(
    color: Colors.white,
    fontSize: 16,
    fontWeight: FontWeight.bold,
  );
}
