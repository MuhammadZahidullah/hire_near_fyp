import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hire_near_fyp/core/constants/service_categories.dart';
import 'package:hire_near_fyp/core/constants/worker_options.dart';
import 'package:hire_near_fyp/core/theme/app_colors.dart';
import 'package:hire_near_fyp/core/theme/hn_text.dart';
import 'package:hire_near_fyp/core/widgets/hn_avatar.dart';
import 'package:hire_near_fyp/core/widgets/hn_background.dart';
import 'package:hire_near_fyp/core/widgets/hn_logo.dart';
import 'package:hire_near_fyp/core/widgets/hn_widgets.dart';
import 'package:hire_near_fyp/features/home/presentation/screens/all_categories_screen.dart';
import 'package:hire_near_fyp/features/home/presentation/screens/main_screen.dart';
import 'package:hire_near_fyp/features/home/presentation/screens/worker_list_screen.dart';
import 'package:hire_near_fyp/features/home/presentation/viewmodels/worker_directory_view_model.dart';
import 'package:hire_near_fyp/features/home/presentation/widgets/worker_cards.dart';
import 'package:hire_near_fyp/features/notifications/presentation/widgets/notification_bell.dart';
import 'package:hire_near_fyp/features/profile/presentation/viewmodels/profile_view_model.dart';
import 'package:provider/provider.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final directory = context.watch<WorkerDirectoryViewModel>();
    final nearby = directory.nearby.take(10).toList();
    final popular = directory.popular;

    return HnBackground(
      color: AppColors.pageBg,
      child: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.only(bottom: 24),
          children: [
            const _TopBar(),
            const SizedBox(height: 8),
            const _HeroCarousel(),
            const SizedBox(height: 14),
            const _SearchRow(),
            const SizedBox(height: 18),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: HnSectionHeader(
                title: 'Popular Categories',
                actionText: 'See All',
                onAction: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const AllCategoriesScreen(),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            const _CategoryRow(),
            const SizedBox(height: 18),
            const _PromoBanner(),
            const SizedBox(height: 20),
            if (popular.isNotEmpty) ...[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: HnSectionHeader(
                  title: 'Popular Professionals',
                  actionText: 'See All',
                  onAction: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const WorkerListScreen(
                        title: 'Popular Professionals',
                        initialSort: WorkerSort.popular,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 262,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 4,
                  ),
                  itemCount: popular.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 12),
                  itemBuilder: (_, i) => WorkerGridCard(worker: popular[i]),
                ),
              ),
              const SizedBox(height: 20),
            ],
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: HnSectionHeader(
                title: 'Nearby Professionals',
                actionText: 'See All',
                onAction: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const WorkerListScreen(
                      title: 'Nearby Professionals',
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            if (!directory.loaded)
              const Padding(
                padding: EdgeInsets.all(30),
                child: Center(
                  child: CircularProgressIndicator(color: AppColors.authGreen),
                ),
              )
            else if (nearby.isEmpty)
              const HnEmptyState(
                icon: Icons.engineering_outlined,
                title: 'No professionals yet',
                message:
                    'Workers who sign up on HireNear will show up here.',
              )
            else
              SizedBox(
                height: 262,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 4,
                  ),
                  itemCount: nearby.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 12),
                  itemBuilder: (_, i) => WorkerGridCard(worker: nearby[i]),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar();

  Future<void> _pickCity(BuildContext context) async {
    final directory = context.read<WorkerDirectoryViewModel>();
    final city = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      backgroundColor: Colors.white,
      builder: (ctx) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
              child: Text(
                'Choose your city',
                style: hnStyle(18, weight: FontWeight.w700, color: Colors.black),
              ),
            ),
            for (final c in WorkerOptions.cities)
              ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 24),
                leading: const Icon(
                  Icons.location_on_outlined,
                  color: AppColors.authGreen,
                ),
                title: Text(c, style: hnStyle(15)),
                trailing: c == directory.selectedCity
                    ? const Icon(Icons.check_circle, color: AppColors.authGreen)
                    : null,
                onTap: () => Navigator.pop(ctx, c),
              ),
          ],
        ),
      ),
    );
    if (city != null) directory.selectCity(city);
  }

  @override
  Widget build(BuildContext context) {
    final city = context.watch<WorkerDirectoryViewModel>().selectedCity;
    final user = context.watch<ProfileViewModel>().user;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Row(
        children: [
          Expanded(
            child: InkWell(
              onTap: () => _pickCity(context),
              borderRadius: BorderRadius.circular(12),
              child: Row(
                children: [
                  const Icon(
                    Icons.location_on,
                    color: AppColors.authGreen,
                    size: 28,
                  ),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                city,
                                overflow: TextOverflow.ellipsis,
                                style: hnStyle(
                                  14.5,
                                  weight: FontWeight.w600,
                                  color: Colors.black,
                                ),
                              ),
                            ),
                            const Icon(Icons.keyboard_arrow_down, size: 20),
                          ],
                        ),
                        Text(
                          'Near You',
                          style: hnStyle(12, color: Colors.black54),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const HnWordmark(scale: 0.78),
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                const NotificationBell(size: 38),
                const SizedBox(width: 6),
                GestureDetector(
                  onTap: () => MainScreen.goToTab(context, 3),
                  child: HnAvatar(
                    name: user?.name ?? '',
                    imageUrl: user?.avatarUrl,
                    size: 40,
                    showBorder: true,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Slide {
  final String line1;
  final String line2;
  final String subtitle;
  const _Slide(this.line1, this.line2, this.subtitle);
}

class _HeroCarousel extends StatefulWidget {
  const _HeroCarousel();

  @override
  State<_HeroCarousel> createState() => _HeroCarouselState();
}

class _HeroCarouselState extends State<_HeroCarousel> {
  static const _slides = [
    _Slide('Trusted Professionals', 'Your Service', 'Any Service. Anytime. Anywhere.'),
    _Slide('Book Verified Workers', 'in Minutes', 'Pick a day and time that suits you.'),
    _Slide('Chat, Track & Pay', 'With Ease', 'Follow your job from booking to done.'),
  ];

  final _controller = PageController();
  Timer? _timer;
  int _page = 0;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (!_controller.hasClients) return;
      final next = (_page + 1) % _slides.length;
      _controller.animateToPage(
        next,
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeInOut,
      );
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: 210,
          child: PageView.builder(
            controller: _controller,
            itemCount: _slides.length,
            onPageChanged: (i) => setState(() => _page = i),
            itemBuilder: (_, i) => _slide(_slides[i], i),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < _slides.length; i++)
              AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                margin: const EdgeInsets.symmetric(horizontal: 3),
                width: i == _page ? 20 : 8,
                height: 8,
                decoration: BoxDecoration(
                  color: i == _page
                      ? AppColors.authGreen
                      : AppColors.authGreenBorder,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _slide(_Slide s, int index) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          colors: [AppColors.authGreenMint, Colors.white],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: hnShadow(0.05),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -30,
            bottom: 0,
            top: 6,
            width: 230,
            child: Image.asset(
              'assets/images/welcome_hero.png',
              fit: BoxFit.cover,
              alignment: index == 1 ? Alignment.centerRight : Alignment.centerLeft,
            ),
          ),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.authGreenMint,
                    AppColors.authGreenMint.withValues(alpha: 0.85),
                    AppColors.authGreenMint.withValues(alpha: 0),
                  ],
                  stops: const [0, 0.45, 0.7],
                ),
              ),
            ),
          ),
          Positioned(
            top: 10,
            right: 10,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.95),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                children: [
                  const Icon(Icons.verified_user, color: AppColors.authGreen),
                  Text(
                    'Verified\nWorkers',
                    textAlign: TextAlign.center,
                    style: hnStyle(10.5, weight: FontWeight.w600, height: 1.1),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 18, 120, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  s.line1,
                  style: hnStyle(
                    20,
                    weight: FontWeight.w700,
                    color: AppColors.authNavy,
                    height: 1.15,
                  ),
                ),
                RichText(
                  text: TextSpan(
                    style: hnStyle(
                      20,
                      weight: FontWeight.w700,
                      color: AppColors.authNavy,
                      height: 1.15,
                    ),
                    children: [
                      if (index == 0) const TextSpan(text: 'at '),
                      TextSpan(
                        text: s.line2,
                        style: const TextStyle(color: AppColors.authGreen),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                Text(s.subtitle, style: hnStyle(12.5, color: Colors.black87)),
                const Spacer(),
                SizedBox(
                  height: 40,
                  child: HnPrimaryButton(
                    label: 'Explore Services',
                    trailingArrow: true,
                    height: 40,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const AllCategoriesScreen(),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SearchRow extends StatelessWidget {
  const _SearchRow();

  void _open(BuildContext context, {bool showSort = false}) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => WorkerListScreen(
          title: 'Search',
          autofocusSearch: !showSort,
          openSortOnStart: showSort,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () => _open(context),
              child: Container(
                height: 54,
                padding: const EdgeInsets.symmetric(horizontal: 18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(color: AppColors.authFieldBorder),
                  boxShadow: hnShadow(0.04),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.search, size: 26, color: Colors.black87),
                    const SizedBox(width: 12),
                    Text(
                      'Search for services...',
                      style: hnStyle(15, color: Colors.black45),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Material(
            color: AppColors.authGreenMint,
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: () => _open(context, showSort: true),
              child: const SizedBox(
                width: 54,
                height: 54,
                child: Icon(Icons.tune, color: AppColors.authGreenDark),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryRow extends StatelessWidget {
  const _CategoryRow();

  @override
  Widget build(BuildContext context) {
    final tiles = ServiceCategories.home;
    return SizedBox(
      height: 96,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          for (final c in tiles)
            CategoryTile(
              icon: c.icon,
              label: c.name,
              background: c.background,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      WorkerListScreen(title: c.name, skill: c.skill),
                ),
              ),
            ),
          CategoryTile(
            icon: Icons.grid_view_rounded,
            label: 'More',
            background: AppColors.catGrey,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AllCategoriesScreen()),
            ),
          ),
        ],
      ),
    );
  }
}

/// Coloured square with an icon and a label.
class CategoryTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color background;
  final VoidCallback onTap;
  final double width;

  const CategoryTile({
    super.key,
    required this.icon,
    required this.label,
    required this.background,
    required this.onTap,
    this.width = 84,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 10),
      child: Material(
        color: background,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: SizedBox(
            width: width,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 34, color: Colors.black87),
                const SizedBox(height: 6),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: hnStyle(12.5, weight: FontWeight.w500),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PromoBanner extends StatelessWidget {
  const _PromoBanner();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Material(
        color: AppColors.promoDark,
        borderRadius: BorderRadius.circular(22),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () {
            Clipboard.setData(const ClipboardData(text: 'HN20'));
            showHnMessage(context, 'Code HN20 copied');
          },
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
            child: Row(
              children: [
                const Icon(
                  Icons.card_giftcard,
                  size: 58,
                  color: AppColors.promoYellow,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      RichText(
                        text: TextSpan(
                          style: hnStyle(
                            22,
                            weight: FontWeight.w800,
                            color: Colors.white,
                          ),
                          children: const [
                            TextSpan(text: 'Get '),
                            TextSpan(
                              text: '20% OFF',
                              style: TextStyle(color: AppColors.promoYellow),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        'on Your First Booking',
                        style: hnStyle(13.5, color: Colors.white),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.fromLTRB(10, 6, 6, 6),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.white70, width: 1.2),
                  ),
                  child: Row(
                    children: [
                      Column(
                        children: [
                          Text(
                            'Use Code:',
                            style: hnStyle(10.5, color: Colors.white),
                          ),
                          Text(
                            'HN20',
                            style: hnStyle(
                              15,
                              weight: FontWeight.w800,
                              color: AppColors.promoYellow,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(width: 6),
                      const CircleAvatar(
                        radius: 14,
                        backgroundColor: Colors.white,
                        child: Icon(
                          Icons.arrow_forward,
                          size: 16,
                          color: Colors.black,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
