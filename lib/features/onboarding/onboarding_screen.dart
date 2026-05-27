import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_typography.dart';
import '../auth/login_screen.dart';

// ─── Slide data model ───

class _SlideData {
  final Color backgroundColor;
  final String label;
  final String heading;
  final String subtext;

  const _SlideData({
    required this.backgroundColor,
    required this.label,
    required this.heading,
    required this.subtext,
  });
}

const List<_SlideData> _slides = [
  _SlideData(
    backgroundColor: Color(0xFF2A2A2A),
    label: '01 / 03',
    heading: 'Dress with intention.',
    subtext: 'Curated fashion for the modern individual.',
  ),
  _SlideData(
    backgroundColor: Color(0xFF3A3530),
    label: '02 / 03',
    heading: 'Style is a language.',
    subtext: 'Discover looks that speak before you do.',
  ),
  _SlideData(
    backgroundColor: Color(0xFF2E2820),
    label: '03 / 03',
    heading: 'Less is luxury.',
    subtext: 'Premium fashion. Accessible to all.',
  ),
];

// ─── Onboarding Screen ───

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen>
    with TickerProviderStateMixin {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  // Button fade-in animation for the last slide
  late final AnimationController _buttonFadeController;
  late final Animation<double> _buttonOpacity;

  @override
  void initState() {
    super.initState();
    _buttonFadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _buttonOpacity = CurvedAnimation(
      parent: _buttonFadeController,
      curve: Curves.easeIn,
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    _buttonFadeController.dispose();
    super.dispose();
  }

  void _onPageChanged(int index) {
    setState(() => _currentPage = index);

    if (index == _slides.length - 1) {
      _buttonFadeController.forward();
    } else {
      _buttonFadeController.reverse();
    }
  }

  void _navigateToLogin() {
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            const LoginScreen(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
        transitionDuration: const Duration(milliseconds: 500),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    return Scaffold(
      backgroundColor: AppColors.matteBlack,
      body: Stack(
        children: [
          // ─── Page View ───
          PageView.builder(
            controller: _pageController,
            onPageChanged: _onPageChanged,
            physics: const ClampingScrollPhysics(),
            itemCount: _slides.length,
            itemBuilder: (context, index) {
              return _OnboardingSlide(data: _slides[index]);
            },
          ),

          // ─── Bottom controls: dots + button ───
          Positioned(
            left: 0,
            right: 0,
            bottom: bottomPadding + 32,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Get Started button (slide 3 only)
                FadeTransition(
                  opacity: _buttonOpacity,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32.0),
                    child: SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: TextButton(
                        onPressed: _currentPage == _slides.length - 1
                            ? _navigateToLogin
                            : null,
                        style: TextButton.styleFrom(
                          backgroundColor: AppColors.matteBlack,
                          shape: const RoundedRectangleBorder(
                            borderRadius: BorderRadius.zero,
                            side: BorderSide(
                              color: AppColors.softWhite,
                              width: 0.5,
                            ),
                          ),
                          splashFactory: NoSplash.splashFactory,
                        ),
                        child: Text(
                          'GET STARTED',
                          style: AppTypography.button.copyWith(
                            letterSpacing: 4.0,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 28),

                // Dot indicator
                _DotIndicator(
                  count: _slides.length,
                  currentIndex: _currentPage,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Single Onboarding Slide ───

class _OnboardingSlide extends StatelessWidget {
  final _SlideData data;

  const _OnboardingSlide({required this.data});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: data.backgroundColor,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // ─── Subtle bottom gradient for text readability ───
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: MediaQuery.of(context).size.height * 0.55,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    data.backgroundColor.withValues(alpha: 0.6),
                    data.backgroundColor,
                  ],
                  stops: const [0.0, 0.4, 1.0],
                ),
              ),
            ),
          ),

          // ─── Label at top center ───
          Positioned(
            top: MediaQuery.of(context).padding.top + 40,
            left: 0,
            right: 0,
            child: Center(
              child: Text(
                data.label,
                style: AppTypography.label.copyWith(
                  fontSize: 10,
                  letterSpacing: 3.0,
                  color: AppColors.mutedNeutral.withValues(alpha: 0.7),
                ),
              ),
            ),
          ),

          // ─── Text content at bottom ───
          Positioned(
            left: 32,
            right: 32,
            bottom: MediaQuery.of(context).size.height * 0.22,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Thin editorial separator line
                Container(
                  width: 40,
                  height: 0.5,
                  color: AppColors.softWhite.withValues(alpha: 0.25),
                ),
                const SizedBox(height: 24),

                // Heading
                Text(
                  data.heading,
                  style: AppTypography.display.copyWith(
                    fontSize: 38,
                    color: AppColors.softWhite,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 14),

                // Subtext
                Text(
                  data.subtext,
                  style: AppTypography.body.copyWith(
                    fontSize: 13,
                    color: AppColors.mutedNeutral,
                    height: 1.5,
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

// ─── Custom Dot Indicator ───

class _DotIndicator extends StatelessWidget {
  final int count;
  final int currentIndex;

  const _DotIndicator({
    required this.count,
    required this.currentIndex,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(count, (index) {
        final isActive = index == currentIndex;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeInOut,
          margin: const EdgeInsets.symmetric(horizontal: 4.0),
          width: isActive ? 24.0 : 6.0,
          height: 6.0,
          decoration: BoxDecoration(
            color: isActive
                ? AppColors.softWhite
                : AppColors.mutedNeutral.withValues(alpha: 0.4),
            borderRadius: BorderRadius.circular(isActive ? 3.0 : 3.0),
          ),
        );
      }),
    );
  }
}
