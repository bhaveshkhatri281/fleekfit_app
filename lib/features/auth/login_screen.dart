import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_typography.dart';
import '../home/home_screen.dart';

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
    setState(() => _isSignIn = signIn);
    if (signIn) {
      _underlineController.reverse();
    } else {
      _underlineController.forward();
    }
  }

  void _navigateToHome() {
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            const HomeScreen(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
        transitionDuration: const Duration(milliseconds: 500),
      ),
    );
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
        ),
      ],
    );
  }

  // ─── Primary Button ───

  Widget _buildPrimaryButton() {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: TextButton(
        onPressed: _navigateToHome,
        style: TextButton.styleFrom(
          backgroundColor: AppColors.matteBlack,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.zero,
          ),
          splashFactory: NoSplash.splashFactory,
        ),
        child: Text(
          _isSignIn ? 'SIGN IN' : 'CREATE ACCOUNT',
          style: AppTypography.button.copyWith(
            letterSpacing: 4.0,
          ),
        ),
      ),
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
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: TextButton(
        onPressed: _navigateToHome,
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

  const _MinimalField({
    required this.label,
    required this.controller,
    this.keyboardType = TextInputType.text,
    this.isPassword = false,
    this.passwordVisible = false,
    this.onToggleVisibility,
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
              enabledBorder: UnderlineInputBorder(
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
