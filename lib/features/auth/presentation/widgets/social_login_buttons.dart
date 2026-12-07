import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hire_near_fyp/core/theme/app_colors.dart';

enum SocialProvider { google, apple, facebook, phone }

/// "Or continue with" divider.
class OrDivider extends StatelessWidget {
  final String text;
  const OrDivider({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(child: Divider(color: AppColors.authFieldBorder)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            text,
            style: GoogleFonts.poppins(fontSize: 14, color: Colors.black54),
          ),
        ),
        const Expanded(child: Divider(color: AppColors.authFieldBorder)),
      ],
    );
  }
}

/// The brand mark for each provider.
class SocialIcon extends StatelessWidget {
  final SocialProvider provider;
  final double size;
  const SocialIcon({super.key, required this.provider, this.size = 26});

  @override
  Widget build(BuildContext context) {
    switch (provider) {
      case SocialProvider.google:
        // Multicolour "G" without adding an icon package.
        return ShaderMask(
          shaderCallback: (bounds) => const SweepGradient(
            colors: [
              Color(0xFF4285F4),
              Color(0xFF34A853),
              Color(0xFFFBBC05),
              Color(0xFFEA4335),
              Color(0xFF4285F4),
            ],
            stops: [0.0, 0.3, 0.55, 0.8, 1.0],
          ).createShader(bounds),
          child: Text(
            'G',
            style: GoogleFonts.roboto(
              fontSize: size,
              fontWeight: FontWeight.w900,
              color: Colors.white,
              height: 1,
            ),
          ),
        );
      case SocialProvider.apple:
        return Icon(Icons.apple, size: size + 2, color: Colors.black);
      case SocialProvider.facebook:
        return Icon(Icons.facebook, size: size, color: const Color(0xFF1877F2));
      case SocialProvider.phone:
        return Icon(
          Icons.phone_android_outlined,
          size: size,
          color: Colors.black87,
        );
    }
  }
}

/// A white rounded (or round) button holding one [SocialIcon].
class SocialButton extends StatelessWidget {
  final SocialProvider provider;
  final VoidCallback onTap;
  final double width;
  final double height;
  final bool circle;

  const SocialButton({
    super.key,
    required this.provider,
    required this.onTap,
    this.width = 64,
    this.height = 52,
    this.circle = false,
  });

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(circle ? height / 2 : 16);
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Material(
        color: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: const BorderSide(color: AppColors.authFieldBorder),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Center(child: SocialIcon(provider: provider)),
        ),
      ),
    );
  }
}
