import 'package:flutter/material.dart';
import 'package:hire_near_fyp/features/review/domain/entities/review_entity.dart';
//import your ReviewEntity path;

class ReviewViewModel extends ChangeNotifier {
  // State
  List<ReviewEntity> _reviews = [];

  // Constructor — dummy reviews
  ReviewViewModel() {
    _reviews = [
      ReviewEntity(
        id: 1,
        workerId: 1,
        workerName: 'Usman Ali',
        userName: 'Muhammad Zahidullah',
        rating: 4.8,
        comment: 'Excellent work! Very professional and on time.',
        date: DateTime.now().subtract(Duration(days: 2)),
      ),
      ReviewEntity(
        id: 2,
        workerId: 1,
        workerName: 'Usman Ali',
        userName: 'Inam Ullah',
        rating: 4.5,
        comment: 'Good work but came a bit late.',
        date: DateTime.now().subtract(Duration(days: 5)),
      ),
      ReviewEntity(
        id: 3,
        workerId: 2,
        workerName: 'Hamza Khan',
        userName: 'Muhammad Zahidullah',
        rating: 4.9,
        comment: 'Amazing service! Highly recommended.',
        date: DateTime.now().subtract(Duration(days: 1)),
      ),
    ];
  }

  // Getters
  List<ReviewEntity> get allReviews => _reviews;

  // get reviews for specific worker
  List<ReviewEntity> getWorkerReviews(int workerId) {
    return _reviews.where((review) => review.workerId == workerId).toList();
  }

  // get average rating for worker
  double getAverageRating(int workerId) {
    final workerReviews = getWorkerReviews(workerId);

    if (workerReviews.isEmpty) return 0.0;

    double total = workerReviews.map((r) => r.rating).reduce((a, b) => a + b);

    return total / workerReviews.length;
  }

  // get review count for worker
  int getReviewCount(int workerId) {
    return getWorkerReviews(workerId).length;
  }

  // check if user already reviewed worker
  bool hasReviewed(int workerId, String userName) {
    return _reviews.any(
      (r) => r.workerId == workerId && r.userName == userName,
    );
  }

  // add review
  void addReview(ReviewEntity review) {
    // check if already reviewed
    if (hasReviewed(review.workerId, review.userName)) {
      return; // cannot review twice
    }

    _reviews.add(review);
    notifyListeners();
  }

  // delete review
  void deleteReview(int id) {
    _reviews.removeWhere((r) => r.id == id);
    notifyListeners();
  }
}
