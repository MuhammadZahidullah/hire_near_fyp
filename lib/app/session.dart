import 'package:flutter/material.dart';
import 'package:hire_near_fyp/features/auth/presentation/screens/role_selection_screen.dart';
import 'package:hire_near_fyp/features/auth/presentation/viewmodels/auth_view_model.dart';
import 'package:hire_near_fyp/features/booking/presentation/viewmodels/booking_view_model.dart';
import 'package:hire_near_fyp/features/chat/presentation/viewmodels/chat_view_model.dart';
import 'package:hire_near_fyp/features/home/presentation/screens/main_screen.dart';
import 'package:hire_near_fyp/features/home/presentation/viewmodels/worker_directory_view_model.dart';
import 'package:hire_near_fyp/features/notifications/presentation/viewmodels/notification_view_model.dart';
import 'package:hire_near_fyp/features/profile/presentation/viewmodels/profile_view_model.dart';
import 'package:hire_near_fyp/features/wallet/presentation/viewmodels/wallet_view_model.dart';
import 'package:hire_near_fyp/features/worker/presentation/screens/worker_shell.dart';
import 'package:hire_near_fyp/features/worker/presentation/viewmodels/worker_dashboard_view_model.dart';
import 'package:provider/provider.dart';

/// Starts every live Firestore listener for the signed-in user [uid].
void startSession(BuildContext context, String uid) {
  context.read<ProfileViewModel>().start(uid);
  context.read<WorkerDirectoryViewModel>().start(uid);
  context.read<BookingViewModel>().start(uid);
  context.read<WorkerDashboardViewModel>().start(uid);
  context.read<ChatViewModel>().start(uid);
  context.read<NotificationViewModel>().start(uid);
  context.read<WalletViewModel>().start(uid);
}

/// Stops the listeners, signs out and goes back to Choose Your Role.
Future<void> logOut(BuildContext context) async {
  final navigator = Navigator.of(context);
  final auth = context.read<AuthViewModel>();
  final profile = context.read<ProfileViewModel>();
  if (profile.user?.isWorker == true) {
    await profile.setOnline(false);
  }
  if (!context.mounted) return;
  context.read<WorkerDirectoryViewModel>().stop();
  context.read<BookingViewModel>().stop();
  context.read<WorkerDashboardViewModel>().stop();
  context.read<ChatViewModel>().stop();
  context.read<NotificationViewModel>().stop();
  context.read<WalletViewModel>().stop();
  profile.stop();
  await auth.logout();
  navigator.pushAndRemoveUntil(
    MaterialPageRoute(builder: (_) => const RoleSelectionScreen()),
    (_) => false,
  );
}

/// The home screen for [activeRole]: the worker dashboard or the
/// customer app.
Widget homeForRole(String? activeRole) =>
    activeRole == 'worker' ? const WorkerShell() : const MainScreen();

/// Replaces everything with the right home screen for [activeRole].
void goHome(BuildContext context, String? activeRole) {
  Navigator.of(context).pushAndRemoveUntil(
    MaterialPageRoute(builder: (_) => homeForRole(activeRole)),
    (_) => false,
  );
}

/// Shows a confirmation, then logs out.
Future<void> confirmLogOut(BuildContext context) async {
  final yes = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Log out?'),
      content: const Text('You will need to sign in again.'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: const Text('Log Out', style: TextStyle(color: Colors.red)),
        ),
      ],
    ),
  );
  if (yes == true && context.mounted) await logOut(context);
}
