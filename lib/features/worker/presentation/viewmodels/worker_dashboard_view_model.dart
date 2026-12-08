import 'dart:async';

import 'package:flutter/material.dart';
import 'package:hire_near_fyp/core/constants/booking_status.dart';
import 'package:hire_near_fyp/features/booking/domain/entities/booking_entity.dart';
import 'package:hire_near_fyp/features/booking/domain/usecases/booking_usecases.dart';

/// Tabs on the worker's My Bookings screen.
enum WorkerBookingTab { pending, accepted, inProgress, completed, rejected }

extension WorkerBookingTabX on WorkerBookingTab {
  String get label {
    switch (this) {
      case WorkerBookingTab.pending:
        return 'Pending';
      case WorkerBookingTab.accepted:
        return 'Accepted';
      case WorkerBookingTab.inProgress:
        return 'In Progress';
      case WorkerBookingTab.completed:
        return 'Completed';
      case WorkerBookingTab.rejected:
        return 'Rejected';
    }
  }

  bool matches(BookingEntity b) {
    switch (this) {
      case WorkerBookingTab.pending:
        return b.status == BookingStatus.pending;
      case WorkerBookingTab.accepted:
        return b.status == BookingStatus.accepted;
      case WorkerBookingTab.inProgress:
        return b.status == BookingStatus.onTheWay ||
            b.status == BookingStatus.inProgress;
      case WorkerBookingTab.completed:
        return b.status == BookingStatus.completed;
      case WorkerBookingTab.rejected:
        return b.isClosed;
    }
  }
}

/// The next step a worker can take on a booking, if any.
String? nextWorkerStatus(String status) {
  switch (status) {
    case BookingStatus.accepted:
      return BookingStatus.onTheWay;
    case BookingStatus.onTheWay:
      return BookingStatus.inProgress;
    case BookingStatus.inProgress:
      return BookingStatus.completed;
    default:
      return null;
  }
}

/// Button text for [nextWorkerStatus].
String nextWorkerActionLabel(String status) {
  switch (status) {
    case BookingStatus.accepted:
      return 'Start Journey';
    case BookingStatus.onTheWay:
      return 'Start Service';
    case BookingStatus.inProgress:
      return 'Mark Completed';
    default:
      return '';
  }
}

/// Bookings sent to the signed-in worker, kept live from Firestore.
class WorkerDashboardViewModel extends ChangeNotifier {
  final WatchWorkerBookings _watchBookings;
  final ChangeBookingStatus _changeStatus;

  WorkerDashboardViewModel({
    required WatchWorkerBookings watchBookings,
    required ChangeBookingStatus changeStatus,
  }) : _watchBookings = watchBookings,
       _changeStatus = changeStatus;

  List<BookingEntity> _bookings = [];
  StreamSubscription<List<BookingEntity>>? _sub;
  bool _loaded = false;
  final Set<String> _busy = {};

  List<BookingEntity> get allBookings => _bookings;
  bool get loaded => _loaded;
  bool isBusy(String bookingId) => _busy.contains(bookingId);

  List<BookingEntity> tab(WorkerBookingTab t) =>
      _bookings.where(t.matches).toList();

  List<BookingEntity> get pendingBookings => tab(WorkerBookingTab.pending);

  int get completedCount => tab(WorkerBookingTab.completed).length;

  void start(String uid) {
    _sub?.cancel();
    _sub = _watchBookings(uid).listen((list) {
      _bookings = list;
      _loaded = true;
      notifyListeners();
    }, onError: (Object e) => debugPrint('Worker bookings error: $e'));
  }

  void stop() {
    _sub?.cancel();
    _sub = null;
    _bookings = [];
    _loaded = false;
  }

  Future<bool> setStatus(BookingEntity booking, String status) async {
    _busy.add(booking.id);
    notifyListeners();
    try {
      await _changeStatus(booking, status);
      return true;
    } catch (e) {
      debugPrint('Worker status error: $e');
      return false;
    } finally {
      _busy.remove(booking.id);
      notifyListeners();
    }
  }

  Future<bool> accept(BookingEntity b) => setStatus(b, BookingStatus.accepted);
  Future<bool> decline(BookingEntity b) => setStatus(b, BookingStatus.rejected);

  Future<bool> advance(BookingEntity b) {
    final next = nextWorkerStatus(b.status);
    if (next == null) return Future.value(false);
    return setStatus(b, next);
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
