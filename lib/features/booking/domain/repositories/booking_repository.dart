import 'package:hire_near_fyp/features/booking/domain/entities/booking_entity.dart';

/// What the app needs from a bookings backend.
abstract class BookingRepository {
  /// Saves a booking for the signed-in customer and returns it with its
  /// stored id, or null if nobody is signed in.
  Future<BookingEntity?> addBooking(BookingEntity booking);

  /// The signed-in customer's bookings, or null if nobody is signed in.
  Future<List<BookingEntity>?> getMyBookings();

  /// Every booking (used by the worker dashboard).
  Future<List<BookingEntity>> getAllBookings();

  Future<void> updateStatus(String bookingDocId, String status);
}
