import 'package:flutter/material.dart';
import 'package:hire_near_fyp/app/session.dart';
import 'package:hire_near_fyp/core/theme/app_colors.dart';
import 'package:hire_near_fyp/core/theme/hn_text.dart';
import 'package:hire_near_fyp/core/utils/formatters.dart';
import 'package:hire_near_fyp/core/widgets/hn_avatar.dart';
import 'package:hire_near_fyp/core/widgets/hn_background.dart';
import 'package:hire_near_fyp/core/widgets/hn_logo.dart';
import 'package:hire_near_fyp/core/widgets/hn_widgets.dart';
import 'package:hire_near_fyp/features/become_worker/presentation/screens/become_professional_screen.dart';
import 'package:hire_near_fyp/features/booking/presentation/viewmodels/booking_view_model.dart';
import 'package:hire_near_fyp/features/booking/presentation/widgets/booking_widgets.dart';
import 'package:hire_near_fyp/features/home/presentation/screens/main_screen.dart';
import 'package:hire_near_fyp/features/notifications/presentation/widgets/notification_bell.dart';
import 'package:hire_near_fyp/features/profile/presentation/screens/personal_info_screen.dart';
import 'package:hire_near_fyp/features/profile/presentation/screens/saved_workers_screen.dart';
import 'package:hire_near_fyp/features/profile/presentation/screens/settings_screen.dart';
import 'package:hire_near_fyp/features/profile/presentation/viewmodels/profile_view_model.dart';
import 'package:hire_near_fyp/features/profile/presentation/widgets/info_sheets.dart';
import 'package:provider/provider.dart';

/// The customer's "My Profile" tab.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  void _push(BuildContext context, Widget screen) =>
      Navigator.push(context, MaterialPageRoute(builder: (_) => screen));

  Future<void> _switchToWorker(BuildContext context) async {
    final vm = context.read<ProfileViewModel>();
    final ok = await vm.switchRole('worker');
    if (!context.mounted) return;
    if (ok) {
      goHome(context, 'worker');
    } else {
      showHnMessage(context, 'Could not switch mode', error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ProfileViewModel>();
    final bookings = context.watch<BookingViewModel>();
    final user = vm.user;

    if (user == null) {
      return const HnBackground(child: SafeArea(child: HnLoader()));
    }

    return HnBackground(
      child: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            const Row(
              children: [
                SizedBox(width: 46),
                Expanded(child: Center(child: HnWordmark())),
                NotificationBell(),
              ],
            ),
            const SizedBox(height: 10),
            const HnPageTitle(
              title: 'My Profile',
              subtitle: 'Manage your account and preferences',
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                HnAvatar(
                  name: user.name,
                  imageUrl: user.avatarUrl,
                  size: 118,
                  showBorder: true,
                  badgeIcon: Icons.photo_camera,
                  onBadgeTap: () => showComingSoon(context, 'Photo upload'),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              user.name,
                              overflow: TextOverflow.ellipsis,
                              style: hnStyle(
                                23,
                                weight: FontWeight.w700,
                                color: Colors.black,
                              ),
                            ),
                          ),
                          if (user.isVerified) ...[
                            const SizedBox(width: 6),
                            const HnVerifiedIcon(),
                          ],
                        ],
                      ),
                      Text(
                        user.email,
                        overflow: TextOverflow.ellipsis,
                        style: hnStyle(14, color: AppColors.authNavy),
                      ),
                      Row(
                        children: [
                          const Icon(Icons.call, size: 16),
                          const SizedBox(width: 4),
                          Text(
                            user.phone.isEmpty ? 'Add phone' : user.phone,
                            style: hnStyle(14, color: AppColors.authNavy),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: AppColors.authGreen),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.workspace_premium_outlined,
                              size: 18,
                              color: AppColors.authGreenDark,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              user.createdAt == null
                                  ? 'HireNear Member'
                                  : 'Member since ${Fmt.month(user.createdAt!.month)} ${user.createdAt!.year}',
                              style: hnStyle(
                                12.5,
                                weight: FontWeight.w600,
                                color: AppColors.authGreenDark,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: HnStatTile(
                    icon: Icons.calendar_month,
                    value: '${bookings.bookings.length}',
                    label: 'Bookings',
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: HnStatTile(
                    icon: Icons.check_circle,
                    value: '${bookings.completedCount}',
                    label: 'Completed',
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: HnStatTile(
                    icon: Icons.favorite,
                    value: '${user.favoriteWorkerIds.length}',
                    label: 'Saved',
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: HnStatTile(
                    icon: Icons.payments,
                    value: Fmt.compact(bookings.totalSpent),
                    label: 'PKR Spent',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            HnMintCard(
              padding: EdgeInsets.zero,
              onTap: () => _push(context, const PersonalInfoScreen()),
              child: HnMenuTile(
                icon: Icons.location_on,
                title: 'Addresses',
                subtitle: user.displayLocation,
              ),
            ),
            const SizedBox(height: 12),
            HnCard(
              padding: EdgeInsets.zero,
              color: AppColors.promoDark,
              borderColor: AppColors.promoDark,
              onTap: user.isWorker
                  ? () => _switchToWorker(context)
                  : () => _push(context, const BecomeProfessionalScreen()),
              child: _DarkTile(
                title: user.isWorker
                    ? 'Switch to Worker Mode'
                    : 'Become a Professional',
                subtitle: user.isWorker
                    ? 'See your jobs, earnings and reviews'
                    : 'Offer your skills and earn money',
              ),
            ),
            const SizedBox(height: 12),
            HnMenuGroup(
              children: [
                HnMenuTile(
                  icon: Icons.favorite,
                  title: 'Saved Workers',
                  subtitle: 'Your favourite professionals',
                  onTap: () => _push(context, const SavedWorkersScreen()),
                ),
                HnMenuTile(
                  icon: Icons.calendar_month,
                  title: 'My Bookings',
                  subtitle: 'View and manage bookings',
                  onTap: () => MainScreen.goToTab(context, 1),
                ),
                HnMenuTile(
                  icon: Icons.credit_card,
                  title: 'Payment Methods',
                  subtitle: 'Cash after service',
                  onTap: () => showComingSoon(context, 'Online payment'),
                ),
                HnMenuTile(
                  icon: Icons.shield_outlined,
                  title: 'Account Security',
                  subtitle: 'Change password & security',
                  onTap: () => _push(context, const SettingsScreen()),
                ),
                HnMenuTile(
                  icon: Icons.notifications,
                  title: 'Notification Preferences',
                  subtitle: 'Manage your notifications',
                  onTap: () => _push(context, const SettingsScreen()),
                ),
                HnMenuTile(
                  icon: Icons.headset_mic_outlined,
                  title: 'Help Centre',
                  subtitle: 'FAQs, support and contact us',
                  onTap: () => showHelpCentre(context),
                ),
                HnMenuTile(
                  icon: Icons.info_outline,
                  title: 'About HireNear',
                  subtitle: 'App version $appVersion',
                  onTap: () => showAboutHireNear(context),
                ),
              ],
            ),
            const SizedBox(height: 14),
            LogoutButton(onTap: () => confirmLogOut(context)),
          ],
        ),
      ),
    );
  }
}

class _DarkTile extends StatelessWidget {
  final String title;
  final String subtitle;
  const _DarkTile({required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          const Icon(Icons.engineering, color: AppColors.promoYellow, size: 30),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: hnStyle(15.5, weight: FontWeight.w700, color: Colors.white),
                ),
                Text(subtitle, style: hnStyle(12.5, color: Colors.white70)),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: Colors.white),
        ],
      ),
    );
  }
}

/// Light green "Logout" button with red text.
class LogoutButton extends StatelessWidget {
  final VoidCallback onTap;
  const LogoutButton({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.authGreenMint,
      borderRadius: BorderRadius.circular(28),
      child: InkWell(
        borderRadius: BorderRadius.circular(28),
        onTap: onTap,
        child: Container(
          height: 54,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: AppColors.authGreenBorder),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.logout, color: AppColors.statusRedFg),
              const SizedBox(width: 8),
              Text(
                'Logout',
                style: hnStyle(
                  17,
                  weight: FontWeight.w600,
                  color: AppColors.statusRedFg,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
