import 'package:flutter/material.dart';
import 'package:hire_near_fyp/core/theme/app_colors.dart';
import 'package:hire_near_fyp/core/theme/hn_text.dart';
import 'package:hire_near_fyp/core/widgets/hn_avatar.dart';
import 'package:hire_near_fyp/core/widgets/hn_background.dart';
import 'package:hire_near_fyp/core/widgets/hn_logo.dart';
import 'package:hire_near_fyp/core/widgets/hn_widgets.dart';
import 'package:hire_near_fyp/features/auth/domain/entities/user_entity.dart';
import 'package:hire_near_fyp/features/review/domain/entities/review_entity.dart';
import 'package:hire_near_fyp/features/review/presentation/viewmodels/review_view_model.dart';
import 'package:hire_near_fyp/features/review/presentation/widgets/review_widgets.dart';
import 'package:provider/provider.dart';

/// Ratings & Reviews for one worker. [isOwn] shows the worker's own
/// "What customers say about you" version.
class WorkerReviewsScreen extends StatelessWidget {
  final UserEntity worker;
  final bool isOwn;
  final bool showBack;

  const WorkerReviewsScreen({
    super.key,
    required this.worker,
    this.isOwn = false,
    this.showBack = true,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: HnBackground(
        child: SafeArea(
          child: StreamBuilder<List<ReviewEntity>>(
            stream: context.read<ReviewViewModel>().reviewsFor(worker.id),
            builder: (context, snap) {
              final reviews = snap.data ?? const [];
              final summary = ReviewSummary.from(reviews);
              return ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                children: [
                  Row(
                    children: [
                      if (showBack)
                        HnCircleButton(
                          icon: Icons.arrow_back_ios_new,
                          size: 44,
                          onTap: () => Navigator.pop(context),
                        )
                      else
                        const SizedBox(width: 44),
                      Expanded(
                        child: Center(
                          child: isOwn
                              ? const HnWordmark(
                                  tagline: 'Work • Earn • Grow',
                                  scale: 0.85,
                                )
                              : Text(
                                  'Ratings & Reviews',
                                  style: hnStyle(
                                    21,
                                    weight: FontWeight.w700,
                                    color: Colors.black,
                                  ),
                                ),
                        ),
                      ),
                      const SizedBox(width: 44),
                    ],
                  ),
                  if (isOwn) ...[
                    const SizedBox(height: 10),
                    const HnPageTitle(
                      title: 'Reviews & Ratings',
                      subtitle: 'What customers say about you',
                      align: TextAlign.center,
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        HnAvatar(
                          name: worker.name,
                          imageUrl: worker.avatarUrl,
                          size: 110,
                          showBorder: true,
                          showVerified: worker.isVerified,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            children: [
                              Text(
                                summary.total == 0
                                    ? '0.0'
                                    : summary.average.toStringAsFixed(1),
                                style: hnStyle(
                                  38,
                                  weight: FontWeight.w800,
                                  color: Colors.black,
                                ),
                              ),
                              HnStars(rating: summary.average, size: 20),
                              Text(
                                '(${summary.total} Reviews)',
                                style: hnStyle(13, color: Colors.black54),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          width: 1,
                          height: 90,
                          color: AppColors.authFieldBorder,
                        ),
                        Expanded(
                          child: Column(
                            children: [
                              const Icon(
                                Icons.thumb_up,
                                color: AppColors.authGreen,
                                size: 34,
                              ),
                              Text(
                                summary.recommendedPercent,
                                style: hnStyle(
                                  24,
                                  weight: FontWeight.w800,
                                  color: Colors.black,
                                ),
                              ),
                              Text(
                                'Recommend\nYou',
                                textAlign: TextAlign.center,
                                style: hnStyle(12.5, color: Colors.black54),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    RatingBreakdown(summary: summary, mint: false),
                  ] else ...[
                    const SizedBox(height: 14),
                    RatingBreakdown(summary: summary, mint: false),
                  ],
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: HnStatTile(
                          icon: Icons.groups,
                          value: '${summary.total}',
                          label: 'Total Reviews',
                          mint: true,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: HnStatTile(
                          icon: Icons.thumb_up,
                          value: summary.recommendedPercent,
                          label: 'Recommended',
                          mint: true,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: HnStatTile(
                          icon: Icons.verified_user,
                          value: '${worker.jobsCompleted}',
                          label: 'Jobs Completed',
                          mint: true,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  const HnSectionHeader(title: 'Customer Reviews'),
                  const SizedBox(height: 10),
                  if (snap.connectionState == ConnectionState.waiting &&
                      reviews.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(24),
                      child: Center(
                        child: CircularProgressIndicator(
                          color: AppColors.authGreen,
                        ),
                      ),
                    )
                  else if (reviews.isEmpty)
                    const HnEmptyState(
                      icon: Icons.rate_review_outlined,
                      title: 'No reviews yet',
                      message: 'Reviews appear here after finished jobs.',
                    )
                  else
                    for (final r in reviews)
                      ReviewTile(review: r, showReport: isOwn),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
