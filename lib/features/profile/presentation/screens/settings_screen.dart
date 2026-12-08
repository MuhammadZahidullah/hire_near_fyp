import 'package:flutter/material.dart';
import 'package:hire_near_fyp/app/session.dart';
import 'package:hire_near_fyp/core/theme/app_colors.dart';
import 'package:hire_near_fyp/core/theme/hn_text.dart';
import 'package:hire_near_fyp/core/widgets/hn_avatar.dart';
import 'package:hire_near_fyp/core/widgets/hn_background.dart';
import 'package:hire_near_fyp/core/widgets/hn_widgets.dart';
import 'package:hire_near_fyp/features/auth/presentation/viewmodels/auth_view_model.dart';
import 'package:hire_near_fyp/features/become_worker/presentation/screens/become_professional_screen.dart';
import 'package:hire_near_fyp/features/notifications/presentation/widgets/notification_bell.dart';
import 'package:hire_near_fyp/features/profile/presentation/screens/personal_info_screen.dart';
import 'package:hire_near_fyp/features/profile/presentation/screens/profile_screen.dart';
import 'package:hire_near_fyp/features/profile/presentation/viewmodels/profile_view_model.dart';
import 'package:hire_near_fyp/features/profile/presentation/widgets/info_sheets.dart';
import 'package:provider/provider.dart';

/// Settings for customers and workers. Workers also get their
/// professional settings and the switch back to customer mode.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _changePassword(BuildContext context) async {
    final email = context.read<ProfileViewModel>().userEmail;
    if (email.isEmpty) return;
    final sent = await context.read<AuthViewModel>().sendPasswordReset(email);
    if (!context.mounted) return;
    showHnMessage(
      context,
      sent
          ? 'We sent a password reset link to $email'
          : 'Could not send the email. Try again later.',
      error: !sent,
    );
  }

  Future<void> _switchRole(BuildContext context, String role) async {
    final ok = await context.read<ProfileViewModel>().switchRole(role);
    if (!context.mounted) return;
    if (ok) {
      goHome(context, role);
    } else {
      showHnMessage(context, 'Could not switch mode', error: true);
    }
  }

  void _push(BuildContext context, Widget screen) =>
      Navigator.push(context, MaterialPageRoute(builder: (_) => screen));

  Widget _sectionTitle(IconData? icon, String text) => Padding(
    padding: const EdgeInsets.fromLTRB(4, 18, 4, 8),
    child: Row(
      children: [
        if (icon != null) ...[
          Icon(icon, color: AppColors.authGreen, size: 26),
          const SizedBox(width: 8),
        ],
        Text(text, style: hnStyle(19, weight: FontWeight.w700, color: Colors.black)),
      ],
    ),
  );

  Widget _value(String text) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(text, style: hnStyle(14, color: Colors.black87)),
      const SizedBox(width: 4),
      const Icon(Icons.keyboard_arrow_down, color: Colors.black54),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ProfileViewModel>();
    final user = vm.user;
    if (user == null) {
      return const Scaffold(body: SizedBox.shrink());
    }
    final worker = user.isWorkerMode;

    return Scaffold(
      body: HnBackground(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
            children: [
              Row(
                children: [
                  HnCircleButton(
                    icon: Icons.arrow_back_ios_new,
                    size: 44,
                    onTap: () => Navigator.pop(context),
                  ),
                  Expanded(
                    child: Column(
                      children: [
                        Text(
                          'Settings',
                          style: hnStyle(26, weight: FontWeight.w700, color: Colors.black),
                        ),
                        Text(
                          'Manage your account settings',
                          style: hnStyle(13.5, color: AppColors.authGreenDark),
                        ),
                      ],
                    ),
                  ),
                  const NotificationBell(size: 44),
                ],
              ),
              const SizedBox(height: 16),
              HnCard(
                color: AppColors.authSurface,
                child: Row(
                  children: [
                    HnAvatar(
                      name: user.name,
                      imageUrl: user.avatarUrl,
                      size: 84,
                      showBorder: true,
                      badgeIcon: Icons.photo_camera,
                      onBadgeTap: () => showComingSoon(context, 'Photo upload'),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            user.name,
                            overflow: TextOverflow.ellipsis,
                            style: hnStyle(20, weight: FontWeight.w700, color: Colors.black),
                          ),
                          Text(
                            worker ? user.professionTitle : user.email,
                            overflow: TextOverflow.ellipsis,
                            style: hnStyle(14),
                          ),
                          const SizedBox(height: 6),
                          HnOutlineButton(
                            label: 'Edit Profile',
                            icon: Icons.edit_outlined,
                            height: 38,
                            fontSize: 13.5,
                            onTap: () =>
                                _push(context, const PersonalInfoScreen()),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              HnMintCard(
                padding: EdgeInsets.zero,
                child: HnMenuTile(
                  icon: Icons.notifications,
                  title: 'Notifications',
                  subtitle: 'Get notified about bookings, messages and offers',
                  trailing: HnSwitch(
                    value: user.notificationsEnabled,
                    onChanged: (v) => vm.updateSettings(notifications: v),
                  ),
                ),
              ),
              _sectionTitle(Icons.person, 'Account Settings'),
              HnMenuGroup(
                children: [
                  HnMenuTile(
                    icon: Icons.person,
                    title: 'Personal Information',
                    subtitle: 'Name, phone, address',
                    onTap: () => _push(context, const PersonalInfoScreen()),
                  ),
                  if (worker)
                    HnMenuTile(
                      icon: Icons.build,
                      title: 'Skills & Services',
                      subtitle: 'Manage your skills, price and services',
                      onTap: () => _push(
                        context,
                        const BecomeProfessionalScreen(editMode: true),
                      ),
                    ),
                  HnMenuTile(
                    icon: Icons.lock,
                    title: 'Change Password',
                    subtitle: 'We will email you a reset link',
                    onTap: () => _changePassword(context),
                  ),
                  HnMenuTile(
                    icon: Icons.verified_user,
                    title: 'Two-Factor Authentication',
                    subtitle: 'Add extra security',
                    trailing: HnSwitch(
                      value: false,
                      onChanged: (_) =>
                          showComingSoon(context, 'Two-factor authentication'),
                    ),
                  ),
                  HnMenuTile(
                    icon: Icons.fingerprint,
                    title: 'Biometric Login',
                    subtitle: 'Use fingerprint or face ID',
                    trailing: HnSwitch(
                      value: false,
                      onChanged: (_) =>
                          showComingSoon(context, 'Biometric login'),
                    ),
                  ),
                ],
              ),
              _sectionTitle(Icons.settings, 'Preferences'),
              HnMenuGroup(
                children: [
                  HnMenuTile(
                    icon: Icons.language,
                    title: 'Language',
                    trailing: _value('English'),
                    onTap: () => showComingSoon(context, 'Urdu language'),
                  ),
                  HnMenuTile(
                    icon: Icons.light_mode_outlined,
                    title: 'Appearance',
                    trailing: _value('Light Mode'),
                    onTap: () => showComingSoon(context, 'Dark mode'),
                  ),
                  HnMenuTile(
                    icon: Icons.location_on,
                    title: 'Location Services',
                    subtitle: 'Find nearby professionals',
                    trailing: HnSwitch(
                      value: user.locationEnabled,
                      onChanged: (v) => vm.updateSettings(location: v),
                    ),
                  ),
                  HnMenuTile(
                    icon: Icons.straighten,
                    title: 'Units',
                    trailing: _value('Metric (km)'),
                  ),
                ],
              ),
              _sectionTitle(Icons.shield, 'Privacy & Support'),
              HnMenuGroup(
                children: [
                  HnMenuTile(
                    icon: Icons.shield_outlined,
                    title: 'Privacy Policy',
                    subtitle: 'Learn how we protect your data',
                    onTap: () => showPrivacy(context),
                  ),
                  HnMenuTile(
                    icon: Icons.description_outlined,
                    title: 'Terms & Conditions',
                    subtitle: 'Read our terms and policies',
                    onTap: () => showTerms(context),
                  ),
                  HnMenuTile(
                    icon: Icons.headset_mic_outlined,
                    title: 'Help Centre',
                    subtitle: 'FAQs and support',
                    onTap: () => showHelpCentre(context),
                  ),
                  HnMenuTile(
                    icon: Icons.mail_outline,
                    title: 'Contact Us',
                    subtitle: supportEmail,
                    onTap: () => showContactSupport(context),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (user.isWorker)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: HnOutlineButton(
                    label: worker
                        ? 'Switch to Customer Mode'
                        : 'Switch to Worker Mode',
                    icon: Icons.swap_horiz,
                    height: 52,
                    onTap: () => _switchRole(context, worker ? 'user' : 'worker'),
                  ),
                ),
              LogoutButton(onTap: () => confirmLogOut(context)),
              const SizedBox(height: 14),
              const AppVersionCard(),
            ],
          ),
        ),
      ),
    );
  }
}
