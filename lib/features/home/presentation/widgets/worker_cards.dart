import 'package:flutter/material.dart';
import 'package:hire_near_fyp/core/theme/app_colors.dart';
import 'package:hire_near_fyp/core/theme/hn_text.dart';
import 'package:hire_near_fyp/core/utils/formatters.dart';
import 'package:hire_near_fyp/core/widgets/hn_avatar.dart';
import 'package:hire_near_fyp/core/widgets/hn_widgets.dart';
import 'package:hire_near_fyp/features/auth/domain/entities/user_entity.dart';
import 'package:hire_near_fyp/features/home/presentation/screens/worker_profile_screen.dart';
import 'package:hire_near_fyp/features/profile/presentation/viewmodels/profile_view_model.dart';
import 'package:provider/provider.dart';

void openWorkerProfile(BuildContext context, UserEntity worker) {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => WorkerProfileScreen(workerId: worker.id, initial: worker),
    ),
  );
}

/// Heart button that saves a worker to favourites.
class FavoriteButton extends StatelessWidget {
  final String workerId;
  final double size;
  const FavoriteButton({super.key, required this.workerId, this.size = 34});

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<ProfileViewModel>();
    final fav = profile.isFavorite(workerId);
    return HnCircleButton(
      icon: fav ? Icons.favorite : Icons.favorite_border,
      iconColor: fav ? AppColors.statusRedFg : Colors.black87,
      size: size,
      onTap: () => profile.toggleFavorite(workerId),
    );
  }
}

/// Small green "Verified" label.
class VerifiedTag extends StatelessWidget {
  const VerifiedTag({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.authGreenMint,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.authGreenBorder),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.verified, size: 14, color: AppColors.authGreen),
          const SizedBox(width: 3),
          Text(
            'Verified',
            style: hnStyle(
              11,
              weight: FontWeight.w600,
              color: AppColors.authGreenDark,
            ),
          ),
        ],
      ),
    );
  }
}

/// Tall card used in the "Nearby Professionals" row.
class WorkerGridCard extends StatelessWidget {
  final UserEntity worker;
  final double width;

  const WorkerGridCard({super.key, required this.worker, this.width = 168});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: HnCard(
        padding: EdgeInsets.zero,
        onTap: () => openWorkerProfile(context, worker),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                Container(
                  height: 118,
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(18),
                    ),
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0xFFF1F7F3), AppColors.authGreenMint],
                    ),
                  ),
                  alignment: Alignment.center,
                  child: HnAvatar(
                    name: worker.name,
                    imageUrl: worker.avatarUrl,
                    size: 86,
                  ),
                ),
                Positioned(
                  top: 8,
                  right: 8,
                  child: FavoriteButton(workerId: worker.id, size: 32),
                ),
                if (worker.isVerified)
                  const Positioned(right: 8, bottom: 8, child: VerifiedTag()),
                if (worker.isOnline)
                  Positioned(
                    left: 10,
                    top: 10,
                    child: Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: AppColors.authGreenLight,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                    ),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    worker.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: hnStyle(
                      15,
                      weight: FontWeight.w600,
                      color: Colors.black,
                    ),
                  ),
                  HnRating(
                    rating: worker.rating,
                    count: worker.reviewCount,
                    size: 12.5,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    worker.skill ?? 'Professional',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: hnStyle(13, color: Colors.black54),
                  ),
                  const SizedBox(height: 4),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      '${Fmt.pkr(worker.priceOrZero)}${worker.priceUnit}',
                      maxLines: 1,
                      style: hnStyle(
                        14.5,
                        weight: FontWeight.w700,
                        color: Colors.black,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Wide row used in worker lists.
class WorkerListTile extends StatelessWidget {
  final UserEntity worker;
  const WorkerListTile({super.key, required this.worker});

  @override
  Widget build(BuildContext context) {
    return HnCard(
      margin: const EdgeInsets.only(bottom: 12),
      onTap: () => openWorkerProfile(context, worker),
      child: Row(
        children: [
          HnAvatar(
            name: worker.name,
            imageUrl: worker.avatarUrl,
            size: 70,
            showVerified: worker.isVerified,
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
                        worker.name,
                        overflow: TextOverflow.ellipsis,
                        style: hnStyle(
                          16,
                          weight: FontWeight.w600,
                          color: Colors.black,
                        ),
                      ),
                    ),
                    if (worker.isVerified) ...[
                      const SizedBox(width: 4),
                      const HnVerifiedIcon(size: 18),
                    ],
                  ],
                ),
                Text(
                  worker.skill ?? 'Professional',
                  style: hnStyle(13, color: Colors.black54),
                ),
                const SizedBox(height: 2),
                HnRating(
                  rating: worker.rating,
                  count: worker.reviewCount,
                  size: 12.5,
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      size: 15,
                      color: Colors.black54,
                    ),
                    const SizedBox(width: 2),
                    Flexible(
                      child: Text(
                        worker.displayLocation,
                        overflow: TextOverflow.ellipsis,
                        style: hnStyle(12.5, color: Colors.black54),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              FavoriteButton(workerId: worker.id, size: 32),
              const SizedBox(height: 12),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 96),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    Fmt.pkr(worker.priceOrZero),
                    maxLines: 1,
                    style: hnStyle(14, weight: FontWeight.w700, color: Colors.black),
                  ),
                ),
              ),
              Text(
                worker.priceType == 'fixed' ? 'fixed' : 'per hour',
                style: hnStyle(11.5, color: Colors.black54),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
