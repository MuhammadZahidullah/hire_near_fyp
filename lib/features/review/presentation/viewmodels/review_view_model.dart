import 'package:flutter/material.dart';
import 'package:hire_near_fyp/features/booking/domain/usecases/booking_usecases.dart';
import 'package:hire_near_fyp/features/review/domain/entities/review_entity.dart';
import 'package:hire_near_fyp/features/review/domain/usecases/review_usecases.dart';

/// Reading and writing worker reviews.
class ReviewViewModel extends ChangeNotifier {
  final WatchWorkerReviews _watchReviews;
  final AddReview _addReview;
  final MarkReviewHelpful _markHelpful;
  final MarkBookingReviewed _markBookingReviewed;

  ReviewViewModel({
    required WatchWorkerReviews watchReviews,
    required AddReview addReview,
    required MarkReviewHelpful markHelpful,
    required MarkBookingReviewed markBookingReviewed,
  }) : _watchReviews = watchReviews,
       _addReview = addReview,
       _markHelpful = markHelpful,
       _markBookingReviewed = markBookingReviewed;

  bool _isSaving = false;
  final Set<String> _helpfulTapped = {};

  bool get isSaving => _isSaving;
  bool wasMarkedHelpful(String id) => _helpfulTapped.contains(id);

  Stream<List<ReviewEntity>> reviewsFor(String workerId) =>
      _watchReviews(workerId);

  Future<bool> submit(ReviewEntity review) async {
    _isSaving = true;
    notifyListeners();
    try {
      await _addReview(review);
      if (review.bookingId.isNotEmpty) {
        await _markBookingReviewed(review.bookingId);
      }
      return true;
    } catch (e) {
      debugPrint('Review error: $e');
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  Future<void> markHelpful(String reviewId) async {
    if (_helpfulTapped.contains(reviewId)) return;
    _helpfulTapped.add(reviewId);
    notifyListeners();
    try {
      await _markHelpful(reviewId);
    } catch (e) {
      debugPrint('Helpful error: $e');
    }
  }
}
