import 'package:flutter/material.dart';
import 'package:hire_near_fyp/core/constants/booking_status.dart';
import 'package:hire_near_fyp/features/booking/domain/entities/booking_entity.dart';
import 'package:hire_near_fyp/features/booking/domain/usecases/get_all_bookings.dart';
import 'package:hire_near_fyp/features/booking/domain/usecases/update_booking_status.dart';

/// Booking requests shown on the worker dashboard.
class WorkerDashboardViewModel extends ChangeNotifier {
  final GetAllBookings _getAllBookings;
  final UpdateBookingStatus _updateBookingStatus;

  WorkerDashboardViewModel({
    required GetAllBookings getAllBookings,
    required UpdateBookingStatus updateBookingStatus,
  }) : _getAllBookings = getAllBookings,
       _updateBookingStatus = updateBookingStatus;

  final List<BookingEntity> _bookings = [];

  List<BookingEntity> get allBookings => _bookings;

  List<BookingEntity> get pendingBookings =>
      _bookings.where((b) => b.status == BookingStatus.pending).toList();

  List<BookingEntity> get acceptedBookings =>
      _bookings.where((b) => b.status == BookingStatus.accepted).toList();

  List<BookingEntity> get completedBookings =>
      _bookings.where((b) => b.status == BookingStatus.completed).toList();

  List<BookingEntity> get rejectedBookings =>
      _bookings.where((b) => b.status == BookingStatus.rejected).toList();

  Future<void> loadBookings() async {
    try {
      final bookings = await _getAllBookings();
      _bookings
        ..clear()
        ..addAll(bookings);
      notifyListeners();
    } catch (e) {
      debugPrint("Worker Dashboard Error: $e");
    }
  }

  Future<void> acceptBooking(int bookingId) =>
      _setStatus(bookingId, BookingStatus.accepted, 'Accept');

  Future<void> rejectBooking(int bookingId) =>
      _setStatus(bookingId, BookingStatus.rejected, 'Reject');

  Future<void> completeBooking(int bookingId) =>
      _setStatus(bookingId, BookingStatus.completed, 'Complete');

  Future<void> _setStatus(int bookingId, String status, String action) async {
    try {
      final index = _bookings.indexWhere((b) => b.id == bookingId);
      if (index == -1) return;

      final booking = _bookings[index];
      if (booking.firestoreId == null) return;

      await _updateBookingStatus(booking.firestoreId!, status);

      _bookings[index] = booking.copyWith(status: status);
      notifyListeners();
    } catch (e) {
      debugPrint("$action Booking Error: $e");
    }
  }
}
