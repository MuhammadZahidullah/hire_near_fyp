# Hire Near architecture

Hire Near uses **Clean Architecture** with **MVVM** in the presentation layer and
**Provider** for state. All data lives in **Cloud Firestore** and updates live
(Firestore streams), so a booking accepted on the worker's phone shows up on the
customer's phone straight away.

```
lib/
  main.dart                 Starts Firebase, builds the DI container, runs the app
  app/
    app.dart                MaterialApp + theme
    app_providers.dart      Creates every view model and gives it its use cases
    session.dart            Starts/stops the live listeners, log out, role routing
  core/                     Shared by all features
    theme/                  app_colors.dart, hn_text.dart (Poppins), app_theme.dart
    widgets/                hn_widgets.dart (cards, buttons, chips...), hn_avatar,
                            hn_logo, hn_background
    constants/              Firestore collection names, booking statuses,
                            service categories, worker options (cities...)
    utils/                  formatters.dart (PKR, dates), contact_launcher.dart
    di/                     injection_container.dart: picks the repository implementations
  features/<feature>/
    data/                   Talks to Firebase
      datasources/          Raw Firestore / Auth calls
      models/               Convert entities to and from Firestore maps
      repositories/         Implement the domain repository interfaces
    domain/                 Pure Dart, no Flutter or Firebase
      entities/             The app's data classes
      repositories/         Interfaces the data layer implements
      usecases/             One class per action (CreateBooking, SendMessage, ...)
    presentation/
      screens/              Pages
      widgets/              Widgets used only by this feature
      viewmodels/           ChangeNotifier view models (MVVM)
```

## Features

| Feature | What it does | Firestore |
|---|---|---|
| `auth` | Choose role, sign up, sign in, OTP screen, forgot password | `users` |
| `profile` | Own profile, settings, saved workers, personal info | `users` |
| `home` | Customer home, categories, search, worker list, worker profile | `users` (workers) |
| `booking` | Booking form, request sent, My Bookings, live tracking | `bookings` |
| `chat` | Message list and chat | `chats`, `chats/{id}/messages` |
| `notifications` | Notification list and detail | `notifications` |
| `review` | Ratings & reviews, rate a worker | `reviews` |
| `wallet` | Worker earnings, withdrawals, transaction history | `transactions` |
| `worker` | Worker app: dashboard, bookings, profile | - |
| `become_worker` | "Become a Professional" / edit work profile | `users` |
| `splash` | Restores the session and opens the right app | - |

A user is a **customer**, a **worker**, or both. Workers are `users` documents
with `isWorker: true`. `activeRole` (`user` or `worker`) decides which app opens:
`MainScreen` (Home, Bookings, Messages, Profile) or `WorkerShell` (Dashboard,
Bookings, Earnings, Profile). Users can switch from Settings.

## Rules

1. **Screens talk only to view models.** Never import Firebase in a screen or widget.
2. **View models call use cases**, never Firebase.
3. **Only `data/` imports Firebase.** Swapping the backend means writing a new
   repository implementation and changing one line in `core/di/injection_container.dart`.
4. **Colours and text come from `core/theme/`.** Use `AppColors.authGreen` and
   `hnStyle(...)`, not `Color(0xFF...)`.
5. **Live data**: view models expose `start(uid)` / `stop()`. `app/session.dart`
   calls them all when a user signs in and out.
6. **No Firestore indexes needed**: queries use one `where` and are sorted in the
   repository.

## A booking, start to finish

1. Customer sends a request -> `CreateBooking` saves it (`pending`) and notifies the worker.
2. Worker taps Accept / Decline -> `ChangeBookingStatus` updates it and notifies the customer.
3. Worker taps Start Journey -> Start Service -> Mark Completed
   (`onTheWay` -> `inProgress` -> `completed`). On completion the payment is added
   to the worker's wallet (`transactions`) and `jobsCompleted` goes up.
4. Customer rates the worker -> `AddReview` saves the review and updates the
   worker's `rating` and `reviewCount` in one transaction.

## Adding a new feature

1. Add an entity in `domain/entities/` and a repository interface in `domain/repositories/`.
2. Add one use case per action in `domain/usecases/`.
3. Implement the repository in `data/` (data source + model + repository impl).
4. Register the repository in `injection_container.dart`.
5. Add a view model in `presentation/viewmodels/` and register it in `app/app_providers.dart`.
6. Build the screen with `context.watch<YourViewModel>()`.

## Not built yet

Photo uploads (profile, portfolio, CNIC, chat images), phone OTP, social sign-in,
live map, video calls, online payments and dark mode show "coming soon".
Calls open the phone dialer. Withdrawals are saved as "Processing" requests.
