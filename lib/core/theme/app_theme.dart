import 'package:flutter/material.dart';
import 'package:hire_near_fyp/core/theme/app_colors.dart';
import 'package:hire_near_fyp/core/theme/app_text_styles.dart';

/// The app-wide themes, built from [AppColors] and [AppTextStyles].
///
/// Set once in `main.dart`; screens read it with `Theme.of(context)`.
class AppTheme {
  AppTheme._();

  /// The current look of the app.
  static ThemeData get light => ThemeData(
    scaffoldBackgroundColor: AppColors.scaffold,
    primaryColor: AppColors.primary,
    colorScheme: const ColorScheme.light(primary: AppColors.primary),
    textTheme: TextTheme(
      bodyLarge: AppTextStyles.displayBold,
      bodyMedium: AppTextStyles.body,
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.blueGrey,
      centerTitle: true,
      elevation: 2,
      titleTextStyle: AppTextStyles.appBarTitle,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color.fromARGB(255, 56, 52, 35),
        foregroundColor: Colors.black,
      ),
    ),
  );

  /// A starting dark theme. Not switched on yet: most screens still
  /// hardcode light colours, so they need moving onto the theme first.
  static ThemeData get dark => ThemeData(
    brightness: Brightness.dark,
    scaffoldBackgroundColor: AppColors.darkBackground,
    primaryColor: AppColors.primary,
    colorScheme: const ColorScheme.dark(
      primary: AppColors.primary,
      surface: AppColors.darkSurface,
    ),
    textTheme: TextTheme(
      bodyLarge: AppTextStyles.displayBold.copyWith(
        color: AppColors.darkTextPrimary,
      ),
      bodyMedium: AppTextStyles.body.copyWith(
        color: AppColors.darkTextSecondary,
      ),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: AppColors.darkSurface,
      centerTitle: true,
      elevation: 2,
      titleTextStyle: AppTextStyles.appBarTitle,
    ),
  );
}
