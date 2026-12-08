import 'package:flutter/material.dart';
import 'package:hire_near_fyp/app/session.dart';
import 'package:hire_near_fyp/core/constants/service_categories.dart';
import 'package:hire_near_fyp/core/theme/app_colors.dart';
import 'package:hire_near_fyp/core/theme/hn_text.dart';
import 'package:hire_near_fyp/core/widgets/hn_avatar.dart';
import 'package:hire_near_fyp/core/widgets/hn_background.dart';
import 'package:hire_near_fyp/core/widgets/hn_logo.dart';
import 'package:hire_near_fyp/core/widgets/hn_widgets.dart';
import 'package:hire_near_fyp/features/become_worker/presentation/screens/become_professional_screen.dart';
import 'package:hire_near_fyp/features/booking/presentation/widgets/booking_widgets.dart';
import 'package:hire_near_fyp/features/home/presentation/screens/worker_profile_screen.dart';
import 'package:hire_near_fyp/features/profile/presentation/screens/profile_screen.dart';
import 'package:hire_near_fyp/features/profile/presentation/screens/settings_screen.dart';
import 'package:hire_near_fyp/features/profile/presentation/viewmodels/profile_view_model.dart';
import 'package:hire_near_fyp/features/profile/presentation/widgets/info_sheets.dart';
import 'package:hire_near_fyp/features/review/presentation/screens/worker_reviews_screen.dart';
import 'package:hire_near_fyp/features/worker/presentation/screens/worker_dashboard_screen.dart';
import 'package:provider/provider.dart';

/// The worker's own "My Profile" tab.
class MyWorkerProfileScreen extends StatelessWidget {
  const MyWorkerProfileScreen({super.key});

  void _push(BuildContext context, Widget screen) =>
      Navigator.push(context, MaterialPageRoute(builder: (_) => screen));

  @override
  Widget build(BuildContext context) {
    final user = context.watch<ProfileViewModel>().user;
    if (user == null) {
      return const HnBackground(child: SafeArea(child: HnLoader()));
    }
    final about = (user.description ?? '').trim();

    return HnBackground(
      child: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            Row(
              children: [
                HnCircleButton(
                  icon: Icons.visibility_outlined,
                  size: 44,
                  onTap: () => _push(
                    context,
                    WorkerProfileScreen(workerId: user.id, initial: user),
                  ),
                ),
                const Expanded(
                  child: Center(
                    child: HnWordmark(tagline: 'Work • Earn • Grow', scale: 0.9),
                  ),
                ),
                HnCircleButton(
                  icon: Icons.settings_outlined,
                  size: 44,
                  onTap: () => _push(context, const SettingsScreen()),
                ),
              ],
            ),
            const SizedBox(height: 10),
            const HnPageTitle(
              title: 'My Profile',
              subtitle: 'Manage your professional profile',
              align: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                HnAvatar(
                  name: user.name,
                  imageUrl: user.avatarUrl,
                  size: 120,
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
                        style: hnStyle(23, weight: FontWeight.w700, color: Colors.black),
                      ),
                      VerificationPill(verified: user.isVerified),
                      const SizedBox(height: 4),
                      HnRating(
                        rating: user.rating,
                        count: user.reviewCount,
                        size: 13.5,
                      ),
                      Text(user.professionTitle, style: hnStyle(14)),
                      Row(
                        children: [
                          const Icon(Icons.location_on_outlined, size: 17),
                          const SizedBox(width: 2),
                          Flexible(
                            child: Text(
                              user.displayLocation,
                              overflow: TextOverflow.ellipsis,
                              style: hnStyle(13),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerRight,
              child: HnOutlineButton(
                label: 'Edit Profile',
                icon: Icons.edit,
                height: 42,
                fontSize: 14,
                onTap: () => _push(
                  context,
                  const BecomeProfessionalScreen(editMode: true),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: HnStatTile(
                    icon: Icons.work,
                    value: '${user.jobsCompleted}',
                    label: 'Completed Jobs',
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
                const SizedBox(width: 8),
                Expanded(
                  child: HnStatTile(
                    icon: Icons.calendar_month,
                    value: user.experience ?? '-',
                    label: 'Experience',
                    mint: true,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: HnStatTile(
                    icon: Icons.location_on,
                    value: user.city.isEmpty ? '-' : user.city,
                    label: 'Location',
                    mint: true,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            HnCard(
              onTap: () => _push(
                context,
                const BecomeProfessionalScreen(editMode: true),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.handyman, color: AppColors.authGreen, size: 30),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'About Me',
                          style: hnStyle(18, weight: FontWeight.w700, color: Colors.black),
                        ),
                        Text(
                          about.isEmpty ? 'Tap to write about your work.' : about,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: hnStyle(13.5, color: Colors.black87),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right),
                ],
              ),
            ),
            const SizedBox(height: 12),
            HnCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  HnSectionHeader(
                    icon: Icons.build,
                    title: 'My Services',
                    actionText: 'Edit',
                    onAction: () => _push(
                      context,
                      const BecomeProfessionalScreen(editMode: true),
                    ),
                  ),
                  const SizedBox(height: 10),
                  if (user.services.isEmpty)
                    Text('No services added yet', style: hnStyle(13.5, color: Colors.black54))
                  else
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final s in user.services)
                          ServiceChip(
                            label: s,
                            icon: ServiceCategories.iconFor(user.skill),
                          ),
                      ],
                    ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            HnMenuGroup(
              children: [
                HnMenuTile(
                  icon: Icons.check_circle,
                  title: 'Verification Status',
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      VerificationPill(verified: user.isVerified),
                      const Icon(Icons.chevron_right),
                    ],
                  ),
                  onTap: () => showHnMessage(
                    context,
                    user.isVerified
                        ? 'Your profile is verified'
                        : 'Our team will verify your profile soon',
                  ),
                ),
                HnMenuTile(
                  icon: Icons.access_time,
                  title: 'My Availability',
                  subtitle: user.availability,
                  onTap: () => showAvailabilityDialog(context, user),
                ),
                HnMenuTile(
                  icon: Icons.photo_library_outlined,
                  title: 'Portfolio Gallery',
                  subtitle: '${user.portfolio.length} photos',
                  onTap: () => showComingSoon(context, 'Portfolio upload'),
                ),
                HnMenuTile(
                  icon: Icons.star,
                  title: 'Customer Reviews',
                  subtitle: '${user.reviewCount} reviews',
                  onTap: () => _push(
                    context,
                    WorkerReviewsScreen(worker: user, isOwn: true),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            HnMintCard(
              child: Row(
                children: [
                  const Icon(Icons.headset_mic, color: AppColors.authGreen, size: 34),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Need Help?',
                          style: hnStyle(16, weight: FontWeight.w600, color: Colors.black),
                        ),
                        Text(
                          'Contact our support team anytime.',
                          style: hnStyle(12.5, color: Colors.black87),
                        ),
                      ],
                    ),
                  ),
                  HnOutlineButton(
                    label: 'Help Centre',
                    height: 40,
                    fontSize: 13.5,
                    onTap: () => showHelpCentre(context),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            LogoutButton(onTap: () => confirmLogOut(context)),
          ],
        ),
      ),
    );
  }
}
