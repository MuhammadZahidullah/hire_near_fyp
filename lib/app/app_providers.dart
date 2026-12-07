import 'package:hire_near_fyp/core/di/injection_container.dart';
import 'package:hire_near_fyp/features/auth/domain/usecases/become_worker.dart';
import 'package:hire_near_fyp/features/auth/domain/usecases/get_current_user.dart';
import 'package:hire_near_fyp/features/auth/domain/usecases/login_user.dart';
import 'package:hire_near_fyp/features/auth/domain/usecases/logout_user.dart';
import 'package:hire_near_fyp/features/auth/domain/usecases/register_user.dart';
import 'package:hire_near_fyp/features/auth/presentation/viewmodels/auth_view_model.dart';
import 'package:hire_near_fyp/features/booking/domain/usecases/add_booking.dart';
import 'package:hire_near_fyp/features/booking/domain/usecases/get_all_bookings.dart';
import 'package:hire_near_fyp/features/booking/domain/usecases/get_my_bookings.dart';
import 'package:hire_near_fyp/features/booking/domain/usecases/update_booking_status.dart';
import 'package:hire_near_fyp/features/booking/presentation/viewmodels/booking_view_model.dart';
import 'package:hire_near_fyp/features/category/presentation/viewmodels/category_view_model.dart';
import 'package:hire_near_fyp/features/favorites/presentation/viewmodels/favorites_view_model.dart';
import 'package:hire_near_fyp/features/notifications/presentation/viewmodels/notification_view_model.dart';
import 'package:hire_near_fyp/features/profile/presentation/viewmodels/profile_view_model.dart';
import 'package:hire_near_fyp/features/review/presentation/viewmodels/review_view_model.dart';
import 'package:hire_near_fyp/features/search/presentation/viewmodels/search_view_model.dart';
import 'package:hire_near_fyp/features/worker/presentation/viewmodels/worker_dashboard_view_model.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

/// Every app-wide view model, wired to its use cases.
List<SingleChildWidget> buildAppProviders(InjectionContainer di) {
  final auth = di.authRepository;
  final bookings = di.bookingRepository;

  return [
    ChangeNotifierProvider(
      create: (_) => AuthViewModel(
        loginUser: LoginUser(auth),
        registerUser: RegisterUser(auth),
        logoutUser: LogoutUser(auth),
        getCurrentUser: GetCurrentUser(auth),
        becomeWorker: BecomeWorker(auth),
      ),
    ),
    ChangeNotifierProvider(
      create: (_) => ProfileViewModel(getCurrentUser: GetCurrentUser(auth)),
    ),
    ChangeNotifierProvider(
      create: (_) => BookingViewModel(
        addBooking: AddBooking(bookings),
        getMyBookings: GetMyBookings(bookings),
        updateBookingStatus: UpdateBookingStatus(bookings),
      ),
    ),
    ChangeNotifierProvider(create: (_) => SearchViewModel()),
    ChangeNotifierProvider(create: (_) => CategoryViewModel()),
    ChangeNotifierProvider(
      create: (_) => WorkerDashboardViewModel(
        getAllBookings: GetAllBookings(bookings),
        updateBookingStatus: UpdateBookingStatus(bookings),
      ),
    ),
    ChangeNotifierProvider(create: (_) => NotificationViewModel()),
    ChangeNotifierProvider(create: (_) => ReviewViewModel()),
    ChangeNotifierProvider(create: (_) => FavoritesViewModel()),
  ];
}
