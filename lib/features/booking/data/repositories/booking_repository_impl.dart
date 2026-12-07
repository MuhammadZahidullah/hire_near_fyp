import 'package:hire_near_fyp/features/booking/data/datasources/booking_remote_data_source.dart';
import 'package:hire_near_fyp/features/booking/data/models/booking_model.dart';
import 'package:hire_near_fyp/features/booking/domain/entities/booking_entity.dart';
import 'package:hire_near_fyp/features/booking/domain/repositories/booking_repository.dart';

class BookingRepositoryImpl implements BookingRepository {
  final BookingRemoteDataSource _remote;

  BookingRepositoryImpl(this._remote);

  @override
  Future<BookingEntity?> addBooking(BookingEntity booking) async {
    final uid = _remote.currentUid;
    if (uid == null) return null;

    final docId = await _remote.add({
      'id': booking.id,
      'userId': uid,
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
    });
    return booking.copyWith(firestoreId: docId);
  }

  @override
  Future<List<BookingEntity>?> getMyBookings() async {
    final uid = _remote.currentUid;
    if (uid == null) return null;

    final snapshot = await _remote.getForUser(uid);
    return [
      for (final doc in snapshot.docs)
        BookingModel.fromCustomerListMap(doc.data(), doc.id),
    ];
  }

  @override
  Future<List<BookingEntity>> getAllBookings() async {
    final snapshot = await _remote.getAll();
    return [
      for (final doc in snapshot.docs)
        BookingModel.fromMap(doc.data(), docId: doc.id),
    ];
  }

  @override
  Future<void> updateStatus(String bookingDocId, String status) =>
      _remote.updateStatus(bookingDocId, status);
}
