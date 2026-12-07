import 'package:hire_near_fyp/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:hire_near_fyp/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:hire_near_fyp/features/auth/domain/repositories/auth_repository.dart';
import 'package:hire_near_fyp/features/booking/data/datasources/booking_remote_data_source.dart';
import 'package:hire_near_fyp/features/booking/data/repositories/booking_repository_impl.dart';
import 'package:hire_near_fyp/features/booking/domain/repositories/booking_repository.dart';

/// Builds the data layer once and hands out repositories.
///
/// This is the only file that picks concrete implementations. To move a
/// feature off Firebase, change the line that builds its repository here.
class InjectionContainer {
  final AuthRepository authRepository;
  final BookingRepository bookingRepository;

  InjectionContainer._({
    required this.authRepository,
    required this.bookingRepository,
  });

  /// Call after `Firebase.initializeApp()`.
  factory InjectionContainer.firebase() {
    return InjectionContainer._(
      authRepository: AuthRepositoryImpl(AuthRemoteDataSource()),
      bookingRepository: BookingRepositoryImpl(BookingRemoteDataSource()),
    );
  }
}
