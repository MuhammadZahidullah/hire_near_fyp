import 'package:hire_near_fyp/features/booking/domain/entities/booking_entity.dart';
import 'package:hire_near_fyp/features/booking/domain/repositories/booking_repository.dart';

class GetAllBookings {
  final BookingRepository _repository;
  GetAllBookings(this._repository);

  Future<List<BookingEntity>> call() => _repository.getAllBookings();
}
