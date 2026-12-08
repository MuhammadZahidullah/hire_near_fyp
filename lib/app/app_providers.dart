import 'package:hire_near_fyp/core/di/injection_container.dart';
import 'package:hire_near_fyp/features/auth/domain/usecases/become_worker.dart';
import 'package:hire_near_fyp/features/auth/domain/usecases/get_current_user.dart';
import 'package:hire_near_fyp/features/auth/domain/usecases/login_user.dart';
import 'package:hire_near_fyp/features/auth/domain/usecases/logout_user.dart';
import 'package:hire_near_fyp/features/auth/domain/usecases/register_user.dart';
import 'package:hire_near_fyp/features/auth/domain/usecases/send_password_reset.dart';
import 'package:hire_near_fyp/features/auth/presentation/viewmodels/auth_view_model.dart';
import 'package:hire_near_fyp/features/booking/domain/usecases/booking_usecases.dart';
import 'package:hire_near_fyp/features/booking/presentation/viewmodels/booking_view_model.dart';
import 'package:hire_near_fyp/features/chat/domain/usecases/chat_usecases.dart';
import 'package:hire_near_fyp/features/chat/presentation/viewmodels/chat_view_model.dart';
import 'package:hire_near_fyp/features/home/presentation/viewmodels/worker_directory_view_model.dart';
import 'package:hire_near_fyp/features/notifications/domain/usecases/notification_usecases.dart';
import 'package:hire_near_fyp/features/notifications/presentation/viewmodels/notification_view_model.dart';
import 'package:hire_near_fyp/features/profile/domain/usecases/user_usecases.dart';
import 'package:hire_near_fyp/features/profile/presentation/viewmodels/profile_view_model.dart';
import 'package:hire_near_fyp/features/review/domain/usecases/review_usecases.dart';
import 'package:hire_near_fyp/features/review/presentation/viewmodels/review_view_model.dart';
import 'package:hire_near_fyp/features/wallet/domain/usecases/wallet_usecases.dart';
import 'package:hire_near_fyp/features/wallet/presentation/viewmodels/wallet_view_model.dart';
import 'package:hire_near_fyp/features/worker/presentation/viewmodels/worker_dashboard_view_model.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

/// Every app-wide view model, wired to its use cases.
List<SingleChildWidget> buildAppProviders(InjectionContainer di) {
  final auth = di.authRepository;
  final users = di.userRepository;
  final bookings = di.bookingRepository;
  final chats = di.chatRepository;
  final notifications = di.notificationRepository;
  final reviews = di.reviewRepository;
  final wallet = di.walletRepository;

  final changeStatus = ChangeBookingStatus(
    bookings,
    notifications,
    wallet,
    users,
  );

  return [
    ChangeNotifierProvider(
      create: (_) => AuthViewModel(
        loginUser: LoginUser(auth),
        registerUser: RegisterUser(auth),
        logoutUser: LogoutUser(auth),
        getCurrentUser: GetCurrentUser(auth),
        becomeWorker: BecomeWorker(auth),
        sendPasswordReset: SendPasswordReset(auth),
      ),
    ),
    ChangeNotifierProvider(
      create: (_) => ProfileViewModel(
        getCurrentUser: GetCurrentUser(auth),
        watchUser: WatchUser(users),
        updatePersonalInfo: UpdatePersonalInfo(users),
        saveWorkerProfile: SaveWorkerProfile(users),
        switchRole: SwitchRole(users),
        setOnline: SetOnline(users),
        setAvailability: SetAvailability(users),
        setFavorite: SetFavorite(users),
        updateSettings: UpdateSettings(users),
      ),
    ),
    ChangeNotifierProvider(
      create: (_) => WorkerDirectoryViewModel(
        watchWorkers: WatchWorkers(users),
        watchUser: WatchUser(users),
      ),
    ),
    ChangeNotifierProvider(
      create: (_) => BookingViewModel(
        watchBookings: WatchCustomerBookings(bookings),
        watchBooking: WatchBooking(bookings),
        createBooking: CreateBooking(bookings, notifications),
        changeStatus: changeStatus,
      ),
    ),
    ChangeNotifierProvider(
      create: (_) => WorkerDashboardViewModel(
        watchBookings: WatchWorkerBookings(bookings),
        changeStatus: changeStatus,
      ),
    ),
    ChangeNotifierProvider(
      create: (_) => ChatViewModel(
        watchChats: WatchChats(chats),
        watchChat: WatchChat(chats),
        watchMessages: WatchMessages(chats),
        openChat: OpenChat(chats),
        sendMessage: SendMessage(chats),
        markRead: MarkChatRead(chats),
      ),
    ),
    ChangeNotifierProvider(
      create: (_) => NotificationViewModel(
        watch: WatchNotifications(notifications),
        markRead: MarkNotificationRead(notifications),
        markAllRead: MarkAllNotificationsRead(notifications),
      ),
    ),
    ChangeNotifierProvider(
      create: (_) => ReviewViewModel(
        watchReviews: WatchWorkerReviews(reviews),
        addReview: AddReview(reviews),
        markHelpful: MarkReviewHelpful(reviews),
        markBookingReviewed: MarkBookingReviewed(bookings),
      ),
    ),
    ChangeNotifierProvider(
      create: (_) => WalletViewModel(
        watch: WatchTransactions(wallet),
        requestWithdrawal: RequestWithdrawal(wallet),
      ),
    ),
  ];
}
