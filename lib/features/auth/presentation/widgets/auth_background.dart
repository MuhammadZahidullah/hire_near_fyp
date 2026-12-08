import 'package:flutter/material.dart';
import 'package:hire_near_fyp/core/theme/app_colors.dart';

/// What sits along the bottom edge of an auth screen.
enum AuthFooter {
  /// Two soft green waves.
  wave,

  /// Green waves with a light city skyline behind them.
  skyline,

  /// Nothing.
  none,
}

/// White page with soft green shapes in the corners and a green footer,
/// used behind the green auth screens.
///
/// Give the scrolling content about 110 px of bottom padding so the last
/// widgets are not hidden behind the footer.
class AuthBackground extends StatelessWidget {
  final Widget child;
  final bool showTopRightBlob;
  final AuthFooter footer;

  const AuthBackground({
    super.key,
    required this.child,
    this.showTopRightBlob = true,
    this.footer = AuthFooter.wave,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        const Positioned.fill(child: ColoredBox(color: Colors.white)),
        if (showTopRightBlob)
          const Positioned(
            top: -70,
            right: -60,
            child: _Blob(size: 190, opacity: 0.55),
          ),
        if (footer != AuthFooter.none)
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: IgnorePointer(
              child: SizedBox(
                height: footer == AuthFooter.skyline ? 120 : 90,
                child: CustomPaint(
                  painter: _FooterPainter(
                    withSkyline: footer == AuthFooter.skyline,
                  ),
                ),
              ),
            ),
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

/// Draws the light skyline (optional) and the two green waves.
class _FooterPainter extends CustomPainter {
  final bool withSkyline;
  const _FooterPainter({required this.withSkyline});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    if (withSkyline) {
      final building = Paint()
        ..color = AppColors.authSkyline.withValues(alpha: 0.55);
      // (x position as a share of the width, width, height) of each block.
      const blocks = [
        [0.04, 16.0, 38.0],
        [0.09, 12.0, 54.0],
        [0.14, 18.0, 30.0],
        [0.62, 14.0, 44.0],
        [0.67, 20.0, 70.0],
        [0.73, 12.0, 50.0],
        [0.78, 16.0, 86.0],
        [0.84, 14.0, 58.0],
        [0.89, 18.0, 40.0],
        [0.94, 12.0, 64.0],
      ];
      for (final b in blocks) {
        final left = b[0] * w;
        canvas.drawRRect(
          RRect.fromRectAndCorners(
            Rect.fromLTWH(left, h - 30 - b[2], b[1], b[2] + 30),
            topLeft: const Radius.circular(2),
            topRight: const Radius.circular(2),
          ),
          building,
        );
      }
    }

    final back = Path()
      ..moveTo(0, h * 0.55)
      ..quadraticBezierTo(w * 0.30, h * 0.30, w * 0.60, h * 0.62)
      ..quadraticBezierTo(w * 0.82, h * 0.85, w, h * 0.50)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(
      back,
      Paint()..color = AppColors.authGreenBorder.withValues(alpha: 0.8),
    );

    final front = Path()
      ..moveTo(0, h * 0.72)
      ..quadraticBezierTo(w * 0.25, h * 0.95, w * 0.55, h * 0.80)
      ..quadraticBezierTo(w * 0.80, h * 0.66, w, h * 0.82)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(
      front,
      Paint()
        ..shader = const LinearGradient(
          colors: [AppColors.authGreenLight, AppColors.authGreen],
        ).createShader(Rect.fromLTWH(0, 0, w, h))
        ..color = AppColors.authGreen.withValues(alpha: 0.85),
    );
  }

  @override
  bool shouldRepaint(_FooterPainter old) => old.withSkyline != withSkyline;
}
