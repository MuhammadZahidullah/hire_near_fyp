import 'package:flutter/material.dart';
import 'package:hire_near_fyp/core/theme/app_colors.dart';
import 'package:hire_near_fyp/core/theme/hn_text.dart';

/// Small house + pin mark.
class HnLogoMark extends StatelessWidget {
  final double size;
  const HnLogoMark({super.key, this.size = 40});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size * 1.25,
      height: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: 0,
            bottom: 0,
            child: Icon(
              Icons.home_outlined,
              size: size,
              color: AppColors.authGreenDark,
            ),
          ),
          Positioned(
            right: 0,
            top: 0,
            child: Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.location_on,
                size: size * 0.6,
                color: AppColors.authGreen,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Logo mark beside "HireNear" with a tagline underneath, as in the
/// headers of the main screens.
class HnWordmark extends StatelessWidget {
  final String tagline;
  final double scale;

  const HnWordmark({
    super.key,
    this.tagline = 'Find • Book • Hire',
    this.scale = 1,
  });

  @override
  Widget build(BuildContext context) {
    final parts = tagline.split(' • ');
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        HnLogoMark(size: 36 * scale),
        SizedBox(width: 6 * scale),
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            RichText(
              text: TextSpan(
                style: hnStyle(
                  24 * scale,
                  weight: FontWeight.w800,
                  height: 1.05,
                ),
                children: const [
                  TextSpan(
                    text: 'Hire',
                    style: TextStyle(color: AppColors.authNavy),
                  ),
                  TextSpan(
                    text: 'Near',
                    style: TextStyle(color: AppColors.authGreen),
                  ),
                ],
              ),
            ),
            if (tagline.isNotEmpty)
              RichText(
                text: TextSpan(
                  style: hnStyle(
                    11.5 * scale,
                    weight: FontWeight.w600,
                    color: AppColors.authGreenDark,
                  ),
                  children: [
                    for (var i = 0; i < parts.length; i++) ...[
                      if (i > 0)
                        const TextSpan(
                          text: ' • ',
                          style: TextStyle(color: AppColors.authGreen),
                        ),
                      TextSpan(
                        text: parts[i],
                        style: TextStyle(
                          color: i == 1
                              ? AppColors.authNavy
                              : AppColors.authGreenDark,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }
}
