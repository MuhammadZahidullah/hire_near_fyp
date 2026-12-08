import 'package:flutter_test/flutter_test.dart';
import 'package:hire_near_fyp/core/constants/booking_status.dart';
import 'package:hire_near_fyp/features/booking/data/models/booking_model.dart';
import 'package:hire_near_fyp/features/booking/domain/entities/booking_entity.dart';

BookingEntity _booking({String status = BookingStatus.pending}) => BookingEntity(
  code: 'HN20251208-1234',
  customerId: 'c1',
  customerName: 'Sara Khan',
  workerId: 'w1',
  workerName: 'Ali Raza',
  workerSkill: 'Plumber',
  service: 'Leak Repair',
  date: DateTime(2025, 12, 8),
  timeSlot: '09:00 AM',
  location: 'F-8, Islamabad',
  price: 800,
  status: status,
);

void main() {
  test('fromMap fills defaults and keeps the document id', () {
    final booking = BookingModel.fromMap({'price': 500}, docId: 'doc1');

    expect(booking.id, 'doc1');
    expect(booking.status, BookingStatus.pending);
    expect(booking.price, 500);
    expect(booking.workerName, 'Worker');
  });

  test('toMap and fromMap round-trip', () {
    final original = _booking(status: BookingStatus.accepted);
    final map = BookingModel.toMap(original);
    final copy = BookingModel.fromMap(map, docId: 'x');

    expect(copy.workerName, original.workerName);
    expect(copy.customerId, original.customerId);
    expect(copy.price, original.price);
    expect(copy.status, original.status);
    expect(copy.date, original.date);
    expect(map['participants'], ['c1', 'w1']);
  });

  test('time range and start time come from the slot', () {
    final b = _booking();
    expect(b.timeRange, '09:00 AM - 10:00 AM');
    expect(b.startsAt, DateTime(2025, 12, 8, 9));
  });

  test('only pending and accepted bookings can be cancelled', () {
    expect(_booking().canCancel, isTrue);
    expect(_booking(status: BookingStatus.accepted).canCancel, isTrue);
    expect(_booking(status: BookingStatus.inProgress).canCancel, isFalse);
    expect(_booking(status: BookingStatus.completed).canCancel, isFalse);
  });
}
