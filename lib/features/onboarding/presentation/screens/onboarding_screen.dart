import 'package:flutter/material.dart';
import 'package:hire_near_fyp/core/theme/app_colors.dart';
import 'package:hire_near_fyp/core/theme/hn_text.dart';
import 'package:hire_near_fyp/core/widgets/hn_widgets.dart';
import 'package:hire_near_fyp/features/auth/presentation/screens/role_selection_screen.dart';
import 'package:hire_near_fyp/features/onboarding/data/onboarding_storage.dart';

class _Page {
  final IconData icon;
  final String titleStart;
  final String titleGreen;
  final String body;
  final _Chip topChip;
  final _Chip bottomChip;

  const _Page({
    required this.icon,
    required this.titleStart,
    required this.titleGreen,
    required this.body,
    required this.topChip,
    required this.bottomChip,
  });
}

class _Chip {
  final IconData icon;
  final Color iconColor;
  final String text;
  const _Chip(this.icon, this.iconColor, this.text);
}

const _pages = [
  _Page(
    icon: Icons.location_on_rounded,
    titleStart: 'Find trusted pros ',
    titleGreen: 'near you',
    body:
        'Electricians, plumbers, carpenters and more. Real workers in '
        'your area, rated by real customers.',
    topChip: _Chip(Icons.star_rounded, AppColors.star, '4.9  Electrician'),
    bottomChip: _Chip(Icons.near_me_rounded, AppColors.authGreen, '1.2 km away'),
  ),
  _Page(
    icon: Icons.event_available_rounded,
    titleStart: 'Book in a ',
    titleGreen: 'few taps',
    body:
        'Pick a time, see the price up front and follow your booking '
        'from request to job done.',
    topChip: _Chip(Icons.check_circle_rounded, AppColors.authGreen, 'Booking accepted'),
    bottomChip: _Chip(Icons.payments_outlined, AppColors.authGreenDark, 'PKR 800 / hr'),
  ),
  _Page(
    icon: Icons.forum_rounded,
    titleStart: 'Chat, call and ',
    titleGreen: 'get it done',
    body:
        'Message your worker, send a voice note or call, then rate the '
        'job when it is finished.',
    topChip: _Chip(Icons.mic_rounded, AppColors.authGreen, 'Voice message  0:12'),
    bottomChip: _Chip(Icons.star_rounded, AppColors.star, 'Rated 5.0'),
  ),
];

/// Three intro pages shown once, on the first launch, before
/// Choose Your Role.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _controller = PageController();
  int _page = 0;

  bool get _isLast => _page == _pages.length - 1;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    await OnboardingStorage.markDone();
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const RoleSelectionScreen()),
    );
  }

  void _next() {
    if (_isLast) {
      _finish();
    } else {
      _controller.nextPage(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          Positioned(
            top: -70,
            right: -60,
            child: Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.authGreenMint.withValues(alpha: 0.9),
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 8, 0),
                  child: Row(
                    children: [
                      Image.asset('assets/images/hn_logo.png', height: 40),
                      const SizedBox(width: 8),
                      Text.rich(
                        TextSpan(
                          style: hnStyle(
                            22,
                            weight: FontWeight.w800,
                            color: AppColors.authNavy,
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
                      const Spacer(),
                      AnimatedOpacity(
                        opacity: _isLast ? 0 : 1,
                        duration: const Duration(milliseconds: 200),
                        child: TextButton(
                          onPressed: _isLast ? null : _finish,
                          style: TextButton.styleFrom(
                            foregroundColor: AppColors.authGreenDark,
                          ),
                          child: Text(
                            'Skip',
                            style: hnStyle(
                              16,
                              weight: FontWeight.w600,
                              color: AppColors.authGreenDark,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: PageView.builder(
                    controller: _controller,
                    itemCount: _pages.length,
                    onPageChanged: (i) => setState(() => _page = i),
                    itemBuilder: (_, i) => _PageBody(page: _pages[i]),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          for (var i = 0; i < _pages.length; i++)
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 250),
                              margin: const EdgeInsets.symmetric(horizontal: 4),
                              width: i == _page ? 26 : 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: i == _page
                                    ? AppColors.authGreen
                                    : AppColors.authGreenBorder,
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 22),
                      HnPrimaryButton(
                        label: _isLast ? 'Get Started' : 'Next',
                        trailingArrow: true,
                        onTap: _next,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PageBody extends StatelessWidget {
  final _Page page;
  const _PageBody({required this.page});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        // Shrink the picture on short phones so the text always fits.
        final art = (box.maxHeight * 0.55).clamp(180.0, 300.0).toDouble();
        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: box.maxHeight),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _Illustration(page: page, size: art),
                const SizedBox(height: 28),
                Text.rich(
                  TextSpan(
                    style: hnStyle(
                      26,
                      weight: FontWeight.w800,
                      color: AppColors.authNavy,
                      height: 1.2,
                    ),
                    children: [
                      TextSpan(text: page.titleStart),
                      TextSpan(
                        text: page.titleGreen,
                        style: const TextStyle(color: AppColors.authGreen),
                      ),
                    ],
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                Text(
                  page.body,
                  textAlign: TextAlign.center,
                  style: hnStyle(15, color: Colors.black54, height: 1.5),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Mint circles with a green icon in the middle and two small floating
/// cards, drawn with widgets so it stays sharp on every screen.
class _Illustration extends StatelessWidget {
  final _Page page;
  final double size;
  const _Illustration({required this.page, required this.size});

  @override
  Widget build(BuildContext context) {
    final inner = size * 0.42;
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: size,
            height: size,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.authGreenMint,
            ),
          ),
          Container(
            width: size * 0.7,
            height: size * 0.7,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
              border: Border.all(color: AppColors.authGreenBorder, width: 2),
            ),
          ),
          Container(
            width: inner,
            height: inner,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF22A35A), AppColors.authGreenDark],
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.authGreen.withValues(alpha: 0.35),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Icon(page.icon, color: Colors.white, size: inner * 0.5),
          ),
          Positioned(
            top: size * 0.10,
            right: 0,
            child: _FloatingChip(chip: page.topChip),
          ),
          Positioned(
            bottom: size * 0.12,
            left: 0,
            child: _FloatingChip(chip: page.bottomChip),
          ),
        ],
      ),
    );
  }
}

class _FloatingChip extends StatelessWidget {
  final _Chip chip;
  const _FloatingChip({required this.chip});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 8, 14, 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.authFieldBorder),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(chip.icon, size: 18, color: chip.iconColor),
          const SizedBox(width: 6),
          Text(
            chip.text,
            style: hnStyle(12.5, weight: FontWeight.w600, color: AppColors.authNavy),
          ),
        ],
      ),
    );
  }
}
