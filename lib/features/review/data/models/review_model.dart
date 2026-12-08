import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:hire_near_fyp/features/review/domain/entities/review_entity.dart';

class ReviewModel {
  ReviewModel._();

  static Map<String, dynamic> toMap(ReviewEntity r) => {
    'workerId': r.workerId,
    'workerName': r.workerName,
    'customerId': r.customerId,
    'customerName': r.customerName,
    'customerAvatar': r.customerAvatar,
    'bookingId': r.bookingId,
    'rating': r.rating,
    'comment': r.comment,
    'helpful': 0,
    'createdAt': FieldValue.serverTimestamp(),
  };

  static ReviewEntity fromMap(Map<String, dynamic> map, String id) {
    final created = map['createdAt'];
    return ReviewEntity(
      id: id,
      workerId: map['workerId'] ?? '',
      workerName: map['workerName'] ?? '',
      customerId: map['customerId'] ?? '',
      customerName: map['customerName'] ?? 'Customer',
      customerAvatar: map['customerAvatar'],
      bookingId: map['bookingId'] ?? '',
      rating: (map['rating'] as num?)?.toDouble() ?? 0,
      comment: map['comment'] ?? '',
      helpful: (map['helpful'] as num?)?.toInt() ?? 0,
      createdAt: created is Timestamp ? created.toDate() : DateTime.now(),
    );
  }
}
