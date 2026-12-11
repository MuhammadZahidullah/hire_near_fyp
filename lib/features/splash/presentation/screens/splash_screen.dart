import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hire_near_fyp/app/session.dart';
import 'package:hire_near_fyp/core/theme/app_colors.dart';
import 'package:hire_near_fyp/core/theme/hn_text.dart';
import 'package:hire_near_fyp/features/auth/presentation/screens/role_selection_screen.dart';
import 'package:hire_near_fyp/features/auth/presentation/viewmodels/auth_view_model.dart';
import 'package:hire_near_fyp/features/onboarding/data/onboarding_storage.dart';
import 'package:hire_near_fyp/features/onboarding/presentation/screens/onboarding_screen.dart';
import 'package:provider/provider.dart';

/// Brand screen: the green HN logo on white. The logo sits exactly where the native splash
/// draws it (same image, same 256 px box, centred), so the hand-over from
/// Android's splash to Flutter is seamless; the name then fades in below.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _intro = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..forward();

  @override
  void initState() {
    super.initState();
    _route();
  }

  @override
  void dispose() {
    _intro.dispose();
    super.dispose();
  }

  Future<void> _route() async {
    final auth = context.read<AuthViewModel>();
    // Check sign-in while the animation plays, but show the brand for at
    // least 1.8 s so it never just flashes.
    final results = await Future.wait<Object?>([
      Future.delayed(const Duration(milliseconds: 1800)),
      auth.checkAuthState().catchError((Object e) {
        debugPrint('Auth check failed: $e');
      }),
      OnboardingStorage.isDone(),
    ]);
    if (!mounted) return;
    final onboardingDone = results[2] == true;

    if (auth.isLoggedIn) {
      goHome(context, auth.currentUser?.activeRole);
      return;
    }
    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 450),
        pageBuilder: (_, _, _) => onboardingDone
            ? const RoleSelectionScreen()
            : const OnboardingScreen(),
        transitionsBuilder: (_, animation, _, child) =>
            FadeTransition(opacity: animation, child: child),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final fade = CurvedAnimation(parent: _intro, curve: Curves.easeOut);
    final slide = Tween(
      begin: const Offset(0, 0.25),
      end: Offset.zero,
    ).animate(fade);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: Colors.white,
      ),
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Stack(
          children: [
            // Soft rings in the corners.
            const Positioned(top: -90, right: -70, child: _Ring(size: 260)),
            const Positioned(bottom: -120, left: -90, child: _Ring(size: 320)),
            Center(
              child: Image.asset(
                'assets/images/hn_splash_mark.png',
                width: 256,
                height: 256,
              ),
            ),
            Align(
              alignment: Alignment.center,
              child: Padding(
                padding: const EdgeInsets.only(top: 230),
                child: FadeTransition(
                  opacity: fade,
                  child: SlideTransition(
                    position: slide,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        RichText(
                          text: TextSpan(
                            style: hnStyle(
                              38,
                              weight: FontWeight.w800,
                              color: AppColors.authNavy,
                              height: 1.1,
                            ),
                            children: const [
                              TextSpan(text: 'Hire'),
                              TextSpan(
                                text: 'Near',
                                style: TextStyle(color: AppColors.authGreen),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Find  •  Book  •  Hire',
                          style: hnStyle(
                            15,
                            weight: FontWeight.w500,
                            color: AppColors.authGreenDark,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 40 + MediaQuery.paddingOf(context).bottom,
              child: FadeTransition(
                opacity: fade,
                child: Column(
                  children: [
                    SizedBox(
                      width: 26,
                      height: 26,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: AppColors.authGreen,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'Skilled workers near you',
                      style: hnStyle(
                        13,
                        color: Colors.black45,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Ring extends StatelessWidget {
  final double size;
  const _Ring({required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: AppColors.authGreenMint,
          width: 34,
        ),
      ),
    );
  }
}
