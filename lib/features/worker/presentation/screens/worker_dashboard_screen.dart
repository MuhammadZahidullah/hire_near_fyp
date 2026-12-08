import 'package:flutter/material.dart';
import 'package:hire_near_fyp/app/session.dart';
import 'package:hire_near_fyp/core/theme/app_colors.dart';
import 'package:hire_near_fyp/core/theme/hn_text.dart';
import 'package:hire_near_fyp/core/utils/formatters.dart';
import 'package:hire_near_fyp/core/widgets/hn_avatar.dart';
import 'package:hire_near_fyp/core/widgets/hn_background.dart';
import 'package:hire_near_fyp/core/widgets/hn_logo.dart';
import 'package:hire_near_fyp/core/widgets/hn_widgets.dart';
import 'package:hire_near_fyp/features/auth/domain/entities/user_entity.dart';
import 'package:hire_near_fyp/features/become_worker/presentation/screens/become_professional_screen.dart';
import 'package:hire_near_fyp/features/booking/presentation/widgets/booking_widgets.dart';
import 'package:hire_near_fyp/features/chat/presentation/screens/messages_screen.dart';
import 'package:hire_near_fyp/features/chat/presentation/viewmodels/chat_view_model.dart';
import 'package:hire_near_fyp/features/notifications/presentation/widgets/notification_bell.dart';
import 'package:hire_near_fyp/features/profile/presentation/screens/settings_screen.dart';
import 'package:hire_near_fyp/features/profile/presentation/viewmodels/profile_view_model.dart';
import 'package:hire_near_fyp/features/review/presentation/screens/worker_reviews_screen.dart';
import 'package:hire_near_fyp/features/wallet/presentation/viewmodels/wallet_view_model.dart';
import 'package:hire_near_fyp/features/wallet/presentation/widgets/earnings_charts.dart';
import 'package:hire_near_fyp/features/worker/presentation/screens/worker_shell.dart';
import 'package:hire_near_fyp/features/worker/presentation/viewmodels/worker_dashboard_view_model.dart';
import 'package:hire_near_fyp/features/worker/presentation/widgets/worker_booking_card.dart';
import 'package:provider/provider.dart';

/// Lets the worker edit the availability text on their profile.
Future<void> showAvailabilityDialog(BuildContext context, UserEntity user) async {
  final controller = TextEditingController(text: user.availability);
  final value = await showDialog<String>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: Colors.white,
      title: const Text('Set Availability'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: controller,
            decoration: const InputDecoration(
              hintText: 'e.g. Mon - Sat • 9:00 AM - 9:00 PM',
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final preset in const [
                'Mon - Sat • 9:00 AM - 9:00 PM',
                'Every day • 8:00 AM - 8:00 PM',
                'Weekends only • 10:00 AM - 6:00 PM',
              ])
                ActionChip(
                  label: Text(preset, style: const TextStyle(fontSize: 12)),
                  onPressed: () => controller.text = preset,
                ),
            ],
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(ctx, controller.text.trim()),
          child: const Text('Save'),
        ),
      ],
    ),
  );
  controller.dispose();
  if (value == null || value.isEmpty || !context.mounted) return;
  final ok = await context.read<ProfileViewModel>().setAvailability(value);
  if (context.mounted) {
    showHnMessage(
      context,
      ok ? 'Availability updated' : 'Could not save',
      error: !ok,
    );
  }
}


/// Worker home: profile card, stats, monthly chart and new requests.
class WorkerDashboardScreen extends StatelessWidget {
  const WorkerDashboardScreen({super.key});

  void _push(BuildContext context, Widget screen) =>
      Navigator.push(context, MaterialPageRoute(builder: (_) => screen));

  Future<void> _openMenu(BuildContext context, UserEntity user) async {
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: Colors.white,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            HnMenuTile(
              icon: Icons.chat_bubble_outline,
              title: 'Messages',
              onTap: () {
                Navigator.pop(ctx);
                _push(
                  context,
                  const MessagesScreen(
                    showBack: true,
                    tagline: 'Work • Earn • Grow',
                  ),
                );
              },
            ),
            HnMenuTile(
              icon: Icons.star_outline,
              title: 'My Reviews',
              onTap: () {
                Navigator.pop(ctx);
                _push(context, WorkerReviewsScreen(worker: user, isOwn: true));
              },
            ),
            HnMenuTile(
              icon: Icons.settings_outlined,
              title: 'Settings',
              onTap: () {
                Navigator.pop(ctx);
                _push(context, const SettingsScreen());
              },
            ),
            HnMenuTile(
              icon: Icons.swap_horiz,
              title: 'Switch to Customer Mode',
              onTap: () async {
                Navigator.pop(ctx);
                final ok = await context.read<ProfileViewModel>().switchRole(
                  'user',
                );
                if (ok && context.mounted) goHome(context, 'user');
              },
            ),
            HnMenuTile(
              icon: Icons.logout,
              iconColor: AppColors.statusRedFg,
              title: 'Log Out',
              onTap: () {
                Navigator.pop(ctx);
                confirmLogOut(context);
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<ProfileViewModel>();
    final user = profile.user;
    final bookings = context.watch<WorkerDashboardViewModel>();
    final wallet = context.watch<WalletViewModel>();
    final unreadChats = context.watch<ChatViewModel>().totalUnread;

    if (user == null) {
      return const HnBackground(child: SafeArea(child: HnLoader()));
    }
    final summary = wallet.summary;
    final pending = bookings.pendingBookings;

    return HnBackground(
      child: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            Row(
              children: [
                HnCircleButton(
                  icon: Icons.menu,
                  size: 44,
                  onTap: () => _openMenu(context, user),
                ),
                const Expanded(
                  child: Center(
                    child: HnWordmark(tagline: 'Work • Earn • Grow', scale: 0.85),
                  ),
                ),
                HnCircleButton(
                  icon: Icons.chat_bubble_outline,
                  size: 40,
                  badge: unreadChats,
                  onTap: () => _push(
                    context,
                    const MessagesScreen(
                      showBack: true,
                      tagline: 'Work • Earn • Grow',
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                const NotificationBell(size: 40),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                HnAvatar(
                  name: user.name,
                  imageUrl: user.avatarUrl,
                  size: 104,
                  showBorder: true,
                  showVerified: user.isVerified,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user.name,
                        overflow: TextOverflow.ellipsis,
                        style: hnStyle(22, weight: FontWeight.w700, color: Colors.black),
                      ),
                      const SizedBox(height: 2),
                      VerificationPill(verified: user.isVerified),
                      const SizedBox(height: 4),
                      Text(
                        '${user.skill ?? 'Professional'} • '
                        '${user.experience ?? 'New'} Experience',
                        style: hnStyle(12.5, color: Colors.black87),
                      ),
                    ],
                  ),
                ),
                _OnlineToggle(
                  online: user.isOnline,
                  onChanged: profile.setOnline,
                ),
              ],
            ),
            if ((user.skill ?? '').isEmpty || user.priceOrZero == 0) ...[
              const SizedBox(height: 12),
              HnMintCard(
                onTap: () => _push(
                  context,
                  const BecomeProfessionalScreen(editMode: true),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.info_outline, color: AppColors.authGreen),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Add your price and services so customers can book you.',
                        style: hnStyle(13.5),
                      ),
                    ),
                    const Icon(Icons.chevron_right),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: HnStatTile(
                    icon: Icons.account_balance_wallet,
                    value: Fmt.compact(summary.totalEarnings),
                    label: 'PKR Earned',
                    mint: true,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: HnStatTile(
                    icon: Icons.calendar_month,
                    value: '${bookings.allBookings.length}',
                    label: 'Total Bookings',
                    mint: true,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: HnStatTile(
                    icon: Icons.check_circle,
                    value: '${bookings.completedCount}',
                    label: 'Completed',
                    mint: true,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: HnStatTile(
                    icon: Icons.star_rounded,
                    value: user.reviewCount == 0
                        ? 'New'
                        : user.rating.toStringAsFixed(1),
                    label: 'Rating',
                    mint: true,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            HnCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  HnSectionHeader(
                    icon: Icons.bar_chart,
                    title: 'This Month',
                    actionText: 'View Details',
                    onAction: () => WorkerShell.goToTab(context, 2),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            Fmt.pkr(summary.thisMonth),
                            style: hnStyle(22, weight: FontWeight.w800, color: Colors.black),
                          ),
                          Text('Earnings', style: hnStyle(14, color: Colors.black54)),
                          Row(
                            children: [
                              Icon(
                                summary.growthPercent >= 0
                                    ? Icons.arrow_upward
                                    : Icons.arrow_downward,
                                color: summary.growthPercent >= 0
                                    ? AppColors.authGreen
                                    : AppColors.statusRedFg,
                                size: 20,
                              ),
                              Text(
                                '${summary.growthPercent >= 0 ? '+' : ''}${summary.growthPercent}%',
                                style: hnStyle(
                                  16,
                                  weight: FontWeight.w700,
                                  color: summary.growthPercent >= 0
                                      ? AppColors.authGreen
                                      : AppColors.statusRedFg,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: EarningsLineChart(
                          values: summary.weekly,
                          labels: const ['1-7', '8-14', '15-21', '22-31'],
                          height: 110,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                const Icon(Icons.notifications, color: AppColors.authGreen),
                const SizedBox(width: 6),
                Text(
                  'Booking Requests',
                  style: hnStyle(18, weight: FontWeight.w700, color: Colors.black),
                ),
                const SizedBox(width: 6),
                if (pending.isNotEmpty) HnCountBadge(count: pending.length),
                const Spacer(),
                GestureDetector(
                  onTap: () => WorkerShell.goToTab(context, 1),
                  child: Row(
                    children: [
                      Text(
                        'View All',
                        style: hnStyle(14, weight: FontWeight.w600, color: AppColors.authGreen),
                      ),
                      const Icon(Icons.arrow_forward, size: 18, color: AppColors.authGreen),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            if (!bookings.loaded)
              const HnLoader()
            else if (pending.isEmpty)
              HnCard(
                child: Row(
                  children: [
                    const HnIconCircle(icon: Icons.inbox_outlined),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        user.isOnline
                            ? 'No new requests right now. New bookings will appear here.'
                            : 'You are offline. Go online so customers know you are available.',
                        style: hnStyle(13.5, color: Colors.black54),
                      ),
                    ),
                  ],
                ),
              )
            else
              for (final b in pending.take(3))
                WorkerBookingCard(booking: b, compact: true),
            const SizedBox(height: 8),
            Row(
              children: [
                _QuickAction(
                  icon: Icons.calendar_month,
                  label: 'Set\nAvailability',
                  onTap: () => showAvailabilityDialog(context, user),
                ),
                _QuickAction(
                  icon: Icons.settings,
                  label: 'Manage\nServices',
                  onTap: () => _push(
                    context,
                    const BecomeProfessionalScreen(editMode: true),
                  ),
                ),
                _QuickAction(
                  icon: Icons.bar_chart,
                  label: 'View\nEarnings',
                  onTap: () => WorkerShell.goToTab(context, 2),
                ),
                _QuickAction(
                  icon: Icons.reviews_outlined,
                  label: 'Customer\nReviews',
                  onTap: () => _push(
                    context,
                    WorkerReviewsScreen(worker: user, isOwn: true),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// "Verified Professional" or "Verification Pending" pill.
class VerificationPill extends StatelessWidget {
  final bool verified;
  const VerificationPill({super.key, required this.verified});

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: verified ? AppColors.authGreenMint : AppColors.statusPendingBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: verified ? AppColors.authGreenBorder : AppColors.statusPendingBg,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            verified ? Icons.verified_user : Icons.hourglass_top,
            size: 16,
            color: verified ? AppColors.authGreen : AppColors.statusPendingFg,
          ),
          const SizedBox(width: 4),
          Text(
            verified ? 'Verified Professional' : 'Verification Pending',
            style: hnStyle(
              12,
              weight: FontWeight.w600,
              color: verified ? AppColors.authGreenDark : AppColors.statusPendingFg,
            ),
          ),
        ],
      ),
    ),
    );
  }
}

class _OnlineToggle extends StatelessWidget {
  final bool online;
  final ValueChanged<bool> onChanged;
  const _OnlineToggle({required this.online, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onChanged(!online),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: online ? AppColors.authGreenMint : AppColors.catGrey,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: online ? AppColors.authGreenBorder : AppColors.authFieldBorder,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 11,
              height: 11,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: online ? AppColors.authGreen : Colors.black38,
              ),
            ),
            const SizedBox(width: 6),
            Text(
              online ? 'Online' : 'Offline',
              style: hnStyle(
                14,
                weight: FontWeight.w600,
                color: online ? AppColors.authGreenDark : Colors.black54,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _QuickAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: HnMintCard(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
          onTap: onTap,
          child: Column(
            children: [
              Icon(icon, color: AppColors.authGreen, size: 26),
              const SizedBox(height: 4),
              Text(
                label,
                textAlign: TextAlign.center,
                style: hnStyle(11.5, weight: FontWeight.w500, height: 1.2),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
