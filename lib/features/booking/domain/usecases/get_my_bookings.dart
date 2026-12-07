import 'package:hire_near_fyp/features/booking/domain/entities/booking_entity.dart';
import 'package:hire_near_fyp/features/booking/domain/repositories/booking_repository.dart';

class GetMyBookings {
  final BookingRepository _repository;
  GetMyBookings(this._repository);

  Future<List<BookingEntity>?> call() => _repository.getMyBookings();
}
