import 'package:hire_near_fyp/core/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:hire_near_fyp/features/auth/presentation/viewmodels/auth_view_model.dart';
import 'package:hire_near_fyp/features/auth/presentation/screens/login_screen.dart';
import 'package:hire_near_fyp/features/become_worker/presentation/screens/become_worker_screen.dart';
import 'package:hire_near_fyp/features/profile/presentation/widgets/menu_item_tile.dart';
import 'package:hire_near_fyp/features/profile/presentation/widgets/menu_section.dart';
import 'package:hire_near_fyp/features/profile/presentation/widgets/profile_hero_card.dart';
import 'package:hire_near_fyp/features/profile/presentation/viewmodels/profile_view_model.dart';
import 'package:hire_near_fyp/features/profile/presentation/widgets/worker_banner.dart';
import 'package:provider/provider.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  // dark mode toggle state
  bool isDarkMode = true;

  @override
  void initState() {
    super.initState();

    Future.microtask(() {
      context.read<ProfileViewModel>().loadProfile();
    });
  }

  // dummy user data

  @override
  Widget build(BuildContext context) {
    final profileProvider = context.watch<ProfileViewModel>();
    final user = profileProvider.user;

    if (user == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Profile",
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 16),

              ProfileHeroCard(onEditTap: () {}, user: user),
              const SizedBox(height: 16),

              WorkerBanner(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => BecomeWorkerScreen(),
                    ),
                  );
                },
              ),
              const SizedBox(height: 24),

              MenuSection(
                items: [
                  MenuItemTile(
                    icon: Icons.person_outline,
                    label: 'Persnal Information',
                    onTap: () {},
                  ),
                  MenuItemTile(
                    icon: Icons.location_on_outlined,
                    label: 'My Addresses',
                    onTap: () {},
                  ),
                  MenuItemTile(
                    icon: Icons.credit_card_outlined,
                    label: 'Payment Methods',
                    onTap: () {},
                  ),
                  MenuItemTile(
                    icon: Icons.lock_outline,
                    label: 'Privacy & Security',
                    onTap: () {},
                  ),
                ],
                title: 'Account',
              ),
              // MenuSection(items: , title: title),
              const SizedBox(height: 16),

              MenuSection(
                title: 'preferences',
                items: [
                  MenuItemTile(
                    icon: Icons.dark_mode_outlined,
                    label: 'Dark Mode',
                    onTap: () {},

                    trailing: Switch(
                      value: isDarkMode,
                      onChanged: (val) => setState(() => isDarkMode = val),

                      activeColor: AppColors.primaryDeep,
                    ),
                  ),
                  MenuItemTile(
                    icon: Icons.notifications_outlined,
                    label: 'Notifications',
                    onTap: () {},
                  ),
                  MenuItemTile(
                    icon: Icons.language,
                    label: 'Language',
                    onTap: () {},
                    trailing: Text(
                      'English',
                      style: TextStyle(color: Colors.grey),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              MenuSection(
                title: 'Support',
                items: [
                  MenuItemTile(
                    icon: Icons.help_outline,
                    label: 'Help & Support',
                    onTap: () {},
                  ),
                  MenuItemTile(
                    icon: Icons.info_outline,
                    label: 'About HireNear',
                    onTap: () {},
                  ),
                  // ✅ New
                  MenuItemTile(
                    icon: Icons.logout,
                    label: 'Logout',
                    isDanger: true,
                    onTap: () {
                      // Step 1 — logout from AuthViewModel
                      context.read<AuthViewModel>().logout();

                      // Step 2 — go to LoginScreen
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(builder: (context) => LoginScreen()),
                        (route) => false,
                      );
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ), // empty for now
    );
  }
}
