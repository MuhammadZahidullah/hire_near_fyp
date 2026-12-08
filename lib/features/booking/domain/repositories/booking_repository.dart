import 'package:hire_near_fyp/features/booking/domain/entities/booking_entity.dart';

/// What the app needs from a bookings backend.
abstract class BookingRepository {
  /// Saves a new booking and returns it with its document id.
  Future<BookingEntity> createBooking(BookingEntity booking);

  /// Live bookings where [uid] is the customer.
  Stream<List<BookingEntity>> watchCustomerBookings(String uid);

  /// Live bookings where [uid] is the worker.
  Stream<List<BookingEntity>> watchWorkerBookings(String uid);

  /// Live single booking (null if it was deleted).
  Stream<BookingEntity?> watchBooking(String bookingId);

  /// Sets the status and the time it changed.
  Future<void> updateStatus(String bookingId, String status);

  Future<void> markReviewed(String bookingId);
}
