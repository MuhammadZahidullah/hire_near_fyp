import 'package:flutter/material.dart';
import 'package:hire_near_fyp/core/theme/app_colors.dart';
import 'package:hire_near_fyp/core/theme/hn_text.dart';
import 'package:hire_near_fyp/core/utils/formatters.dart';

/// Round profile picture. Shows the photo at [imageUrl] when there is
/// one, otherwise the person's initials on green.
class HnAvatar extends StatelessWidget {
  final String name;
  final String? imageUrl;
  final double size;
  final bool showVerified;
  final bool showBorder;
  final IconData? badgeIcon;
  final VoidCallback? onBadgeTap;

  const HnAvatar({
    super.key,
    required this.name,
    this.imageUrl,
    this.size = 56,
    this.showVerified = false,
    this.showBorder = false,
    this.badgeIcon,
    this.onBadgeTap,
  });

  @override
  Widget build(BuildContext context) {
    final hasImage = imageUrl != null && imageUrl!.trim().startsWith('http');
    final fallback = Container(
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.authGreenLight, AppColors.authGreenDark],
        ),
      ),
      child: Text(
        Fmt.initials(name),
        style: hnStyle(
          size * 0.34,
          weight: FontWeight.w600,
          color: Colors.white,
        ),
      ),
    );

    final badgeSize = (size * 0.32).clamp(18.0, 34.0).toDouble();
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: size,
            height: size,
            padding: EdgeInsets.all(showBorder ? 3 : 0),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
              boxShadow: showBorder
                  ? [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.08),
                        blurRadius: 10,
                        offset: const Offset(0, 3),
                      ),
                    ]
                  : null,
            ),
            child: ClipOval(
              child: hasImage
                  ? Image.network(
                      imageUrl!,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => fallback,
                    )
                  : fallback,
            ),
          ),
          if (showVerified || badgeIcon != null)
            Positioned(
              right: 0,
              bottom: 0,
              child: GestureDetector(
                onTap: onBadgeTap,
                child: Container(
                  width: badgeSize,
                  height: badgeSize,
                  decoration: BoxDecoration(
                    color: AppColors.authGreen,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                  child: Icon(
                    badgeIcon ?? Icons.check,
                    color: Colors.white,
                    size: badgeSize * 0.55,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
