import 'package:hire_near_fyp/features/review/domain/entities/review_entity.dart';
import 'package:hire_near_fyp/features/review/domain/repositories/review_repository.dart';

class WatchWorkerReviews {
  final ReviewRepository _repo;
  WatchWorkerReviews(this._repo);
  Stream<List<ReviewEntity>> call(String workerId) =>
      _repo.watchWorkerReviews(workerId);
}

class AddReview {
  final ReviewRepository _repo;
  AddReview(this._repo);
  Future<void> call(ReviewEntity review) => _repo.addReview(review);
}

class MarkReviewHelpful {
  final ReviewRepository _repo;
  MarkReviewHelpful(this._repo);
  Future<void> call(String reviewId) => _repo.markHelpful(reviewId);
}
