import 'package:flutter/material.dart';
import 'package:hire_near_fyp/core/constants/booking_status.dart';
import 'package:hire_near_fyp/core/theme/app_colors.dart';
import 'package:hire_near_fyp/core/theme/hn_text.dart';

/// Shared building blocks for the green HireNear screens.

const BorderRadius hnRadius = BorderRadius.all(Radius.circular(18));

List<BoxShadow> hnShadow([double opacity = 0.05]) => [
  BoxShadow(
    color: Colors.black.withValues(alpha: opacity),
    blurRadius: 14,
    offset: const Offset(0, 4),
  ),
];

/// White rounded card with a light border and shadow.
class HnCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry margin;
  final VoidCallback? onTap;
  final Color color;
  final Color borderColor;

  const HnCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(14),
    this.margin = EdgeInsets.zero,
    this.onTap,
    this.color = Colors.white,
    this.borderColor = AppColors.authFieldBorder,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: margin,
      decoration: BoxDecoration(
        color: color,
        borderRadius: hnRadius,
        border: Border.all(color: borderColor),
        boxShadow: hnShadow(0.04),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: hnRadius,
          onTap: onTap,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}

/// Light green rounded card.
class HnMintCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry margin;
  final VoidCallback? onTap;

  const HnMintCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(14),
    this.margin = EdgeInsets.zero,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return HnCard(
      padding: padding,
      margin: margin,
      onTap: onTap,
      color: AppColors.authGreenMint,
      borderColor: AppColors.authGreenBorder,
      child: child,
    );
  }
}

/// Round white button with an icon, e.g. back, heart, share.
class HnCircleButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;
  final double size;
  final Color iconColor;
  final Color background;
  final int badge;

  const HnCircleButton({
    super.key,
    required this.icon,
    this.onTap,
    this.size = 46,
    this.iconColor = Colors.black87,
    this.background = Colors.white,
    this.badge = 0,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Material(
            color: background,
            shape: const CircleBorder(),
            elevation: 2,
            shadowColor: Colors.black26,
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: onTap,
              child: SizedBox(
                width: size,
                height: size,
                child: Icon(icon, color: iconColor, size: size * 0.5),
              ),
            ),
          ),
          if (badge > 0)
            Positioned(right: -2, top: -2, child: HnCountBadge(count: badge)),
        ],
      ),
    );
  }
}

/// Small red circle with a number.
class HnCountBadge extends StatelessWidget {
  final int count;
  const HnCountBadge({super.key, required this.count});

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minWidth: 20, minHeight: 20),
      padding: const EdgeInsets.symmetric(horizontal: 5),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.statusRedFg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white, width: 1.5),
      ),
      child: Text(
        count > 99 ? '99+' : '$count',
        style: hnStyle(10.5, weight: FontWeight.w600, color: Colors.white),
      ),
    );
  }
}

/// Big screen title with an optional subtitle under it.
class HnPageTitle extends StatelessWidget {
  final String title;
  final String? subtitle;
  final TextAlign align;

  const HnPageTitle({
    super.key,
    required this.title,
    this.subtitle,
    this.align = TextAlign.start,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: align == TextAlign.center
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.start,
      children: [
        Text(
          title,
          textAlign: align,
          style: hnStyle(28, weight: FontWeight.w700, color: Colors.black),
        ),
        if (subtitle != null)
          Text(
            subtitle!,
            textAlign: align,
            style: hnStyle(15, color: Colors.black54),
          ),
      ],
    );
  }
}

/// "Popular Categories ............ See All ->"
class HnSectionHeader extends StatelessWidget {
  final String title;
  final String? actionText;
  final VoidCallback? onAction;
  final IconData? icon;

  const HnSectionHeader({
    super.key,
    required this.title,
    this.actionText,
    this.onAction,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        if (icon != null) ...[
          Icon(icon, color: AppColors.authGreen, size: 24),
          const SizedBox(width: 8),
        ],
        Expanded(
          child: Text(
            title,
            style: hnStyle(18, weight: FontWeight.w700, color: Colors.black),
          ),
        ),
        if (actionText != null)
          InkWell(
            onTap: onAction,
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
              child: Row(
                children: [
                  Text(
                    actionText!,
                    style: hnStyle(
                      14,
                      weight: FontWeight.w600,
                      color: AppColors.authGreen,
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Icon(
                    Icons.arrow_forward,
                    size: 18,
                    color: AppColors.authGreen,
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

/// Coloured pill showing a booking status.
class HnStatusPill extends StatelessWidget {
  final String status;
  final bool small;

  const HnStatusPill({super.key, required this.status, this.small = false});

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color fg;
    IconData icon;
    switch (status) {
      case BookingStatus.pending:
        bg = AppColors.statusPendingBg;
        fg = AppColors.statusPendingFg;
        icon = Icons.schedule;
        break;
      case BookingStatus.onTheWay:
      case BookingStatus.inProgress:
        bg = AppColors.statusBlueBg;
        fg = AppColors.statusBlueFg;
        icon = Icons.play_arrow_rounded;
        break;
      case BookingStatus.rejected:
      case BookingStatus.cancelled:
        bg = AppColors.statusRedBg;
        fg = AppColors.statusRedFg;
        icon = Icons.cancel;
        break;
      default:
        bg = AppColors.authGreenMint;
        fg = AppColors.authGreenDark;
        icon = Icons.check_circle;
    }
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: small ? 8 : 12,
        vertical: small ? 3 : 5,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: small ? 14 : 17, color: fg),
          const SizedBox(width: 4),
          Text(
            BookingStatus.label(status),
            style: hnStyle(
              small ? 11.5 : 13,
              weight: FontWeight.w600,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }
}

/// "★ 4.9 (2.5k reviews)"
class HnRating extends StatelessWidget {
  final double rating;
  final int count;
  final double size;

  const HnRating({
    super.key,
    required this.rating,
    required this.count,
    this.size = 14,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.star_rounded, color: AppColors.star, size: size + 4),
        const SizedBox(width: 3),
        Text(
          count == 0 ? 'New' : rating.toStringAsFixed(1),
          style: hnStyle(size, weight: FontWeight.w600, color: Colors.black),
        ),
        if (count > 0) ...[
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              '($count ${count == 1 ? 'review' : 'reviews'})',
              overflow: TextOverflow.ellipsis,
              style: hnStyle(size - 1.5, color: Colors.black54),
            ),
          ),
        ],
      ],
    );
  }
}

/// Five stars, filled up to [rating].
class HnStars extends StatelessWidget {
  final double rating;
  final double size;
  const HnStars({super.key, required this.rating, this.size = 18});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 1; i <= 5; i++)
          Icon(
            rating >= i
                ? Icons.star_rounded
                : rating >= i - 0.5
                ? Icons.star_half_rounded
                : Icons.star_outline_rounded,
            color: AppColors.star,
            size: size,
          ),
      ],
    );
  }
}

/// Green verified tick.
class HnVerifiedIcon extends StatelessWidget {
  final double size;
  const HnVerifiedIcon({super.key, this.size = 22});

  @override
  Widget build(BuildContext context) {
    return Icon(Icons.verified, color: AppColors.authGreen, size: size);
  }
}

/// Selectable rounded chip (filters, time slots, days).
class HnChoiceChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;
  final bool showCheck;

  const HnChoiceChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
    this.showCheck = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              gradient: selected
                  ? const LinearGradient(
                      colors: [AppColors.authGreen, AppColors.authGreenDark],
                    )
                  : null,
              color: selected ? null : AppColors.authSurface,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: selected ? AppColors.authGreen : AppColors.authFieldBorder,
              ),
              boxShadow: selected
                  ? [
                      BoxShadow(
                        color: AppColors.authGreen.withValues(alpha: 0.25),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ]
                  : null,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  Icon(
                    icon,
                    size: 18,
                    color: selected ? Colors.white : Colors.black87,
                  ),
                  const SizedBox(width: 6),
                ],
                Text(
                  label,
                  textAlign: TextAlign.center,
                  style: hnStyle(
                    14,
                    weight: FontWeight.w500,
                    color: selected ? Colors.white : Colors.black87,
                  ),
                ),
              ],
            ),
          ),
          if (selected && showCheck)
            Positioned(
              right: -4,
              top: -6,
              child: Container(
                padding: const EdgeInsets.all(1.5),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
                child: const CircleAvatar(
                  radius: 9,
                  backgroundColor: AppColors.authGreen,
                  child: Icon(Icons.check, size: 12, color: Colors.white),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Icon, big value and a label, in a light card (stats rows).
class HnStatTile extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final bool mint;

  const HnStatTile({
    super.key,
    required this.icon,
    required this.value,
    required this.label,
    this.mint = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
      decoration: BoxDecoration(
        color: mint ? AppColors.authGreenMint : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: mint ? AppColors.authGreenBorder : AppColors.authFieldBorder,
        ),
        boxShadow: hnShadow(0.03),
      ),
      child: Column(
        children: [
          Icon(icon, color: AppColors.authGreen, size: 24),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: hnStyle(17, weight: FontWeight.w700, color: Colors.black),
            ),
          ),
          // Scale down instead of breaking a word ("Complete-d").
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label.replaceAll(' ', '\n'),
              textAlign: TextAlign.center,
              style: hnStyle(11.5, color: Colors.black54, height: 1.2),
            ),
          ),
        ],
      ),
    );
  }
}

/// Settings and profile row: icon, title, subtitle and a trailing widget.
class HnMenuTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final Color iconColor;

  const HnMenuTile({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.iconColor = AppColors.authGreen,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Icon(icon, color: iconColor, size: 26),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: hnStyle(
                      15,
                      weight: FontWeight.w600,
                      color: Colors.black,
                    ),
                  ),
                  if (subtitle != null)
                    Text(
                      subtitle!,
                      style: hnStyle(12.5, color: Colors.black54),
                    ),
                ],
              ),
            ),
            trailing ??
                const Icon(Icons.chevron_right, color: Colors.black54),
          ],
        ),
      ),
    );
  }
}

/// White card that groups [HnMenuTile]s with thin dividers.
class HnMenuGroup extends StatelessWidget {
  final List<Widget> children;
  const HnMenuGroup({super.key, required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: hnRadius,
        border: Border.all(color: AppColors.authFieldBorder),
        boxShadow: hnShadow(0.03),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0)
              const Divider(
                height: 1,
                indent: 56,
                color: AppColors.authFieldBorder,
              ),
            children[i],
          ],
        ],
      ),
    );
  }
}

/// Green on/off switch.
class HnSwitch extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;
  const HnSwitch({super.key, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Switch(
      value: value,
      onChanged: onChanged,
      activeThumbColor: Colors.white,
      activeTrackColor: AppColors.authGreen,
      inactiveThumbColor: Colors.white,
      inactiveTrackColor: AppColors.authFieldBorder,
      trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
    );
  }
}

/// Big green gradient button, optionally with a leading icon.
class HnPrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final IconData? icon;
  final bool trailingArrow;
  final bool isLoading;
  final double height;

  const HnPrimaryButton({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
    this.trailingArrow = false,
    this.isLoading = false,
    this.height = 56,
  });

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(height / 2);
    final enabled = onTap != null && !isLoading;
    return Opacity(
      opacity: onTap == null ? 0.55 : 1,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: radius,
          boxShadow: [
            BoxShadow(
              color: AppColors.authGreen.withValues(alpha: 0.3),
              blurRadius: 12,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: radius,
            onTap: enabled ? onTap : null,
            child: Ink(
              height: height,
              decoration: BoxDecoration(
                borderRadius: radius,
                gradient: const LinearGradient(
                  colors: [AppColors.authGreen, AppColors.authGreenDark],
                ),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Center(
                child: isLoading
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2.5,
                        ),
                      )
                    : Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (icon != null) ...[
                            Icon(icon, color: Colors.white, size: 24),
                            const SizedBox(width: 10),
                          ],
                          Flexible(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                label,
                                style: hnStyle(
                                  17,
                                  weight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                          if (trailingArrow) ...[
                            const SizedBox(width: 10),
                            const Icon(
                              Icons.arrow_forward,
                              color: Colors.white,
                              size: 22,
                            ),
                          ],
                        ],
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// White pill with a green border.
class HnOutlineButton extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final IconData? icon;
  final bool trailingArrow;
  final double height;
  final Color color;
  final double fontSize;

  const HnOutlineButton({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
    this.trailingArrow = false,
    this.height = 50,
    this.color = AppColors.authGreenDark,
    this.fontSize = 15,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          foregroundColor: color,
          backgroundColor: Colors.white,
          side: BorderSide(color: color, width: 1.4),
          shape: const StadiumBorder(),
          padding: const EdgeInsets.symmetric(horizontal: 14),
        ),
        // FittedBox shrinks long labels instead of overflowing, and works
        // whether or not the button's width is limited.
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 20, color: color),
                const SizedBox(width: 6),
              ],
              Text(
                label,
                style: hnStyle(fontSize, weight: FontWeight.w600, color: color),
              ),
              if (trailingArrow) ...[
                const SizedBox(width: 6),
                Icon(Icons.arrow_forward, size: 20, color: color),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Centered icon and message for empty lists.
class HnEmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? message;
  final Widget? action;

  const HnEmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.message,
    this.action,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 40),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 90,
            height: 90,
            decoration: const BoxDecoration(
              color: AppColors.authGreenMint,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 44, color: AppColors.authGreen),
          ),
          const SizedBox(height: 14),
          Text(
            title,
            textAlign: TextAlign.center,
            style: hnStyle(17, weight: FontWeight.w600, color: Colors.black),
          ),
          if (message != null) ...[
            const SizedBox(height: 4),
            Text(
              message!,
              textAlign: TextAlign.center,
              style: hnStyle(14, color: Colors.black54),
            ),
          ],
          if (action != null) ...[const SizedBox(height: 16), action!],
        ],
      ),
    );
  }
}

/// Icon in a soft green circle.
class HnIconCircle extends StatelessWidget {
  final IconData icon;
  final double size;
  final Color background;
  final Color color;

  const HnIconCircle({
    super.key,
    required this.icon,
    this.size = 48,
    this.background = AppColors.authGreenMint,
    this.color = AppColors.authGreen,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: background, shape: BoxShape.circle),
      child: Icon(icon, color: color, size: size * 0.52),
    );
  }
}

/// Shows a short "coming soon" message.
void showComingSoon(BuildContext context, String what) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text('$what is coming soon'),
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.authGreenDark,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
}

/// Shows a short green or red message.
void showHnMessage(BuildContext context, String text, {bool error = false}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(text),
        behavior: SnackBarBehavior.floating,
        backgroundColor: error
            ? AppColors.statusRedFg
            : AppColors.authGreenDark,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
}
