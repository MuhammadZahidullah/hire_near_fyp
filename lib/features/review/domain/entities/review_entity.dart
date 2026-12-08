/// A customer's review of a worker. Pure Dart: no Firebase here.
class ReviewEntity {
  final String id;
  final String workerId;
  final String workerName;
  final String customerId;
  final String customerName;
  final String? customerAvatar;
  final String bookingId;
  final double rating;
  final String comment;
  final int helpful;
  final DateTime createdAt;

  const ReviewEntity({
    this.id = '',
    required this.workerId,
    required this.workerName,
    required this.customerId,
    required this.customerName,
    this.customerAvatar,
    required this.bookingId,
    required this.rating,
    required this.comment,
    this.helpful = 0,
    required this.createdAt,
  });
}

/// Totals shown above a list of reviews.
class ReviewSummary {
  final double average;
  final int total;

  /// Share (0-1) of reviews with 5, 4, 3, 2 and 1 stars, keyed by stars.
  final Map<int, double> shares;

  const ReviewSummary({
    required this.average,
    required this.total,
    required this.shares,
  });

  /// Share of 4 and 5 star reviews, as "98%".
  String get recommendedPercent {
    if (total == 0) return '0%';
    return '${(((shares[5] ?? 0) + (shares[4] ?? 0)) * 100).round()}%';
  }

  factory ReviewSummary.from(List<ReviewEntity> reviews) {
    if (reviews.isEmpty) {
      return const ReviewSummary(
        average: 0,
        total: 0,
        shares: {5: 0, 4: 0, 3: 0, 2: 0, 1: 0},
      );
    }
    final counts = {5: 0, 4: 0, 3: 0, 2: 0, 1: 0};
    var sum = 0.0;
    for (final r in reviews) {
      sum += r.rating;
      final stars = r.rating.round().clamp(1, 5).toInt();
      counts[stars] = counts[stars]! + 1;
    }
    return ReviewSummary(
      average: sum / reviews.length,
      total: reviews.length,
      shares: {
        for (final e in counts.entries) e.key: e.value / reviews.length,
      },
    );
  }
}
