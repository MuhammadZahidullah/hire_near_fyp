import 'package:hire_near_fyp/features/booking/domain/entities/booking_entity.dart';

/// Converts [BookingEntity] to and from a Firestore `bookings` document.
class BookingModel {
  BookingModel._();

  static Map<String, dynamic> toMap(BookingEntity booking) {
    return {
      'id': booking.id,
      'userId': booking.userId,
      'customerName': booking.customerName,
      'customerEmail': booking.customerEmail,
      'workerId': booking.workerId,
      'workerSkill': booking.workerSkill,
      'workerName': booking.workerName,
      'role': booking.role,
      'location': booking.location,
      'date': booking.date,
      'time': booking.time,
      'price': booking.price,
      'status': booking.status,
      'imageUrl': booking.imageUrl,
    };
  }

  /// Full mapping with defaults for missing fields.
  static BookingEntity fromMap(Map<String, dynamic> map, {String? docId}) {
    return BookingEntity(
      id: map['id'] ?? 0,
      userId: map['userId'],
      customerName: map['customerName'],
      customerEmail: map['customerEmail'],
      workerId: map['workerId'],
      workerSkill: map['workerSkill'],
      firestoreId: docId,
      workerName: map['workerName'] ?? '',
      role: map['role'] ?? '',
      location: map['location'] ?? '',
      date: map['date'] ?? '',
      time: map['time'] ?? '',
      price: map['price'] ?? 0,
      status: map['status'] ?? 'pending',
      imageUrl: map['imageUrl'] ?? '',
    );
  }

  /// The mapping the customer's booking list has always used: only the
  /// fields that list shows, with no defaults.
  static BookingEntity fromCustomerListMap(
    Map<String, dynamic> data,
    String docId,
  ) {
    return BookingEntity(
      id: data['id'] ?? 0,
      firestoreId: docId,
      workerName: data['workerName'],
      role: data['role'],
      location: data['location'],
      date: data['date'],
      time: data['time'],
      price: data['price'],
      status: data['status'],
      imageUrl: data['imageUrl'],
    );
  }
}
