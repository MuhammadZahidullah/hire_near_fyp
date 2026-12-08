import 'package:flutter/material.dart';
import 'package:hire_near_fyp/core/theme/app_colors.dart';
import 'package:hire_near_fyp/core/theme/hn_text.dart';
import 'package:hire_near_fyp/core/utils/formatters.dart';
import 'package:hire_near_fyp/core/widgets/hn_avatar.dart';
import 'package:hire_near_fyp/core/widgets/hn_widgets.dart';
import 'package:hire_near_fyp/features/review/domain/entities/review_entity.dart';
import 'package:hire_near_fyp/features/review/presentation/viewmodels/review_view_model.dart';
import 'package:provider/provider.dart';

/// One review: photo, name, stars, date, text and a Helpful button.
class ReviewTile extends StatelessWidget {
  final ReviewEntity review;
  final bool showReport;

  const ReviewTile({super.key, required this.review, this.showReport = false});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ReviewViewModel>();
    final tapped = vm.wasMarkedHelpful(review.id);
    return HnCard(
      margin: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          HnAvatar(
            name: review.customerName,
            imageUrl: review.customerAvatar,
            size: 54,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        review.customerName,
                        overflow: TextOverflow.ellipsis,
                        style: hnStyle(
                          15,
                          weight: FontWeight.w600,
                          color: Colors.black,
                        ),
                      ),
                    ),
                    Text(
                      Fmt.timeAgo(review.createdAt),
                      style: hnStyle(12, color: Colors.black45),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                HnStars(rating: review.rating, size: 18),
                const SizedBox(height: 4),
                Text(
                  review.comment.isEmpty ? 'Rated ${review.rating.round()} stars' : review.comment,
                  style: hnStyle(13.5, color: Colors.black87, height: 1.4),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    InkWell(
                      onTap: () => vm.markHelpful(review.id),
                      borderRadius: BorderRadius.circular(8),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2),
                        child: Row(
                          children: [
                            Icon(
                              tapped ? Icons.thumb_up : Icons.thumb_up_outlined,
                              size: 17,
                              color: AppColors.authGreen,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'Helpful (${review.helpful + (tapped ? 1 : 0)})',
                              style: hnStyle(
                                12.5,
                                weight: FontWeight.w500,
                                color: AppColors.authGreenDark,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (showReport) ...[
                      const SizedBox(width: 10),
                      const Text('|', style: TextStyle(color: Colors.black26)),
                      const SizedBox(width: 10),
                      InkWell(
                        onTap: () => showHnMessage(
                          context,
                          'Thanks, our team will look at this review',
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.warning_amber_rounded,
                              size: 17,
                              color: Colors.black54,
                            ),
                            const SizedBox(width: 3),
                            Text(
                              'Report',
                              style: hnStyle(12.5, color: Colors.black54),
                            ),
                          ],
                        ),
                      ),
                    ],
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

/// Big average, stars and the 5-to-1 star bars.
class RatingBreakdown extends StatelessWidget {
  final ReviewSummary summary;
  final bool mint;

  const RatingBreakdown({super.key, required this.summary, this.mint = true});

  @override
  Widget build(BuildContext context) {
    final card = Row(
      children: [
        Expanded(
          flex: 4,
          child: Column(
            children: [
              Text(
                summary.total == 0 ? '0.0' : summary.average.toStringAsFixed(1),
                style: hnStyle(44, weight: FontWeight.w800, color: Colors.black),
              ),
              HnStars(rating: summary.average, size: 22),
              const SizedBox(height: 4),
              Text(
                '(${summary.total} ${summary.total == 1 ? 'review' : 'reviews'})',
                style: hnStyle(13, color: Colors.black54),
              ),
            ],
          ),
        ),
        Container(
          width: 1,
          height: 120,
          margin: const EdgeInsets.symmetric(horizontal: 12),
          color: AppColors.authFieldBorder,
        ),
        Expanded(
          flex: 6,
          child: Column(
            children: [
              for (final stars in [5, 4, 3, 2, 1])
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 14,
                        child: Text('$stars', style: hnStyle(13)),
                      ),
                      const Icon(
                        Icons.star_rounded,
                        size: 16,
                        color: AppColors.star,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: LinearProgressIndicator(
                            value: summary.shares[stars] ?? 0,
                            minHeight: 8,
                            backgroundColor: AppColors.authFieldBorder,
                            color: AppColors.authGreen,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      SizedBox(
                        width: 38,
                        child: Text(
                          '${((summary.shares[stars] ?? 0) * 100).round()}%',
                          textAlign: TextAlign.right,
                          style: hnStyle(12.5),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
    return mint ? HnMintCard(child: card) : HnCard(child: card);
  }
}

/// Sheet where a customer rates a worker after a finished job.
/// Returns true when the review was saved.
Future<bool?> showRateWorkerSheet(
  BuildContext context, {
  required ReviewEntity Function(double rating, String comment) build,
  required String workerName,
}) {
  return showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: Colors.white,
    builder: (ctx) => _RateSheet(build: build, workerName: workerName),
  );
}

class _RateSheet extends StatefulWidget {
  final ReviewEntity Function(double rating, String comment) build;
  final String workerName;
  const _RateSheet({required this.build, required this.workerName});

  @override
  State<_RateSheet> createState() => _RateSheetState();
}

class _RateSheetState extends State<_RateSheet> {
  double _rating = 5;
  final _comment = TextEditingController();

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final vm = context.read<ReviewViewModel>();
    final ok = await vm.submit(widget.build(_rating, _comment.text.trim()));
    if (!mounted) return;
    if (ok) {
      Navigator.pop(context, true);
    } else {
      showHnMessage(context, 'Could not save your review', error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final saving = context.watch<ReviewViewModel>().isSaving;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        0,
        20,
        20 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Rate ${widget.workerName}',
            style: hnStyle(20, weight: FontWeight.w700, color: Colors.black),
          ),
          Text(
            'How was your experience?',
            style: hnStyle(14, color: Colors.black54),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 1; i <= 5; i++)
                IconButton(
                  onPressed: () => setState(() => _rating = i.toDouble()),
                  icon: Icon(
                    _rating >= i ? Icons.star_rounded : Icons.star_outline_rounded,
                    color: AppColors.star,
                    size: 42,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _comment,
            maxLines: 3,
            maxLength: 300,
            cursorColor: AppColors.authGreen,
            decoration: InputDecoration(
              hintText: 'Tell others about the work (optional)',
              hintStyle: hnStyle(14, color: Colors.black45),
              filled: true,
              fillColor: AppColors.authSurface,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: AppColors.authFieldBorder),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: AppColors.authFieldBorder),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: AppColors.authGreen),
              ),
            ),
          ),
          const SizedBox(height: 8),
          HnPrimaryButton(
            label: 'Submit Review',
            icon: Icons.star_rounded,
            isLoading: saving,
            onTap: _submit,
          ),
        ],
      ),
    );
  }
}
