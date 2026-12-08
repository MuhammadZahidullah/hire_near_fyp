import 'package:flutter/material.dart';
import 'package:hire_near_fyp/core/theme/app_colors.dart';

/// Icon inside soft mint circles, used at the top of the auth screens
/// (house, worker, shield, lock).
class AuthIconBadge extends StatelessWidget {
  final IconData icon;
  final double size;

  /// Small green check in the bottom-right corner.
  final bool showCheck;

  const AuthIconBadge({
    super.key,
    required this.icon,
    this.size = 100,
    this.showCheck = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  AppColors.authGreenBorder,
                  AppColors.authGreenMint.withValues(alpha: 0.9),
                ],
              ),
            ),
            alignment: Alignment.center,
            child: ShaderMask(
              shaderCallback: (bounds) => const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [AppColors.authGreen, AppColors.authGreenDark],
              ).createShader(bounds),
              child: Icon(icon, size: size * 0.55, color: Colors.white),
            ),
          ),
          if (showCheck)
            Positioned(
              right: size * 0.02,
              bottom: size * 0.04,
              child: Container(
                padding: const EdgeInsets.all(2),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
                child: CircleAvatar(
                  radius: size * 0.11,
                  backgroundColor: AppColors.authGreen,
                  child: Icon(
                    Icons.check,
                    size: size * 0.15,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Large green check with rings and confetti, for the success screens.
class SuccessCheckIllustration extends StatelessWidget {
  final double size;
  const SuccessCheckIllustration({super.key, this.size = 220});

  @override
  Widget build(BuildContext context) {
    // (x, y, colour, is a dot) as shares of [size].
    const confetti = <(double, double, Color, bool)>[
      (0.10, 0.20, AppColors.authConfettiYellow, false),
      (0.22, 0.06, AppColors.authGreen, true),
      (0.50, 0.00, AppColors.authConfettiYellow, true),
      (0.78, 0.08, AppColors.authConfettiBlue, false),
      (0.92, 0.26, AppColors.authGreenLight, true),
      (0.96, 0.55, AppColors.authConfettiBlue, true),
      (0.86, 0.82, AppColors.authConfettiYellow, true),
      (0.04, 0.50, AppColors.authConfettiBlue, true),
      (0.10, 0.80, AppColors.authGreen, false),
      (0.30, 0.95, AppColors.authConfettiBlue, true),
      (0.66, 0.96, AppColors.authGreenLight, false),
    ];

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: size * 0.82,
            height: size * 0.82,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.authGreenMint,
            ),
          ),
          Container(
            width: size * 0.62,
            height: size * 0.62,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.authGreenBorder.withValues(alpha: 0.7),
            ),
          ),
          Container(
            width: size * 0.46,
            height: size * 0.46,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [AppColors.authGreenLight, AppColors.authGreenDark],
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.authGreen.withValues(alpha: 0.35),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Icon(Icons.check, color: Colors.white, size: size * 0.3),
          ),
          for (final c in confetti)
            Positioned(
              left: c.$1 * size,
              top: c.$2 * size,
              child: Transform.rotate(
                angle: c.$4 ? 0 : 0.6,
                child: Container(
                  width: c.$4 ? 7 : 6,
                  height: c.$4 ? 7 : 12,
                  decoration: BoxDecoration(
                    color: c.$3,
                    shape: c.$4 ? BoxShape.circle : BoxShape.rectangle,
                    borderRadius: c.$4 ? null : BorderRadius.circular(2),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
