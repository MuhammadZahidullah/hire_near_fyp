import 'package:flutter/material.dart';
import 'package:hire_near_fyp/core/theme/app_colors.dart';

/// White page with soft green shapes in the corners, used behind the
/// green auth screens.
class AuthBackground extends StatelessWidget {
  final Widget child;
  final bool showTopRightBlob;

  const AuthBackground({
    super.key,
    required this.child,
    this.showTopRightBlob = true,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        const Positioned.fill(child: ColoredBox(color: Colors.white)),
        if (showTopRightBlob)
          Positioned(
            top: -70,
            right: -60,
            child: _Blob(size: 190, opacity: 0.55),
          ),
        Positioned(
          bottom: -90,
          left: -70,
          child: _Blob(size: 220, opacity: 0.7),
        ),
        Positioned(
          bottom: -110,
          right: -80,
          child: _Blob(size: 200, opacity: 0.45),
        ),
        Positioned.fill(child: child),
      ],
    );
  }
}

class _Blob extends StatelessWidget {
  final double size;
  final double opacity;
  const _Blob({required this.size, required this.opacity});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [
            AppColors.authGreenBorder.withValues(alpha: opacity),
            AppColors.authGreenMint.withValues(alpha: 0),
          ],
        ),
      ),
    );
  }
}
