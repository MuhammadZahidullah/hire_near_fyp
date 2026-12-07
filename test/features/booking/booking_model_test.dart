import 'package:flutter_test/flutter_test.dart';
import 'package:hire_near_fyp/features/booking/data/models/booking_model.dart';

void main() {
  test('fromMap fills defaults and keeps the document id', () {
    final booking = BookingModel.fromMap({'id': 7}, docId: 'doc1');

    expect(booking.id, 7);
    expect(booking.firestoreId, 'doc1');
    expect(booking.status, 'pending');
    expect(booking.price, 0);
    expect(booking.workerName, '');
  });

  test('toMap and fromMap round-trip', () {
    final original = BookingModel.fromMap({
      'id': 1,
      'userId': 'u1',
      'workerId': 'w1',
      'workerSkill': 'Plumber',
      'workerName': 'Ijaz Ali',
      'role': 'Expert Plumber',
      'location': 'Peshawar',
      'date': '07 Dec',
      'time': '10:00 AM',
      'price': 550,
      'status': 'completed',
      'imageUrl': '',
    });

    final copy = BookingModel.fromMap(BookingModel.toMap(original));

    expect(copy.workerName, original.workerName);
    expect(copy.price, original.price);
    expect(copy.status, original.status);
    expect(copy.workerId, original.workerId);
  });
}
