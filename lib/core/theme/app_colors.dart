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

  // Dark theme
  static const Color darkBackground = Color(0xFF121212);
  static const Color darkSurface = Color(0xFF1E1E1E);
  static const Color darkTextPrimary = Color(0xFFF9FAFB);
  static const Color darkTextSecondary = Color(0xFF9CA3AF);
}
