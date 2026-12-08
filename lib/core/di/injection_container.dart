import 'package:hire_near_fyp/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:hire_near_fyp/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:hire_near_fyp/features/auth/domain/repositories/auth_repository.dart';
import 'package:hire_near_fyp/features/booking/data/datasources/booking_remote_data_source.dart';
import 'package:hire_near_fyp/features/booking/data/repositories/booking_repository_impl.dart';
import 'package:hire_near_fyp/features/booking/domain/repositories/booking_repository.dart';
import 'package:hire_near_fyp/features/chat/data/datasources/chat_remote_data_source.dart';
import 'package:hire_near_fyp/features/chat/data/repositories/chat_repository_impl.dart';
import 'package:hire_near_fyp/features/chat/domain/repositories/chat_repository.dart';
import 'package:hire_near_fyp/features/notifications/data/datasources/notification_remote_data_source.dart';
import 'package:hire_near_fyp/features/notifications/data/repositories/notification_repository_impl.dart';
import 'package:hire_near_fyp/features/notifications/domain/repositories/notification_repository.dart';
import 'package:hire_near_fyp/features/profile/data/datasources/user_remote_data_source.dart';
import 'package:hire_near_fyp/features/profile/data/repositories/user_repository_impl.dart';
import 'package:hire_near_fyp/features/profile/domain/repositories/user_repository.dart';
import 'package:hire_near_fyp/features/review/data/datasources/review_remote_data_source.dart';
import 'package:hire_near_fyp/features/review/data/repositories/review_repository_impl.dart';
import 'package:hire_near_fyp/features/review/domain/repositories/review_repository.dart';
import 'package:hire_near_fyp/features/wallet/data/datasources/wallet_remote_data_source.dart';
import 'package:hire_near_fyp/features/wallet/data/repositories/wallet_repository_impl.dart';
import 'package:hire_near_fyp/features/wallet/domain/repositories/wallet_repository.dart';

/// Builds the data layer once and hands out repositories.
///
/// This is the only file that picks concrete implementations. To move a
/// feature off Firebase, change the line that builds its repository here.
class InjectionContainer {
  final AuthRepository authRepository;
  final UserRepository userRepository;
  final BookingRepository bookingRepository;
  final ChatRepository chatRepository;
  final NotificationRepository notificationRepository;
  final ReviewRepository reviewRepository;
  final WalletRepository walletRepository;

  InjectionContainer._({
    required this.authRepository,
    required this.userRepository,
    required this.bookingRepository,
    required this.chatRepository,
    required this.notificationRepository,
    required this.reviewRepository,
    required this.walletRepository,
  });

  /// Call after `Firebase.initializeApp()`.
  factory InjectionContainer.firebase() {
    return InjectionContainer._(
      authRepository: AuthRepositoryImpl(AuthRemoteDataSource()),
      userRepository: UserRepositoryImpl(UserRemoteDataSource()),
      bookingRepository: BookingRepositoryImpl(BookingRemoteDataSource()),
      chatRepository: ChatRepositoryImpl(ChatRemoteDataSource()),
      notificationRepository: NotificationRepositoryImpl(
        NotificationRemoteDataSource(),
      ),
      reviewRepository: ReviewRepositoryImpl(ReviewRemoteDataSource()),
      walletRepository: WalletRepositoryImpl(WalletRemoteDataSource()),
    );
  }
}
