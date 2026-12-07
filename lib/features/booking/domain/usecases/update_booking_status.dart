import 'package:hire_near_fyp/features/booking/domain/repositories/booking_repository.dart';

class UpdateBookingStatus {
  final BookingRepository _repository;
  UpdateBookingStatus(this._repository);

  Future<void> call(String bookingDocId, String status) =>
      _repository.updateStatus(bookingDocId, status);
}
