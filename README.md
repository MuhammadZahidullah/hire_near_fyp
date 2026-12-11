# HireNear

**Find • Book • Hire** — a Flutter marketplace app that connects customers with
nearby skilled workers such as electricians, plumbers, carpenters, painters and
mechanics.

Final Year Project, BS Software Engineering, University of Swat.

## Features

**Customers**
- Browse categories, popular and nearby professionals, search and sort
- Worker profiles with services, prices, ratings and reviews
- Book a worker, track the booking status live, cancel, rate and review
- Chat with workers: text, location and voice messages
- Saved workers, notifications, profile and settings

**Workers**
- Required onboarding: profession, experience, city, price and services
- Dashboard with availability (online/offline) and new booking requests
- Accept, reject, start and complete jobs
- Earnings and wallet history
- Switch between worker and customer mode on one account

## Tech stack

- Flutter (Dart 3.8), Provider (MVVM)
- Firebase Authentication, Cloud Firestore (live streams)
- Clean Architecture, feature-first: each feature has `data`, `domain` and
  `presentation` layers. See [ARCHITECTURE.md](ARCHITECTURE.md).
- Voice notes: `record` + `audioplayers`, stored in Firestore (no Storage
  needed, works on the free Spark plan)

## Getting started

```bash
flutter pub get
flutter run
```

Firebase is already configured (`android/app/google-services.json`, project
`hirenear-b6a2d`). Firestore security rules are in `firestore.rules`; see
[FIREBASE_SETUP.md](FIREBASE_SETUP.md) for publishing them.

Run the tests:

```bash
flutter test
```

## App icon and splash

The sources are in `assets/branding/`. After changing them:

```bash
dart run flutter_launcher_icons
dart run flutter_native_splash:create
```

## Release build (Play Store)

The Android application ID is `com.hirenear.app`.

Release signing reads `android/key.properties`, which is **not** committed:

```properties
storePassword=...
keyPassword=...
keyAlias=upload
storeFile=C:/path/to/upload-keystore.jks
```

Without that file, release builds are signed with the debug key so
`flutter run --release` still works. Then:

```bash
flutter build appbundle --release
```

## Team

- **Muhammad Zahidullah Khan** — [GitHub](https://github.com/MuhammadZahidullah) ·
  [LinkedIn](https://www.linkedin.com/in/muhammadzahidullah)
- **Ashfaq Khan** — [LinkedIn](https://www.linkedin.com/in/ashfaq-khan-b93759357)
