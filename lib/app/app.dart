import 'package:flutter/material.dart';
import 'package:hire_near_fyp/app/app_providers.dart';
import 'package:hire_near_fyp/core/di/injection_container.dart';
import 'package:hire_near_fyp/core/theme/app_theme.dart';
import 'package:hire_near_fyp/features/splash/presentation/screens/splash_screen.dart';
import 'package:provider/provider.dart';

class MyApp extends StatelessWidget {
  final InjectionContainer di;
  const MyApp({super.key, required this.di});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: buildAppProviders(di),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        // Keep the light look until the screens are moved onto the theme.
        themeMode: ThemeMode.light,
        // Very large phone font sizes break the layouts, so cap text
        // scaling at 115%. Smaller settings are left as they are.
        builder: (context, child) {
          final media = MediaQuery.of(context);
          return MediaQuery(
            data: media.copyWith(
              textScaler: media.textScaler.clamp(maxScaleFactor: 1.15),
            ),
            child: child!,
          );
        },
        home: const SplashScreen(),
      ),
    );
  }
}
