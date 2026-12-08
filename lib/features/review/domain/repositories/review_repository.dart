import 'package:hire_near_fyp/features/review/domain/entities/review_entity.dart';

abstract class ReviewRepository {
  Stream<List<ReviewEntity>> watchWorkerReviews(String workerId);

  /// Saves the review and updates the worker's average rating.
  Future<void> addReview(ReviewEntity review);

  Future<void> markHelpful(String reviewId);
}
