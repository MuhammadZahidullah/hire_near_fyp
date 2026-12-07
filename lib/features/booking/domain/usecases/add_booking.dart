import 'package:hire_near_fyp/features/booking/domain/entities/booking_entity.dart';
import 'package:hire_near_fyp/features/booking/domain/repositories/booking_repository.dart';

class AddBooking {
  final BookingRepository _repository;
  AddBooking(this._repository);

  Future<BookingEntity?> call(BookingEntity booking) =>
      _repository.addBooking(booking);
}
