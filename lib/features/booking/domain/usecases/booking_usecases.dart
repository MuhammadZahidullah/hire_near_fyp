import 'dart:math';

import 'package:hire_near_fyp/core/constants/booking_status.dart';
import 'package:hire_near_fyp/features/booking/domain/entities/booking_entity.dart';
import 'package:hire_near_fyp/features/booking/domain/repositories/booking_repository.dart';
import 'package:hire_near_fyp/features/notifications/domain/entities/notification_entity.dart';
import 'package:hire_near_fyp/features/notifications/domain/repositories/notification_repository.dart';
import 'package:hire_near_fyp/features/profile/domain/repositories/user_repository.dart';
import 'package:hire_near_fyp/features/wallet/domain/entities/wallet_transaction.dart';
import 'package:hire_near_fyp/features/wallet/domain/repositories/wallet_repository.dart';

/// "HN20251208-4821"
String newBookingCode(DateTime now) {
  final date =
      '${now.year}${now.month.toString().padLeft(2, '0')}'
      '${now.day.toString().padLeft(2, '0')}';
  final suffix = (Random().nextInt(9000) + 1000).toString();
  return 'HN$date-$suffix';
}

class WatchCustomerBookings {
  final BookingRepository _repo;
  WatchCustomerBookings(this._repo);
  Stream<List<BookingEntity>> call(String uid) =>
      _repo.watchCustomerBookings(uid);
}

class WatchWorkerBookings {
  final BookingRepository _repo;
  WatchWorkerBookings(this._repo);
  Stream<List<BookingEntity>> call(String uid) =>
      _repo.watchWorkerBookings(uid);
}

class WatchBooking {
  final BookingRepository _repo;
  WatchBooking(this._repo);
  Stream<BookingEntity?> call(String id) => _repo.watchBooking(id);
}

/// Saves a booking request and tells the worker about it.
class CreateBooking {
  final BookingRepository _bookings;
  final NotificationRepository _notifications;

  CreateBooking(this._bookings, this._notifications);

  Future<BookingEntity> call(BookingEntity booking) async {
    final saved = await _bookings.createBooking(booking);
    await _notifications.send(
      NotificationEntity(
        userId: saved.workerId,
        title: 'New Booking Request',
        body:
            '${saved.customerName} wants ${saved.service} on '
            '${_shortDate(saved.date)}, ${saved.timeSlot}.',
        type: NotificationEntity.typeBooking,
        bookingId: saved.id,
        createdAt: DateTime.now(),
      ),
    );
    return saved;
  }
}

/// Moves a booking to a new status and tells the other person. When a
/// worker completes a job, the payment is added to their wallet.
class ChangeBookingStatus {
  final BookingRepository _bookings;
  final NotificationRepository _notifications;
  final WalletRepository _wallet;
  final UserRepository _users;

  ChangeBookingStatus(
    this._bookings,
    this._notifications,
    this._wallet,
    this._users,
  );

  Future<void> call(BookingEntity booking, String status) async {
    await _bookings.updateStatus(booking.id, status);

    final byCustomer = status == BookingStatus.cancelled;
    final (title, body, type) = _message(booking, status);
    await _notifications.send(
      NotificationEntity(
        userId: byCustomer ? booking.workerId : booking.customerId,
        title: title,
        body: body,
        type: type,
        bookingId: booking.id,
        createdAt: DateTime.now(),
      ),
    );

    if (status == BookingStatus.completed) {
      await _wallet.addTransaction(
        WalletTransaction(
          workerId: booking.workerId,
          type: WalletTransaction.typeEarning,
          amount: booking.price,
          title: 'Booking Payment',
          subtitle: '#${booking.code}',
          status: WalletTransaction.statusCompleted,
          createdAt: DateTime.now(),
        ),
      );
      await _users.addCompletedJob();
    }
  }

  (String, String, String) _message(BookingEntity b, String status) {
    final when = '${_shortDate(b.date)}, ${b.timeSlot}';
    switch (status) {
      case BookingStatus.accepted:
        return (
          'Booking Confirmed',
          'Your booking with ${b.workerName} has been confirmed for $when.',
          NotificationEntity.typeBooking,
        );
      case BookingStatus.rejected:
        return (
          'Booking Declined',
          '${b.workerName} could not take your booking for $when.',
          NotificationEntity.typeCancel,
        );
      case BookingStatus.onTheWay:
        return (
          'Worker On the Way',
          '${b.workerName} is on the way to ${b.location}.',
          NotificationEntity.typeBooking,
        );
      case BookingStatus.inProgress:
        return (
          'Service In Progress',
          'Your ${b.service.toLowerCase()} service is now in progress.',
          NotificationEntity.typeBooking,
        );
      case BookingStatus.completed:
        return (
          'Service Completed',
          '${b.workerName} has completed your job. Please rate your experience.',
          NotificationEntity.typeBooking,
        );
      case BookingStatus.cancelled:
        return (
          'Booking Cancelled',
          '${b.customerName} cancelled booking #${b.code}.',
          NotificationEntity.typeCancel,
        );
      default:
        return (
          'Booking Updated',
          'Booking #${b.code} is now ${BookingStatus.label(status)}.',
          NotificationEntity.typeBooking,
        );
    }
  }
}

class MarkBookingReviewed {
  final BookingRepository _repo;
  MarkBookingReviewed(this._repo);
  Future<void> call(String bookingId) => _repo.markReviewed(bookingId);
}

const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

String _shortDate(DateTime d) => '${_months[d.month - 1]} ${d.day}';
