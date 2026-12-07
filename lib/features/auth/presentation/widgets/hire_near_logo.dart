import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hire_near_fyp/core/theme/app_colors.dart';

/// House + location pin mark with the "HireNear" word mark and tagline.
class HireNearLogo extends StatelessWidget {
  const HireNearLogo({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: 110,
          height: 82,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              const Positioned(
                left: 0,
                bottom: 0,
                child: Icon(
                  Icons.home_outlined,
                  size: 84,
                  color: AppColors.authGreenDark,
                ),
              ),
              Positioned(
                right: 2,
                top: 4,
                child: Container(
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.location_on,
                    size: 50,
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
              fontSize: 46,
              fontWeight: FontWeight.w800,
              height: 1.05,
              letterSpacing: -1,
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
        const SizedBox(height: 4),
        Text(
          'Find • Book • Hire',
          style: GoogleFonts.poppins(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: AppColors.authGreenDark,
          ),
        ),
        Text(
          'Trusted Professionals Near You',
          style: GoogleFonts.poppins(fontSize: 15, color: Colors.black87),
        ),
      ],
    );
  }
}
