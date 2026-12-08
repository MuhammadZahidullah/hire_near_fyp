import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hire_near_fyp/core/theme/app_colors.dart';

/// Light green note with an icon, e.g. the first-booking discount or the
/// worker verification note. Shows a close button when [onClose] is set,
/// otherwise [trailing] (such as an info icon) if given.
class AuthInfoBanner extends StatelessWidget {
  final IconData icon;
  final String text;
  final VoidCallback? onClose;
  final Widget? trailing;

  const AuthInfoBanner({
    super.key,
    required this.icon,
    required this.text,
    this.onClose,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(16, 10, onClose != null ? 4 : 14, 10),
      decoration: BoxDecoration(
        color: AppColors.authGreenMint,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.authGreenBorder),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.authGreen, size: 32),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: GoogleFonts.poppins(
                fontSize: 13.5,
                height: 1.35,
                fontWeight: FontWeight.w500,
                color: Colors.black87,
              ),
            ),
          ),
          if (onClose != null)
            IconButton(
              onPressed: onClose,
              icon: const Icon(Icons.close, color: Colors.black87),
            )
          else if (trailing != null) ...[
            const SizedBox(width: 8),
            trailing!,
          ],
        ],
      ),
    );
  }
}
