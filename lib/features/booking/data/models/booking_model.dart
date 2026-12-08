import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:hire_near_fyp/core/constants/booking_status.dart';
import 'package:hire_near_fyp/features/booking/domain/entities/booking_entity.dart';

/// Converts [BookingEntity] to and from a Firestore `bookings` document.
class BookingModel {
  BookingModel._();

  /// The Firestore field that records when a booking reached [status].
  static String? timeFieldFor(String status) {
    switch (status) {
      case BookingStatus.accepted:
        return 'acceptedAt';
      case BookingStatus.onTheWay:
        return 'onTheWayAt';
      case BookingStatus.inProgress:
        return 'startedAt';
      case BookingStatus.completed:
        return 'completedAt';
      case BookingStatus.rejected:
      case BookingStatus.cancelled:
        return 'closedAt';
      default:
        return null;
    }
  }

  static Map<String, dynamic> toMap(BookingEntity b) {
    return {
      'code': b.code,
      'customerId': b.customerId,
      'customerName': b.customerName,
      'customerPhone': b.customerPhone,
      'customerAvatar': b.customerAvatar,
      'workerId': b.workerId,
      'workerName': b.workerName,
      'workerSkill': b.workerSkill,
      'workerPhone': b.workerPhone,
      'workerAvatar': b.workerAvatar,
      'workerRating': b.workerRating,
      'workerReviewCount': b.workerReviewCount,
      'service': b.service,
      'date': Timestamp.fromDate(b.date),
      'timeSlot': b.timeSlot,
      'location': b.location,
      'description': b.description,
      'price': b.price,
      'status': b.status,
      'reviewed': b.reviewed,
      'participants': [b.customerId, b.workerId],
    };
  }

  static DateTime? _date(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    return null;
  }

  static BookingEntity fromMap(Map<String, dynamic> map, {String docId = ''}) {
    return BookingEntity(
      id: docId,
      code: map['code'] ?? '',
      customerId: map['customerId'] ?? '',
      customerName: map['customerName'] ?? 'Customer',
      customerPhone: map['customerPhone'] ?? '',
      customerAvatar: map['customerAvatar'],
      workerId: map['workerId'] ?? '',
      workerName: map['workerName'] ?? 'Worker',
      workerSkill: map['workerSkill'] ?? '',
      workerPhone: map['workerPhone'] ?? '',
      workerAvatar: map['workerAvatar'],
      workerRating: (map['workerRating'] as num?)?.toDouble() ?? 0,
      workerReviewCount: (map['workerReviewCount'] as num?)?.toInt() ?? 0,
      service: map['service'] ?? '',
      date: _date(map['date']) ?? DateTime.now(),
      timeSlot: map['timeSlot'] ?? '',
      location: map['location'] ?? '',
      description: map['description'] ?? '',
      price: (map['price'] as num?)?.toInt() ?? 0,
      status: map['status'] ?? BookingStatus.pending,
      createdAt: _date(map['createdAt']),
      acceptedAt: _date(map['acceptedAt']),
      onTheWayAt: _date(map['onTheWayAt']),
      startedAt: _date(map['startedAt']),
      completedAt: _date(map['completedAt']),
      closedAt: _date(map['closedAt']),
      reviewed: map['reviewed'] ?? false,
    );
  }
}
