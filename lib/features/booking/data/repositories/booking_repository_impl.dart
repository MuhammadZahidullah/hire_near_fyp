import 'package:hire_near_fyp/features/booking/data/datasources/booking_remote_data_source.dart';
import 'package:hire_near_fyp/features/booking/data/models/booking_model.dart';
import 'package:hire_near_fyp/features/booking/domain/entities/booking_entity.dart';
import 'package:hire_near_fyp/features/booking/domain/repositories/booking_repository.dart';

class BookingRepositoryImpl implements BookingRepository {
  final BookingRemoteDataSource _remote;

  BookingRepositoryImpl(this._remote);

  @override
  Future<BookingEntity> createBooking(BookingEntity booking) async {
    final id = await _remote.add(BookingModel.toMap(booking));
    return booking.copyWith(id: id);
  }

  Stream<List<BookingEntity>> _list(String field, String uid) =>
      _remote.watchWhere(field, uid).map((snap) {
        final list = [
          for (final doc in snap.docs)
            BookingModel.fromMap(doc.data(), docId: doc.id),
        ];
        // Newest first. Sorting here means Firestore needs no extra index.
        list.sort(
          (a, b) => (b.createdAt ?? b.date).compareTo(a.createdAt ?? a.date),
        );
        return list;
      });

  @override
  Stream<List<BookingEntity>> watchCustomerBookings(String uid) =>
      _list('customerId', uid);

  @override
  Stream<List<BookingEntity>> watchWorkerBookings(String uid) =>
      _list('workerId', uid);

  @override
  Stream<BookingEntity?> watchBooking(String bookingId) =>
      _remote.watch(bookingId).map(
        (doc) => doc.exists
            ? BookingModel.fromMap(doc.data()!, docId: doc.id)
            : null,
      );

  @override
  Future<void> updateStatus(String bookingId, String status) => _remote.update(
    bookingId,
    {'status': status},
    timeField: BookingModel.timeFieldFor(status),
  );

  @override
  Future<void> markReviewed(String bookingId) =>
      _remote.update(bookingId, {'reviewed': true});
}
