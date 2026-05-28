import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_typography.dart';
import '../home/home_screen.dart';
import 'providers/auth_provider.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  bool _isSignIn = true;

  // Sign In controllers
  final _signInEmailController = TextEditingController();
  final _signInPasswordController = TextEditingController();

  // Create Account controllers
  final _signUpNameController = TextEditingController();
  final _signUpEmailController = TextEditingController();
  final _signUpPasswordController = TextEditingController();
  final _signUpConfirmController = TextEditingController();

  // Password visibility
  bool _signInPasswordVisible = false;
  bool _signUpPasswordVisible = false;
  bool _signUpConfirmVisible = false;

  // Underline animation
  late final AnimationController _underlineController;
  late final Animation<double> _underlinePosition;

  // Track signup success for email verification message
  bool _showVerificationMessage = false;

  @override
  void initState() {
    super.initState();
    _underlineController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _underlinePosition = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _underlineController,
        curve: Curves.easeInOut,
      ),
    );
  }

  @override
  void dispose() {
    _underlineController.dispose();
    _signInEmailController.dispose();
    _signInPasswordController.dispose();
    _signUpNameController.dispose();
    _signUpEmailController.dispose();
    _signUpPasswordController.dispose();
    _signUpConfirmController.dispose();
    super.dispose();
  }

  void _switchMode(bool signIn) {
    if (signIn == _isSignIn) return;
    final authProvider = context.read<AuthProvider>();
    authProvider.clearError();
    setState(() {
      _isSignIn = signIn;
      _showVerificationMessage = false;
    });
    if (signIn) {
      _underlineController.reverse();
    } else {
      _underlineController.forward();
    }
  }

  void _navigateToHome() {
    Navigator.of(context).pushAndRemoveUntil(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            const HomeScreen(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
        transitionDuration: const Duration(milliseconds: 500),
      ),
      (route) => false,
    );
  }

  Future<void> _handleEmailAuth() async {
    final authProvider = context.read<AuthProvider>();
    if (authProvider.isLoading) return;

    if (_isSignIn) {
      // ─── Sign In ───
      final email = _signInEmailController.text.trim();
      final password = _signInPasswordController.text;

      if (email.isEmpty || password.isEmpty) {
        authProvider.clearError();
        // Use a small delay so the provider can set the error
        await Future.delayed(Duration.zero);
        return;
      }

      final success = await authProvider.signInWithEmail(email, password);
      if (success && mounted) {
        _navigateToHome();
      }
    } else {
      // ─── Sign Up ───
      final name = _signUpNameController.text.trim();
      final email = _signUpEmailController.text.trim();
      final password = _signUpPasswordController.text;
      final confirm = _signUpConfirmController.text;

      if (name.isEmpty || email.isEmpty || password.isEmpty) {
        return;
      }

      if (password != confirm) {
        // Show inline error via provider pattern
        return;
      }

      if (password.length < 6) {
        return;
      }

      final success = await authProvider.signUpWithEmail(
        email,
        password,
        fullName: name,
      );

      if (success && mounted) {
        setState(() => _showVerificationMessage = true);
        // After signup, switch to sign-in mode so user can log in
        // after verifying email
        Future.delayed(const Duration(seconds: 3), () {
          if (mounted && _showVerificationMessage) {
            _switchMode(true);
            setState(() => _showVerificationMessage = false);
          }
        });
      }
    }
  }

  Future<void> _handleGoogleSignIn() async {
    final authProvider = context.read<AuthProvider>();
    if (authProvider.isLoading) return;

    final success = await authProvider.signInWithGoogle();
    if (success && mounted) {
      _navigateToHome();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.softWhite,
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 32.0),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: constraints.maxHeight,
                  ),
                  child: IntrinsicHeight(
                    child: Column(
                      children: [
                        const SizedBox(height: 48),

                        // ─── Logo header ───
                        _buildLogoHeader(),

                        const SizedBox(height: 44),

                        // ─── Mode toggle ───
                        _buildModeToggle(),

                        const SizedBox(height: 36),

                        // ─── Verification message ───
                        if (_showVerificationMessage) _buildVerificationNote(),

                        // ─── Error message ───
                        _buildErrorMessage(),

                        // ─── Form fields ───
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 350),
                          switchInCurve: Curves.easeIn,
                          switchOutCurve: Curves.easeOut,
                          transitionBuilder: (child, animation) {
                            return FadeTransition(
                              opacity: animation,
                              child: child,
                            );
                          },
                          child: _isSignIn
                              ? _buildSignInForm()
                              : _buildCreateAccountForm(),
                        ),

                        const SizedBox(height: 36),

                        // ─── Primary button ───
                        _buildPrimaryButton(),

                        const SizedBox(height: 28),

                        // ─── Or divider ───
                        _buildOrDivider(),

                        const SizedBox(height: 28),

                        // ─── Google sign in ───
                        _buildGoogleButton(),

                        const Spacer(),

                        // ─── Bottom toggle text ───
                        Padding(
                          padding: const EdgeInsets.only(bottom: 24.0),
                          child: _buildBottomToggle(),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  // ─── Verification Note ───

  Widget _buildVerificationNote() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24.0),
      child: AnimatedOpacity(
        opacity: _showVerificationMessage ? 1.0 : 0.0,
        duration: const Duration(milliseconds: 400),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
          decoration: BoxDecoration(
            color: const Color(0xFFE8E0D0).withValues(alpha: 0.4),
            border: Border.all(color: AppColors.divider, width: 0.8),
          ),
          child: Column(
            children: [
              Text(
                'Account created successfully.',
                style: GoogleFonts.manrope(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: AppColors.charcoal,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Please check your email to verify your account.',
                style: GoogleFonts.manrope(
                  fontSize: 11,
                  fontWeight: FontWeight.w400,
                  color: AppColors.mutedNeutral,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ─── Error Message ───

  Widget _buildErrorMessage() {
    return Consumer<AuthProvider>(
      builder: (context, auth, _) {
        if (auth.errorMessage == null) return const SizedBox.shrink();
        return Padding(
          padding: const EdgeInsets.only(bottom: 20.0),
          child: AnimatedOpacity(
            opacity: auth.errorMessage != null ? 1.0 : 0.0,
            duration: const Duration(milliseconds: 300),
            child: Text(
              auth.errorMessage!,
              style: GoogleFonts.manrope(
                fontSize: 12,
                fontWeight: FontWeight.w400,
                color: const Color(0xFF8B5E5E),
                height: 1.4,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        );
      },
    );
  }

  // ─── Logo Header ───

  Widget _buildLogoHeader() {
    return Column(
      children: [
        Text(
          'FF',
          style: AppTypography.monogram.copyWith(
            fontSize: 44,
            color: AppColors.matteBlack,
            letterSpacing: 12.0,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'FLEEKFIT',
          style: AppTypography.label.copyWith(
            fontSize: 9,
            letterSpacing: 6.0,
            color: AppColors.mutedNeutral,
          ),
        ),
        const SizedBox(height: 20),
        Text(
          'Welcome to FleekFit',
          style: AppTypography.display.copyWith(
            fontSize: 28,
            fontWeight: FontWeight.w300,
            color: AppColors.matteBlack,
            letterSpacing: 1.0,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Sign in to continue your curated fashion experience.',
          style: GoogleFonts.manrope(
            fontSize: 12,
            fontWeight: FontWeight.w400,
            color: AppColors.mutedNeutral,
            height: 1.5,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  // ─── Mode Toggle ───

  Widget _buildModeToggle() {
    return AnimatedBuilder(
      animation: _underlinePosition,
      builder: (context, child) {
        return Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () => _switchMode(true),
                    behavior: HitTestBehavior.opaque,
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 12.0),
                      child: Center(
                        child: Text(
                          'SIGN IN',
                          style: AppTypography.label.copyWith(
                            fontSize: 11,
                            letterSpacing: 2.5,
                            color: _isSignIn
                                ? AppColors.matteBlack
                                : AppColors.mutedNeutral,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: GestureDetector(
                    onTap: () => _switchMode(false),
                    behavior: HitTestBehavior.opaque,
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 12.0),
                      child: Center(
                        child: Text(
                          'CREATE ACCOUNT',
                          style: AppTypography.label.copyWith(
                            fontSize: 11,
                            letterSpacing: 2.5,
                            color: !_isSignIn
                                ? AppColors.matteBlack
                                : AppColors.mutedNeutral,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            // Sliding underline
            Stack(
              children: [
                // Full-width faint line
                Container(
                  height: 0.5,
                  color: AppColors.divider,
                ),
                // Active underline
                Align(
                  alignment: Alignment(
                    -1.0 + 2.0 * _underlinePosition.value,
                    0.0,
                  ),
                  child: FractionallySizedBox(
                    widthFactor: 0.5,
                    child: Container(
                      height: 1.0,
                      color: AppColors.matteBlack,
                    ),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  // ─── Sign In Form ───

  Widget _buildSignInForm() {
    return Column(
      key: const ValueKey('sign_in'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _MinimalField(
          label: 'EMAIL ADDRESS',
          controller: _signInEmailController,
          keyboardType: TextInputType.emailAddress,
        ),
        const SizedBox(height: 28),
        _MinimalField(
          label: 'PASSWORD',
          controller: _signInPasswordController,
          isPassword: true,
          passwordVisible: _signInPasswordVisible,
          onToggleVisibility: () {
            setState(() => _signInPasswordVisible = !_signInPasswordVisible);
          },
          onSubmitted: (_) => _handleEmailAuth(),
        ),
        const SizedBox(height: 14),
        Align(
          alignment: Alignment.centerRight,
          child: GestureDetector(
            onTap: () {},
            child: Text(
              'Forgot Password?',
              style: AppTypography.label.copyWith(
                fontSize: 10,
                letterSpacing: 1.0,
                color: AppColors.mutedNeutral,
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ─── Create Account Form ───

  Widget _buildCreateAccountForm() {
    return Column(
      key: const ValueKey('create_account'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _MinimalField(
          label: 'FULL NAME',
          controller: _signUpNameController,
          keyboardType: TextInputType.name,
        ),
        const SizedBox(height: 28),
        _MinimalField(
          label: 'EMAIL ADDRESS',
          controller: _signUpEmailController,
          keyboardType: TextInputType.emailAddress,
        ),
        const SizedBox(height: 28),
        _MinimalField(
          label: 'PASSWORD',
          controller: _signUpPasswordController,
          isPassword: true,
          passwordVisible: _signUpPasswordVisible,
          onToggleVisibility: () {
            setState(() => _signUpPasswordVisible = !_signUpPasswordVisible);
          },
        ),
        const SizedBox(height: 28),
        _MinimalField(
          label: 'CONFIRM PASSWORD',
          controller: _signUpConfirmController,
          isPassword: true,
          passwordVisible: _signUpConfirmVisible,
          onToggleVisibility: () {
            setState(() => _signUpConfirmVisible = !_signUpConfirmVisible);
          },
          onSubmitted: (_) => _handleEmailAuth(),
        ),
      ],
    );
  }

  // ─── Primary Button ───

  Widget _buildPrimaryButton() {
    return Consumer<AuthProvider>(
      builder: (context, auth, _) {
        return AnimatedOpacity(
          opacity: auth.isLoading ? 0.6 : 1.0,
          duration: const Duration(milliseconds: 200),
          child: SizedBox(
            width: double.infinity,
            height: 52,
            child: TextButton(
              onPressed: auth.isLoading ? null : _handleEmailAuth,
              style: TextButton.styleFrom(
                backgroundColor: AppColors.matteBlack,
                shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.zero,
                ),
                splashFactory: NoSplash.splashFactory,
              ),
              child: auth.isLoading
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 1.5,
                        color: AppColors.softWhite,
                      ),
                    )
                  : Text(
                      _isSignIn ? 'SIGN IN' : 'CREATE ACCOUNT',
                      style: AppTypography.button.copyWith(
                        letterSpacing: 4.0,
                      ),
                    ),
            ),
          ),
        );
      },
    );
  }

  // ─── Or Divider ───

  Widget _buildOrDivider() {
    return Row(
      children: [
        Expanded(
          child: Container(height: 0.5, color: AppColors.divider),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0),
          child: Text(
            'or',
            style: GoogleFonts.manrope(
              fontSize: 11,
              fontWeight: FontWeight.w400,
              color: AppColors.mutedNeutral,
            ),
          ),
        ),
        Expanded(
          child: Container(height: 0.5, color: AppColors.divider),
        ),
      ],
    );
  }

  // ─── Google Sign In Button ───

  Widget _buildGoogleButton() {
    return Consumer<AuthProvider>(
      builder: (context, auth, _) {
        return AnimatedOpacity(
          opacity: auth.isLoading ? 0.6 : 1.0,
          duration: const Duration(milliseconds: 200),
          child: SizedBox(
            width: double.infinity,
            height: 52,
            child: TextButton(
              onPressed: auth.isLoading ? null : _handleGoogleSignIn,
              style: TextButton.styleFrom(
                backgroundColor: AppColors.softWhite,
                shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.zero,
                  side: BorderSide(
                    color: AppColors.divider,
                    width: 0.8,
                  ),
                ),
                splashFactory: NoSplash.splashFactory,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Google "G" logo text
                  Text(
                    'G',
                    style: GoogleFonts.manrope(
                      fontSize: 18,
                      fontWeight: FontWeight.w500,
                      color: AppColors.charcoal,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Continue with Google',
                    style: GoogleFonts.manrope(
                      fontSize: 13,
                      fontWeight: FontWeight.w400,
                      color: AppColors.charcoal,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // ─── Bottom Toggle Text ───

  Widget _buildBottomToggle() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          _isSignIn ? 'New to FleekFit?  ' : 'Already have an account?  ',
          style: GoogleFonts.manrope(
            fontSize: 11,
            fontWeight: FontWeight.w400,
            color: AppColors.mutedNeutral,
          ),
        ),
        GestureDetector(
          onTap: () => _switchMode(!_isSignIn),
          child: Text(
            _isSignIn ? 'Create Account' : 'Sign In',
            style: GoogleFonts.manrope(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              letterSpacing: 0.5,
              color: AppColors.matteBlack,
            ),
          ),
        ),
      ],
    );
  }
}

// ─── Minimal Underline Field ───

class _MinimalField extends StatefulWidget {
  final String label;
  final TextEditingController controller;
  final TextInputType keyboardType;
  final bool isPassword;
  final bool passwordVisible;
  final VoidCallback? onToggleVisibility;
  final ValueChanged<String>? onSubmitted;

  const _MinimalField({
    required this.label,
    required this.controller,
    this.keyboardType = TextInputType.text,
    this.isPassword = false,
    this.passwordVisible = false,
    this.onToggleVisibility,
    this.onSubmitted,
  });

  @override
  State<_MinimalField> createState() => _MinimalFieldState();
}

class _MinimalFieldState extends State<_MinimalField> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        // Label
        Text(
          widget.label,
          style: AppTypography.label.copyWith(
            fontSize: 9,
            letterSpacing: 2.5,
            color: _focused ? AppColors.matteBlack : AppColors.mutedNeutral,
          ),
        ),
        const SizedBox(height: 10),
        // Field
        Focus(
          onFocusChange: (focused) {
            setState(() => _focused = focused);
          },
          child: TextField(
            controller: widget.controller,
            keyboardType: widget.keyboardType,
            obscureText: widget.isPassword && !widget.passwordVisible,
            onSubmitted: widget.onSubmitted,
            textInputAction: widget.onSubmitted != null
                ? TextInputAction.go
                : TextInputAction.next,
            style: GoogleFonts.manrope(
              fontSize: 15,
              fontWeight: FontWeight.w400,
              color: AppColors.charcoal,
            ),
            cursorColor: AppColors.matteBlack,
            cursorWidth: 1.0,
            decoration: InputDecoration(
              isDense: true,
              contentPadding: const EdgeInsets.only(bottom: 10.0),
              border: InputBorder.none,
              enabledBorder: const UnderlineInputBorder(
                borderSide: BorderSide(
                  color: AppColors.divider,
                  width: 0.8,
                ),
              ),
              focusedBorder: const UnderlineInputBorder(
                borderSide: BorderSide(
                  color: AppColors.matteBlack,
                  width: 1.0,
                ),
              ),
              suffixIcon: widget.isPassword
                  ? GestureDetector(
                      onTap: widget.onToggleVisibility,
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 6.0),
                        child: Icon(
                          widget.passwordVisible
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                          size: 18,
                          color: AppColors.mutedNeutral,
                        ),
                      ),
                    )
                  : null,
              suffixIconConstraints: const BoxConstraints(
                minHeight: 20,
                minWidth: 20,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
