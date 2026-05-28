import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_typography.dart';
import '../auth/providers/auth_provider.dart';
import '../home/home_screen.dart';
import '../onboarding/onboarding_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  // ─── Animation controllers ───

  late final AnimationController _monogramController;
  late final AnimationController _wordmarkController;
  late final AnimationController _taglineController;
  late final AnimationController _fadeOutController;

  // ─── Fade animations ───

  late final Animation<double> _monogramOpacity;
  late final Animation<double> _wordmarkOpacity;
  late final Animation<double> _taglineOpacity;
  late final Animation<double> _fadeOutOpacity;

  // ─── Drift animations (subtle upward movement) ───

  late final Animation<Offset> _monogramDrift;
  late final Animation<Offset> _wordmarkDrift;
  late final Animation<Offset> _taglineDrift;

  @override
  void initState() {
    super.initState();
    _initAnimations();
    _startSequence();
  }

  void _initAnimations() {
    // Element 1 — FF Monogram: slow fade-in with upward drift
    _monogramController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );
    _monogramOpacity = CurvedAnimation(
      parent: _monogramController,
      curve: Curves.easeIn,
    );
    _monogramDrift = Tween<Offset>(
      begin: const Offset(0.0, 0.08),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _monogramController,
      curve: Curves.easeOut,
    ));

    // Element 2 — FLEEKFIT wordmark: slow fade-in with upward drift
    _wordmarkController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _wordmarkOpacity = CurvedAnimation(
      parent: _wordmarkController,
      curve: Curves.easeIn,
    );
    _wordmarkDrift = Tween<Offset>(
      begin: const Offset(0.0, 0.12),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _wordmarkController,
      curve: Curves.easeOut,
    ));

    // Element 3 — Tagline: even slower fade-in, final reveal
    _taglineController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    );
    _taglineOpacity = CurvedAnimation(
      parent: _taglineController,
      curve: Curves.easeIn,
    );
    _taglineDrift = Tween<Offset>(
      begin: const Offset(0.0, 0.15),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _taglineController,
      curve: Curves.easeOut,
    ));

    // Full-screen fade-out
    _fadeOutController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fadeOutOpacity = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _fadeOutController,
        curve: Curves.easeIn,
      ),
    );
  }

  Future<void> _startSequence() async {
    // Brief initial pause before anything appears
    await Future.delayed(const Duration(milliseconds: 600));

    // Element 1 — Monogram fades in
    _monogramController.forward();
    await Future.delayed(const Duration(milliseconds: 1000));

    // Element 2 — Wordmark fades in after a pause
    _wordmarkController.forward();
    await Future.delayed(const Duration(milliseconds: 1000));

    // Element 3 — Tagline fades in last
    _taglineController.forward();

    // Wait for tagline animation to complete, then hold
    await Future.delayed(const Duration(milliseconds: 2200));

    // Fade out the entire screen
    _fadeOutController.forward();
    await Future.delayed(const Duration(milliseconds: 900));

    // Navigate based on auth state
    if (mounted) {
      _navigateBasedOnAuth();
    }
  }

  void _navigateBasedOnAuth() {
    final authProvider = context.read<AuthProvider>();

    Widget destination;
    if (authProvider.isLoggedIn) {
      // User has an active session — go directly to Home
      destination = const HomeScreen();
    } else {
      // No session — show onboarding → login flow
      destination = const OnboardingScreen();
    }

    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => destination,
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(
            opacity: animation,
            child: child,
          );
        },
        transitionDuration: const Duration(milliseconds: 600),
      ),
    );
  }

  @override
  void dispose() {
    _monogramController.dispose();
    _wordmarkController.dispose();
    _taglineController.dispose();
    _fadeOutController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.matteBlack,
      body: AnimatedBuilder(
        animation: _fadeOutOpacity,
        builder: (context, child) {
          return Opacity(
            opacity: _fadeOutOpacity.value,
            child: child,
          );
        },
        child: SizedBox.expand(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // ─── Element 1: FF Monogram ───
              SlideTransition(
                position: _monogramDrift,
                child: FadeTransition(
                  opacity: _monogramOpacity,
                  child: Text(
                    'FF',
                    style: AppTypography.monogram,
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // ─── Element 2: FLEEKFIT Wordmark ───
              SlideTransition(
                position: _wordmarkDrift,
                child: FadeTransition(
                  opacity: _wordmarkOpacity,
                  child: Text(
                    'FLEEKFIT',
                    style: AppTypography.wordmark,
                  ),
                ),
              ),

              const SizedBox(height: 40),

              // ─── Element 3: Tagline with horizontal lines ───
              SlideTransition(
                position: _taglineDrift,
                child: FadeTransition(
                  opacity: _taglineOpacity,
                  child: const _TaglineRow(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Tagline row: ── LESS IS LUXURY ──
/// Thin horizontal lines flanking the text, all perfectly centered.
class _TaglineRow extends StatelessWidget {
  const _TaglineRow();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 60.0),
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 0.5,
              color: AppColors.mutedNeutral.withValues(alpha: 0.4),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Text(
              'LESS IS LUXURY',
              style: AppTypography.tagline,
            ),
          ),
          Expanded(
            child: Container(
              height: 0.5,
              color: AppColors.mutedNeutral.withValues(alpha: 0.4),
            ),
          ),
        ],
      ),
    );
  }
}
