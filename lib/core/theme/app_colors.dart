import 'package:flutter/material.dart';

/// Every brand colour used in the app, in one place.
///
/// Change a value here and every screen that uses it updates.
/// The values match the colours the screens used before they were
/// centralised, so nothing looks different yet.
class AppColors {
  AppColors._();

  // Brand purples
  static const Color primary = Color(0xFF6C3CE1);
  static const Color primaryDeep = Color(0xFF5B3FE4);
  static const Color primaryGradientEnd = Color(0xFF7C5CF6);
  static const Color accent = Color(0xFF6C63FF);

  // Light purple surfaces (banners, chips, intro cards)
  static const Color primarySurface = Color(0xFFEDE7F6);
  static const Color primarySurfaceLight = Color(0xFFF3EEFF);
  static const Color primaryLight = Color(0xFFEDE9FF);

  // Backgrounds
  static const Color background = Color(0xFFF4F6FB);
  static const Color scaffold = Color(0xFFF5F5F5);
  static const Color cardBg = Color(0xFFFFFFFF);

  // Text
  static const Color textPrimary = Color(0xFF111827);
  static const Color textSecondary = Color(0xFF6B7280);

  // Status
  static const Color success = Color(0xFF16A34A);
  static const Color successSurface = Color(0xFFDCFCE7);
  static const Color danger = Color(0xFFE84040);

  // Lines
  static const Color border = Color(0xFFE5E7EB);

  // Green auth screens (Choose Your Role, Create Account).
  // Only those screens use these for now; the rest of the app stays purple.
  static const Color authGreen = Color(0xFF15803D);
  static const Color authGreenDark = Color(0xFF0E6B33);
  static const Color authGreenMint = Color(0xFFE8F5EC);
  static const Color authGreenBorder = Color(0xFFCDE8D6);
  static const Color authNavy = Color(0xFF0B1F33);
  static const Color authFieldBorder = Color(0xFFE3E7EA);
  static const Color authSurface = Color(0xFFF6F8F7);
  static const Color authRequired = Color(0xFFDC2626);
  static const Color authGreenLight = Color(0xFF4ADE80);
  static const Color authSkyline = Color(0xFFB7DCC4);
  // Confetti on the success screens.
  static const Color authConfettiYellow = Color(0xFFFBBF24);
  static const Color authConfettiBlue = Color(0xFF3B82F6);

  // Main app (green) screens.
  static const Color star = Color(0xFFF5B301);
  static const Color pageBg = Color(0xFFF7F9F8);
  static const Color catMint = Color(0xFFE3F4E9);
  static const Color catBlue = Color(0xFFE3EEFB);
  static const Color catPeach = Color(0xFFFCEEDD);
  static const Color catLavender = Color(0xFFEDE8FB);
  static const Color catGrey = Color(0xFFECEFF3);
  static const Color promoDark = Color(0xFF0B4A2A);
  static const Color promoYellow = Color(0xFFF6D33D);
  static const Color statusPendingBg = Color(0xFFFDF1D8);
  static const Color statusPendingFg = Color(0xFFC77A06);
  static const Color statusBlueBg = Color(0xFFE2EEFD);
  static const Color statusBlueFg = Color(0xFF1D64D8);
  static const Color statusRedBg = Color(0xFFFDE4E4);
  static const Color statusRedFg = Color(0xFFD93030);
  static const Color infoBlue = Color(0xFF2F6FE4);

  // Dark theme
  static const Color darkBackground = Color(0xFF121212);
  static const Color darkSurface = Color(0xFF1E1E1E);
  static const Color darkTextPrimary = Color(0xFFF9FAFB);
  static const Color darkTextSecondary = Color(0xFF9CA3AF);
}
