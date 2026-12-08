import 'package:hire_near_fyp/features/review/data/datasources/review_remote_data_source.dart';
import 'package:hire_near_fyp/features/review/data/models/review_model.dart';
import 'package:hire_near_fyp/features/review/domain/entities/review_entity.dart';
import 'package:hire_near_fyp/features/review/domain/repositories/review_repository.dart';

class ReviewRepositoryImpl implements ReviewRepository {
  final ReviewRemoteDataSource _remote;
  ReviewRepositoryImpl(this._remote);

  @override
  Stream<List<ReviewEntity>> watchWorkerReviews(String workerId) =>
      _remote.watchForWorker(workerId).map((snap) {
        final list = [
          for (final doc in snap.docs) ReviewModel.fromMap(doc.data(), doc.id),
        ];
        list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        return list;
      });

  @override
  Future<void> addReview(ReviewEntity review) => _remote.addReview(
    ReviewModel.toMap(review),
    review.workerId,
    review.rating,
  );

  @override
  Future<void> markHelpful(String reviewId) =>
      _remote.incrementHelpful(reviewId);
}
