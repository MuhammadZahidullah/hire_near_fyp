# Hire Near architecture

Hire Near uses **Clean Architecture** with **MVVM** in the presentation layer and
**Provider** for state.

```
lib/
  main.dart                 Starts Firebase, builds the DI container, runs the app
  app/
    app.dart                MaterialApp + theme
    app_providers.dart      Creates every view model and gives it its use cases
  core/                     Shared by all features
    theme/                  app_colors.dart, app_text_styles.dart, app_theme.dart
    widgets/                Reusable widgets (search bar, buttons, snack bars)
    constants/              Firestore collection names, booking statuses
    error/                  Failure types (e.g. AuthFailure)
    di/                     injection_container.dart: picks the repository implementations
  features/<feature>/
    data/                   Talks to Firebase or local data
      datasources/          Raw Firebase/Firestore calls
      models/               Convert entities to and from Firestore maps
      repositories/         Implement the domain repository interfaces
    domain/                 Pure Dart, no Flutter or Firebase
      entities/             The app's data classes
      repositories/         Interfaces the data layer implements
      usecases/             One action each (LoginUser, AddBooking, ...)
    presentation/
      screens/              Pages
      widgets/              Widgets used only by this feature
      viewmodels/           ChangeNotifier view models (MVVM)
```

Features: `auth`, `splash`, `home`, `search`, `category`, `booking`, `chat`,
`profile`, `become_worker`, `worker`, `notifications`, `review`, `favorites`.
A feature only has the layers it needs. Features that still use dummy data
(home, category) have a local data source instead of Firebase.

## Rules

1. **Screens talk only to view models.** Never import Firebase in a screen or widget.
2. **View models call use cases**, never Firebase.
3. **Only `data/` imports Firebase.** Swapping the backend means writing a new
   repository implementation and changing one line in `core/di/injection_container.dart`.
4. **Colours and text styles come from `core/theme/`.** Use `AppColors.primary`,
   `AppTextStyles.screenTitle` or `Theme.of(context)`, not `Color(0xFF...)`.

## Adding a new feature

1. Add an entity in `domain/entities/` and a repository interface in `domain/repositories/`.
2. Add one use case per action in `domain/usecases/`.
3. Implement the repository in `data/` (data source + model + repository impl).
4. Register the repository in `injection_container.dart`.
5. Add a view model in `presentation/viewmodels/` and register it in `app/app_providers.dart`.
6. Build the screen with `context.watch<YourViewModel>()`.

## Theme

`AppTheme.light` is the current look. `AppTheme.dark` exists but is not switched
on (`themeMode: ThemeMode.light` in `app/app.dart`), because many widgets still
hardcode light colours like `Colors.white`. Move those onto the theme first.
