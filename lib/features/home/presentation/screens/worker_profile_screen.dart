import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hire_near_fyp/core/constants/service_categories.dart';
import 'package:hire_near_fyp/core/theme/app_colors.dart';
import 'package:hire_near_fyp/core/theme/hn_text.dart';
import 'package:hire_near_fyp/core/utils/formatters.dart';
import 'package:hire_near_fyp/core/widgets/hn_avatar.dart';
import 'package:hire_near_fyp/core/widgets/hn_widgets.dart';
import 'package:hire_near_fyp/features/auth/domain/entities/user_entity.dart';
import 'package:hire_near_fyp/features/booking/presentation/screens/booking_details_screen.dart';
import 'package:hire_near_fyp/features/chat/domain/entities/chat_entity.dart';
import 'package:hire_near_fyp/features/chat/presentation/chat_navigation.dart';
import 'package:hire_near_fyp/features/home/presentation/viewmodels/worker_directory_view_model.dart';
import 'package:hire_near_fyp/features/profile/presentation/viewmodels/profile_view_model.dart';
import 'package:hire_near_fyp/features/review/domain/entities/review_entity.dart';
import 'package:hire_near_fyp/features/review/presentation/screens/worker_reviews_screen.dart';
import 'package:hire_near_fyp/features/review/presentation/viewmodels/review_view_model.dart';
import 'package:hire_near_fyp/features/review/presentation/widgets/review_widgets.dart';
import 'package:provider/provider.dart';

/// A worker's public profile, as customers see it.
class WorkerProfileScreen extends StatelessWidget {
  final String workerId;
  final UserEntity? initial;

  const WorkerProfileScreen({super.key, required this.workerId, this.initial});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<UserEntity?>(
      stream: context.read<WorkerDirectoryViewModel>().watchWorker(workerId),
      initialData: initial,
      builder: (context, snap) {
        final worker = snap.data;
        if (worker == null) {
          return Scaffold(
            appBar: AppBar(backgroundColor: Colors.white, elevation: 0),
            body: snap.connectionState == ConnectionState.waiting
                ? const Center(
                    child: CircularProgressIndicator(color: AppColors.authGreen),
                  )
                : const HnEmptyState(
                    icon: Icons.person_off_outlined,
                    title: 'Profile not found',
                  ),
          );
        }
        return _WorkerProfileView(worker: worker);
      },
    );
  }
}

class _WorkerProfileView extends StatefulWidget {
  final UserEntity worker;
  const _WorkerProfileView({required this.worker});

  @override
  State<_WorkerProfileView> createState() => _WorkerProfileViewState();
}

class _WorkerProfileViewState extends State<_WorkerProfileView> {
  bool _aboutExpanded = false;

  UserEntity get w => widget.worker;

  void _share() {
    Clipboard.setData(
      ClipboardData(
        text:
            '${w.name} - ${w.professionTitle} on HireNear. '
            'Rated ${w.rating.toStringAsFixed(1)} by ${w.reviewCount} customers.',
      ),
    );
    showHnMessage(context, 'Profile details copied to share');
  }

  @override
  Widget build(BuildContext context) {
    final me = context.watch<ProfileViewModel>().user;
    final isMe = me?.id == w.id;
    final about = (w.description ?? '').trim().isEmpty
        ? '${w.professionTitle} offering quality ${w.skill?.toLowerCase() ?? 'home'} '
              'services in ${w.displayLocation}.'
        : w.description!.trim();

    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                ProfileCover(
                  worker: w,
                  actions: [
                    HnCircleButton(
                      icon: Icons.chat_bubble_outline,
                      size: 44,
                      onTap: isMe
                          ? null
                          : () => openChatWith(
                              context,
                              ChatPerson(
                                id: w.id,
                                name: w.name,
                                avatarUrl: w.avatarUrl,
                                phone: w.phone,
                              ),
                            ),
                    ),
                    const SizedBox(width: 10),
                    _HeartButton(workerId: w.id),
                    const SizedBox(width: 10),
                    HnCircleButton(
                      icon: Icons.share_outlined,
                      size: 44,
                      onTap: _share,
                    ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: _Badge(
                              icon: Icons.verified_user,
                              text: w.isVerified
                                  ? 'Verified\nProfessional'
                                  : 'New\nProfessional',
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _Badge(
                              icon: Icons.work,
                              text:
                                  '${w.experience ?? 'New'}\nExperience',
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _Badge(
                              icon: Icons.bolt,
                              text: w.isOnline
                                  ? 'Online\nnow'
                                  : '${w.jobsCompleted} Jobs\nCompleted',
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      Text(
                        'About Me',
                        style: hnStyle(
                          18,
                          weight: FontWeight.w700,
                          color: Colors.black,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        about,
                        maxLines: _aboutExpanded ? null : 3,
                        overflow: _aboutExpanded ? null : TextOverflow.ellipsis,
                        style: hnStyle(14, color: Colors.black87, height: 1.45),
                      ),
                      if (about.length > 120)
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton.icon(
                            onPressed: () => setState(
                              () => _aboutExpanded = !_aboutExpanded,
                            ),
                            iconAlignment: IconAlignment.end,
                            icon: Icon(
                              _aboutExpanded
                                  ? Icons.keyboard_arrow_up
                                  : Icons.keyboard_arrow_down,
                              color: AppColors.authGreen,
                            ),
                            label: Text(
                              _aboutExpanded ? 'Read Less' : 'Read More',
                              style: hnStyle(
                                13.5,
                                weight: FontWeight.w600,
                                color: AppColors.authGreen,
                              ),
                            ),
                          ),
                        ),
                      const SizedBox(height: 14),
                      const HnSectionHeader(title: 'Skills & Services'),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final s in (w.services.isEmpty
                              ? [w.skill ?? 'General Work']
                              : w.services))
                            ServiceChip(
                              label: s,
                              icon: ServiceCategories.iconFor(w.skill),
                            ),
                        ],
                      ),
                      if (w.portfolio.isNotEmpty) ...[
                        const SizedBox(height: 18),
                        const HnSectionHeader(title: 'My Portfolio'),
                        const SizedBox(height: 10),
                        PortfolioStrip(urls: w.portfolio),
                      ],
                      const SizedBox(height: 18),
                      _ReviewsPreview(worker: w),
                      const SizedBox(height: 16),
                      HnMintCard(
                        child: Row(
                          children: [
                            const Icon(
                              Icons.calendar_month,
                              color: AppColors.authGreen,
                              size: 36,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Availability',
                                    style: hnStyle(
                                      16,
                                      weight: FontWeight.w600,
                                      color: Colors.black,
                                    ),
                                  ),
                                  Text(
                                    w.availability,
                                    style: hnStyle(13, color: Colors.black87),
                                  ),
                                ],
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
          ),
          _BookBar(worker: w, disabled: isMe),
        ],
      ),
    );
  }
}

class _HeartButton extends StatelessWidget {
  final String workerId;
  const _HeartButton({required this.workerId});

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<ProfileViewModel>();
    final fav = profile.isFavorite(workerId);
    return HnCircleButton(
      icon: fav ? Icons.favorite : Icons.favorite_border,
      iconColor: fav ? AppColors.statusRedFg : Colors.black87,
      size: 44,
      onTap: () => profile.toggleFavorite(workerId),
    );
  }
}

/// Green header with a faded service icon, the worker's photo, name,
/// title, rating and area. Used on worker profile screens.
class ProfileCover extends StatelessWidget {
  final UserEntity worker;
  final List<Widget> actions;
  final bool showBack;

  const ProfileCover({
    super.key,
    required this.worker,
    this.actions = const [],
    this.showBack = true,
  });

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return SizedBox(
      height: top + 300,
      child: Stack(
        children: [
          Container(
            height: top + 190,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [AppColors.authGreenDark, AppColors.authGreenLight],
              ),
            ),
            child: Stack(
              children: [
                Positioned(
                  right: -20,
                  bottom: -30,
                  child: Icon(
                    ServiceCategories.iconFor(worker.skill),
                    size: 220,
                    color: Colors.white.withValues(alpha: 0.12),
                  ),
                ),
                Positioned(
                  left: 40,
                  top: top + 50,
                  child: Icon(
                    Icons.home_repair_service,
                    size: 70,
                    color: Colors.white.withValues(alpha: 0.08),
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            top: top + 150,
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
              ),
            ),
          ),
          Positioned(
            top: top + 8,
            left: 16,
            right: 16,
            child: Row(
              children: [
                if (showBack)
                  HnCircleButton(
                    icon: Icons.arrow_back_ios_new,
                    size: 44,
                    onTap: () => Navigator.pop(context),
                  ),
                const Spacer(),
                ...actions,
              ],
            ),
          ),
          Positioned(
            top: top + 110,
            left: 16,
            child: HnAvatar(
              name: worker.name,
              imageUrl: worker.avatarUrl,
              size: 132,
              showBorder: true,
              showVerified: worker.isVerified,
            ),
          ),
          Positioned(
            top: top + 172,
            left: 160,
            right: 12,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        worker.name,
                        overflow: TextOverflow.ellipsis,
                        style: hnStyle(
                          23,
                          weight: FontWeight.w700,
                          color: Colors.black,
                        ),
                      ),
                    ),
                    if (worker.isVerified) ...[
                      const SizedBox(width: 6),
                      const HnVerifiedIcon(size: 24),
                    ],
                  ],
                ),
                Text(
                  worker.professionTitle,
                  style: hnStyle(15, color: Colors.black87),
                ),
                const SizedBox(height: 4),
                HnRating(
                  rating: worker.rating,
                  count: worker.reviewCount,
                  size: 13.5,
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    const Icon(Icons.location_on_outlined, size: 17),
                    const SizedBox(width: 2),
                    Flexible(
                      child: Text(
                        worker.displayLocation,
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
    );
  }
}

class _Badge extends StatelessWidget {
  final IconData icon;
  final String text;
  const _Badge({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.authGreenMint,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.authGreenBorder),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.authGreen, size: 26),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              text,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: hnStyle(11.5, weight: FontWeight.w500, height: 1.2),
            ),
          ),
        ],
      ),
    );
  }
}

/// Rounded chip with a service name.
class ServiceChip extends StatelessWidget {
  final String label;
  final IconData icon;
  const ServiceChip({super.key, required this.label, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
      decoration: BoxDecoration(
        color: AppColors.authSurface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.authFieldBorder),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: Colors.black87),
          const SizedBox(width: 6),
          Text(label, style: hnStyle(13.5)),
        ],
      ),
    );
  }
}

/// Row of portfolio photos.
class PortfolioStrip extends StatelessWidget {
  final List<String> urls;
  const PortfolioStrip({super.key, required this.urls});

  @override
  Widget build(BuildContext context) {
    final shown = urls.take(4).toList();
    return Row(
      children: [
        for (var i = 0; i < shown.length; i++) ...[
          if (i > 0) const SizedBox(width: 8),
          Expanded(
            child: AspectRatio(
              aspectRatio: 1.3,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.network(
                      shown[i],
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) =>
                          Container(color: AppColors.authGreenMint),
                    ),
                    if (i == 3 && urls.length > 4)
                      Container(
                        color: Colors.black45,
                        alignment: Alignment.center,
                        child: Text(
                          '+${urls.length - 4}',
                          style: hnStyle(
                            20,
                            weight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _ReviewsPreview extends StatelessWidget {
  final UserEntity worker;
  const _ReviewsPreview({required this.worker});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<ReviewEntity>>(
      stream: context.read<ReviewViewModel>().reviewsFor(worker.id),
      builder: (context, snap) {
        final reviews = snap.data ?? const [];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            HnSectionHeader(
              title: 'Customer Reviews',
              actionText: reviews.isEmpty ? null : 'See All',
              onAction: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => WorkerReviewsScreen(worker: worker),
                ),
              ),
            ),
            const SizedBox(height: 10),
            if (reviews.isEmpty)
              HnCard(
                child: Row(
                  children: [
                    const Icon(Icons.rate_review_outlined, color: Colors.black45),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'No reviews yet. Be the first to book ${worker.name.split(' ').first}!',
                        style: hnStyle(13.5, color: Colors.black54),
                      ),
                    ),
                  ],
                ),
              )
            else
              ReviewTile(review: reviews.first),
          ],
        );
      },
    );
  }
}

class _BookBar extends StatelessWidget {
  final UserEntity worker;
  final bool disabled;
  const _BookBar({required this.worker, required this.disabled});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        20,
        14,
        16,
        14 + MediaQuery.paddingOf(context).bottom,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
        boxShadow: hnShadow(0.08),
      ),
      child: Row(
        children: [
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${Fmt.pkr(worker.priceOrZero)}${worker.priceUnit}',
                style: hnStyle(22, weight: FontWeight.w800, color: Colors.black),
              ),
              Text('Starting from', style: hnStyle(13, color: Colors.black54)),
            ],
          ),
          const SizedBox(width: 14),
          Expanded(
            child: HnPrimaryButton(
              label: 'Book Now',
              icon: Icons.calendar_month,
              trailingArrow: true,
              onTap: disabled
                  ? null
                  : () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => BookingDetailsScreen(worker: worker),
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
