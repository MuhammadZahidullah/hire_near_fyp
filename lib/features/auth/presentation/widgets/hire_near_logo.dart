import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hire_near_fyp/core/theme/app_colors.dart';

/// House + location pin mark with the "HireNear" word mark and tagline.
///
/// [scale] shrinks or grows the whole logo (1 = Choose Your Role size).
/// [showTagline] hides "Trusted Professionals Near You", as on Sign In.
class HireNearLogo extends StatelessWidget {
  final double scale;
  final bool showTagline;

  const HireNearLogo({super.key, this.scale = 1, this.showTagline = true});

  @override
  Widget build(BuildContext context) {
    final s = scale;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: 110 * s,
          height: 82 * s,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                left: 0,
                bottom: 0,
                child: Icon(
                  Icons.home_outlined,
                  size: 84 * s,
                  color: AppColors.authGreenDark,
                ),
              ),
              Positioned(
                right: 2 * s,
                top: 4 * s,
                child: Container(
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.location_on,
                    size: 50 * s,
                    color: AppColors.authGreen,
                  ),
                ),
              ),
            ],
          ),
        ),
        RichText(
          text: TextSpan(
            style: GoogleFonts.poppins(
              fontSize: 46 * s,
              fontWeight: FontWeight.w800,
              height: 1.05,
              letterSpacing: -1 * s,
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
        SizedBox(height: 4 * s),
        RichText(
          text: TextSpan(
            style: GoogleFonts.poppins(
              fontSize: 20 * s,
              fontWeight: FontWeight.w600,
              color: AppColors.authGreenDark,
            ),
            children: const [
              TextSpan(text: 'Find'),
              TextSpan(
                text: ' • ',
                style: TextStyle(color: AppColors.authGreen),
              ),
              TextSpan(
                text: 'Book',
                style: TextStyle(color: AppColors.authNavy),
              ),
              TextSpan(
                text: ' • ',
                style: TextStyle(color: AppColors.authGreen),
              ),
              TextSpan(text: 'Hire'),
            ],
          ),
        ),
        if (showTagline)
          Text(
            'Trusted Professionals Near You',
            style: GoogleFonts.poppins(fontSize: 15 * s, color: Colors.black87),
          ),
      ],
    );
  }
}
