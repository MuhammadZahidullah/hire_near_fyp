import 'package:flutter/material.dart';
import 'package:hire_near_fyp/core/constants/booking_status.dart';
import 'package:hire_near_fyp/features/booking/domain/entities/booking_entity.dart';
import 'package:hire_near_fyp/features/booking/domain/usecases/add_booking.dart';
import 'package:hire_near_fyp/features/booking/domain/usecases/get_my_bookings.dart';
import 'package:hire_near_fyp/features/booking/domain/usecases/update_booking_status.dart';

/// The customer's bookings (My Bookings tab and Confirm Booking).
class BookingViewModel extends ChangeNotifier {
  final AddBooking _addBooking;
  final GetMyBookings _getMyBookings;
  final UpdateBookingStatus _updateBookingStatus;

  BookingViewModel({
    required AddBooking addBooking,
    required GetMyBookings getMyBookings,
    required UpdateBookingStatus updateBookingStatus,
  }) : _addBooking = addBooking,
       _getMyBookings = getMyBookings,
       _updateBookingStatus = updateBookingStatus;

  final List<BookingEntity> _bookings = [];

  List<BookingEntity> get pendingBookings =>
      _bookings.where((b) => b.status == BookingStatus.pending).toList();
  List<BookingEntity> get completeBookings =>
      _bookings.where((b) => b.status == BookingStatus.completed).toList();
  List<BookingEntity> get cancelBooking =>
      _bookings.where((b) => b.status == BookingStatus.cancelled).toList();

  Future<void> addBooking(BookingEntity booking) async {
    try {
      final saved = await _addBooking(booking);
      if (saved == null) return;

      _bookings.add(saved);
      notifyListeners();
    } catch (e, stackTrace) {
      debugPrint('==========================');
      debugPrint('BOOKING ERROR: $e');
      debugPrint(stackTrace.toString());
      debugPrint('==========================');
      rethrow;
    }
  }

  Future<void> loadBookings() async {
    try {
      final bookings = await _getMyBookings();
      if (bookings == null) return;

      _bookings
        ..clear()
        ..addAll(bookings);
      notifyListeners();
    } catch (e) {
      debugPrint("Load Booking Error: $e");
    }
  }

  Future<void> cancelBookings(int id) async {
    try {
      final index = _bookings.indexWhere((booking) => booking.id == id);
      if (index == -1) return;

      final booking = _bookings[index];
      if (booking.firestoreId != null) {
        await _updateBookingStatus(
          booking.firestoreId!,
          BookingStatus.cancelled,
        );
      }

      // Reload latest data
      await loadBookings();
    } catch (e) {
      debugPrint("Cancel Booking Error: $e");
    }
  }

  Future<void> refreshBookings() async {
    _bookings.clear();
    await loadBookings();
  }
}
