import 'package:flutter/material.dart';
import 'package:hire_near_fyp/core/theme/app_colors.dart';

enum HnFooter { none, wave, skyline }

/// Light page with a soft green shape in the top-right corner and an
/// optional green wave or city skyline along the bottom.
class HnBackground extends StatelessWidget {
  final Widget child;
  final HnFooter footer;
  final Color color;

  const HnBackground({
    super.key,
    required this.child,
    this.footer = HnFooter.none,
    this.color = Colors.white,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(child: ColoredBox(color: color)),
        Positioned(
          top: -80,
          right: -70,
          child: Container(
            width: 220,
            height: 220,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  AppColors.authGreenBorder.withValues(alpha: 0.75),
                  AppColors.authGreenMint.withValues(alpha: 0),
                ],
              ),
            ),
          ),
        ),
        if (footer != HnFooter.none)
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: IgnorePointer(
              child: SizedBox(
                height: footer == HnFooter.skyline ? 130 : 80,
                child: CustomPaint(
                  painter: HnFooterPainter(
                    withSkyline: footer == HnFooter.skyline,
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

/// Green waves, optionally with a light skyline behind them.
class HnFooterPainter extends CustomPainter {
  final bool withSkyline;
  const HnFooterPainter({required this.withSkyline});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    if (withSkyline) {
      final building = Paint()
        ..color = AppColors.authSkyline.withValues(alpha: 0.55);
      const blocks = [
        [0.03, 14.0, 34.0],
        [0.08, 12.0, 58.0],
        [0.13, 18.0, 28.0],
        [0.19, 10.0, 46.0],
        [0.60, 14.0, 40.0],
        [0.66, 20.0, 72.0],
        [0.72, 12.0, 48.0],
        [0.77, 16.0, 90.0],
        [0.83, 14.0, 56.0],
        [0.88, 18.0, 38.0],
        [0.94, 10.0, 66.0],
      ];
      for (final b in blocks) {
        canvas.drawRRect(
          RRect.fromRectAndCorners(
            Rect.fromLTWH(b[0] * w, h - 30 - b[2], b[1], b[2] + 30),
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
      ..moveTo(0, h * 0.74)
      ..quadraticBezierTo(w * 0.25, h * 0.96, w * 0.55, h * 0.82)
      ..quadraticBezierTo(w * 0.80, h * 0.68, w, h * 0.84)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(
      front,
      Paint()
        ..shader = const LinearGradient(
          colors: [AppColors.authGreenLight, AppColors.authGreen],
        ).createShader(Rect.fromLTWH(0, 0, w, h)),
    );
  }

  @override
  bool shouldRepaint(HnFooterPainter old) => old.withSkyline != withSkyline;
}
