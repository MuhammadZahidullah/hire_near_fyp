import 'package:hire_near_fyp/core/constants/booking_status.dart';

/// A booking between a customer and a worker. Pure Dart: no Firebase here.
///
/// Names, photos and phone numbers of both people are copied in when the
/// booking is made, so lists can show them without extra reads.
class BookingEntity {
  /// Firestore document id ('' before it is saved).
  final String id;

  /// Short code shown to people, e.g. "HN20251208-4821".
  final String code;

  final String customerId;
  final String customerName;
  final String customerPhone;
  final String? customerAvatar;

  final String workerId;
  final String workerName;
  final String workerSkill;
  final String workerPhone;
  final String? workerAvatar;
  final double workerRating;
  final int workerReviewCount;

  final String service;
  final DateTime date;

  /// "09:00 AM"
  final String timeSlot;
  final String location;
  final String description;
  final int price;
  final String status;

  final DateTime? createdAt;
  final DateTime? acceptedAt;
  final DateTime? onTheWayAt;
  final DateTime? startedAt;
  final DateTime? completedAt;
  final DateTime? closedAt;
  final bool reviewed;

  const BookingEntity({
    this.id = '',
    required this.code,
    required this.customerId,
    required this.customerName,
    this.customerPhone = '',
    this.customerAvatar,
    required this.workerId,
    required this.workerName,
    required this.workerSkill,
    this.workerPhone = '',
    this.workerAvatar,
    this.workerRating = 0,
    this.workerReviewCount = 0,
    required this.service,
    required this.date,
    required this.timeSlot,
    required this.location,
    this.description = '',
    required this.price,
    this.status = BookingStatus.pending,
    this.createdAt,
    this.acceptedAt,
    this.onTheWayAt,
    this.startedAt,
    this.completedAt,
    this.closedAt,
    this.reviewed = false,
  });

  bool get isPending => status == BookingStatus.pending;
  bool get isActive => BookingStatus.active.contains(status);
  bool get isCompleted => status == BookingStatus.completed;
  bool get isClosed =>
      status == BookingStatus.cancelled || status == BookingStatus.rejected;
  bool get canCancel =>
      status == BookingStatus.pending || status == BookingStatus.accepted;

  /// "09:00 AM - 10:00 AM"
  String get timeRange {
    final h = timeSlot;
    final match = RegExp(r'^(\d{1,2}):(\d{2})\s*(AM|PM)$').firstMatch(h);
    if (match == null) return timeSlot;
    var hour = int.parse(match.group(1)!) % 12;
    if (match.group(3) == 'PM') hour += 12;
    final end = (hour + 1) % 24;
    final endDisplay = end % 12 == 0 ? 12 : end % 12;
    return '$timeSlot - ${endDisplay.toString().padLeft(2, '0')}:'
        '${match.group(2)} ${end < 12 ? 'AM' : 'PM'}';
  }

  /// Date and time slot combined, for sorting.
  DateTime get startsAt {
    final match = RegExp(r'^(\d{1,2}):(\d{2})\s*(AM|PM)$').firstMatch(timeSlot);
    if (match == null) return date;
    var hour = int.parse(match.group(1)!) % 12;
    if (match.group(3) == 'PM') hour += 12;
    return DateTime(
      date.year,
      date.month,
      date.day,
      hour,
      int.parse(match.group(2)!),
    );
  }

  BookingEntity copyWith({
    String? id,
    String? status,
    bool? reviewed,
    DateTime? acceptedAt,
    DateTime? onTheWayAt,
    DateTime? startedAt,
    DateTime? completedAt,
    DateTime? closedAt,
  }) {
    return BookingEntity(
      id: id ?? this.id,
      code: code,
      customerId: customerId,
      customerName: customerName,
      customerPhone: customerPhone,
      customerAvatar: customerAvatar,
      workerId: workerId,
      workerName: workerName,
      workerSkill: workerSkill,
      workerPhone: workerPhone,
      workerAvatar: workerAvatar,
      workerRating: workerRating,
      workerReviewCount: workerReviewCount,
      service: service,
      date: date,
      timeSlot: timeSlot,
      location: location,
      description: description,
      price: price,
      status: status ?? this.status,
      createdAt: createdAt,
      acceptedAt: acceptedAt ?? this.acceptedAt,
      onTheWayAt: onTheWayAt ?? this.onTheWayAt,
      startedAt: startedAt ?? this.startedAt,
      completedAt: completedAt ?? this.completedAt,
      closedAt: closedAt ?? this.closedAt,
      reviewed: reviewed ?? this.reviewed,
    );
  }
}
