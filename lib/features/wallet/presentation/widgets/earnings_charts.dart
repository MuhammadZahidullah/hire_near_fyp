import 'dart:math';

import 'package:flutter/material.dart';
import 'package:hire_near_fyp/core/theme/app_colors.dart';
import 'package:hire_near_fyp/core/theme/hn_text.dart';
import 'package:hire_near_fyp/core/utils/formatters.dart';

/// Smooth green line with dots, e.g. earnings by week.
class EarningsLineChart extends StatelessWidget {
  final List<int> values;
  final List<String> labels;
  final double height;

  const EarningsLineChart({
    super.key,
    required this.values,
    required this.labels,
    this.height = 120,
  });

  @override
  Widget build(BuildContext context) {
    final maxIndex = values.isEmpty
        ? -1
        : values.indexOf(values.reduce(max));
    return Column(
      children: [
        SizedBox(
          height: height,
          width: double.infinity,
          child: CustomPaint(
            painter: _LinePainter(values: values, highlight: maxIndex),
          ),
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            for (final l in labels)
              Expanded(
                child: Text(
                  l,
                  textAlign: TextAlign.center,
                  style: hnStyle(11.5, color: Colors.black54),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _LinePainter extends CustomPainter {
  final List<int> values;
  final int highlight;
  _LinePainter({required this.values, required this.highlight});

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) return;
    final top = values.reduce(max).toDouble();
    final maxV = top <= 0 ? 1.0 : top;
    final step = size.width / values.length;
    final points = [
      for (var i = 0; i < values.length; i++)
        Offset(
          step * i + step / 2,
          size.height - 10 - (values[i] / maxV) * (size.height - 40),
        ),
    ];

    final grid = Paint()
      ..color = AppColors.authFieldBorder
      ..strokeWidth = 1;
    for (final p in points) {
      canvas.drawLine(Offset(p.dx, 20), Offset(p.dx, size.height), grid);
    }

    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (var i = 1; i < points.length; i++) {
      final a = points[i - 1];
      final b = points[i];
      final mid = (a.dx + b.dx) / 2;
      path.cubicTo(mid, a.dy, mid, b.dy, b.dx, b.dy);
    }

    final fill = Path.from(path)
      ..lineTo(points.last.dx, size.height)
      ..lineTo(points.first.dx, size.height)
      ..close();
    canvas.drawPath(
      fill,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColors.authGreen.withValues(alpha: 0.25),
            AppColors.authGreen.withValues(alpha: 0.02),
          ],
        ).createShader(Offset.zero & size),
    );
    canvas.drawPath(
      path,
      Paint()
        ..color = AppColors.authGreen
        ..strokeWidth = 3
        ..style = PaintingStyle.stroke,
    );

    for (var i = 0; i < points.length; i++) {
      canvas.drawCircle(points[i], 6, Paint()..color = Colors.white);
      canvas.drawCircle(points[i], 4.5, Paint()..color = AppColors.authGreen);
    }

    if (highlight >= 0 && values[highlight] > 0) {
      final p = points[highlight];
      final tp = TextPainter(
        text: TextSpan(
          text: Fmt.pkr(values[highlight]),
          style: hnStyle(11, weight: FontWeight.w700, color: Colors.white),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final w = tp.width + 16;
      var left = p.dx - w / 2;
      left = left.clamp(0, size.width - w).toDouble();
      final rect = RRect.fromRectAndRadius(
        Rect.fromLTWH(left, max(0.0, p.dy - 34), w, 24),
        const Radius.circular(12),
      );
      canvas.drawRRect(rect, Paint()..color = AppColors.authGreenDark);
      tp.paint(canvas, Offset(left + 8, rect.top + 4));
    }
  }

  @override
  bool shouldRepaint(_LinePainter old) =>
      old.values != values || old.highlight != highlight;
}

/// Green bars with value labels, e.g. earnings by month.
class EarningsBarChart extends StatelessWidget {
  final List<int> values;
  final List<String> labels;
  final double height;

  const EarningsBarChart({
    super.key,
    required this.values,
    required this.labels,
    this.height = 170,
  });

  @override
  Widget build(BuildContext context) {
    final top = values.isEmpty ? 0 : values.reduce(max);
    final maxV = top <= 0 ? 1 : top;
    return SizedBox(
      height: height,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (var i = 0; i < values.length; i++)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      Fmt.compact(values[i]),
                      style: hnStyle(11.5, weight: FontWeight.w600),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      height: max(4.0, (values[i] / maxV) * (height - 50)),
                      decoration: BoxDecoration(
                        color: i == values.length - 1
                            ? AppColors.authGreen
                            : AppColors.authGreenLight.withValues(alpha: 0.75),
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(6),
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      labels[i],
                      style: hnStyle(11.5, color: Colors.black54),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
