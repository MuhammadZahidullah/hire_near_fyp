import 'dart:async';

import 'package:flutter/material.dart';
import 'package:hire_near_fyp/core/constants/booking_status.dart';
import 'package:hire_near_fyp/features/booking/domain/entities/booking_entity.dart';
import 'package:hire_near_fyp/features/booking/domain/usecases/booking_usecases.dart';

/// Tabs on the customer's My Bookings screen.
enum BookingFilter { all, pending, accepted, inProgress, completed, cancelled }

extension BookingFilterLabel on BookingFilter {
  String get label {
    switch (this) {
      case BookingFilter.all:
        return 'All';
      case BookingFilter.pending:
        return 'Pending';
      case BookingFilter.accepted:
        return 'Accepted';
      case BookingFilter.inProgress:
        return 'In Progress';
      case BookingFilter.completed:
        return 'Completed';
      case BookingFilter.cancelled:
        return 'Cancelled';
    }
  }

  bool matches(BookingEntity b) {
    switch (this) {
      case BookingFilter.all:
        return true;
      case BookingFilter.pending:
        return b.status == BookingStatus.pending;
      case BookingFilter.accepted:
        return b.status == BookingStatus.accepted;
      case BookingFilter.inProgress:
        return b.status == BookingStatus.onTheWay ||
            b.status == BookingStatus.inProgress;
      case BookingFilter.completed:
        return b.status == BookingStatus.completed;
      case BookingFilter.cancelled:
        return b.isClosed;
    }
  }
}

/// The customer's bookings, kept live from Firestore.
class BookingViewModel extends ChangeNotifier {
  final WatchCustomerBookings _watchBookings;
  final WatchBooking _watchBooking;
  final CreateBooking _createBooking;
  final ChangeBookingStatus _changeStatus;

  BookingViewModel({
    required WatchCustomerBookings watchBookings,
    required WatchBooking watchBooking,
    required CreateBooking createBooking,
    required ChangeBookingStatus changeStatus,
  }) : _watchBookings = watchBookings,
       _watchBooking = watchBooking,
       _createBooking = createBooking,
       _changeStatus = changeStatus;

  List<BookingEntity> _bookings = [];
  StreamSubscription<List<BookingEntity>>? _sub;
  bool _loaded = false;
  bool _isSaving = false;
  String? _error;

  List<BookingEntity> get bookings => _bookings;
  bool get loaded => _loaded;
  bool get isSaving => _isSaving;
  String? get error => _error;

  List<BookingEntity> filtered(BookingFilter filter) =>
      _bookings.where(filter.matches).toList();

  int count(BookingFilter filter) => filtered(filter).length;

  int get completedCount => count(BookingFilter.completed);

  int get totalSpent => _bookings
      .where((b) => b.isCompleted)
      .fold(0, (sum, b) => sum + b.price);

  void start(String uid) {
    _sub?.cancel();
    _sub = _watchBookings(uid).listen((list) {
      _bookings = list;
      _loaded = true;
      notifyListeners();
    }, onError: (Object e) => debugPrint('Bookings stream error: $e'));
  }

  void stop() {
    _sub?.cancel();
    _sub = null;
    _bookings = [];
    _loaded = false;
  }

  Stream<BookingEntity?> watch(String id) => _watchBooking(id);

  /// Sends a booking request. Returns the saved booking, or null on error.
  Future<BookingEntity?> create(BookingEntity booking) async {
    _isSaving = true;
    _error = null;
    notifyListeners();
    try {
      return await _createBooking(booking);
    } catch (e) {
      debugPrint('Create booking error: $e');
      _error = 'Could not send the request. Please try again.';
      return null;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  Future<bool> cancel(BookingEntity booking) async {
    try {
      await _changeStatus(booking, BookingStatus.cancelled);
      return true;
    } catch (e) {
      debugPrint('Cancel booking error: $e');
      return false;
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
