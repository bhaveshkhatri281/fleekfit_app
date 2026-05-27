import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_typography.dart';
import '../auth/login_screen.dart';
import '../home/home_screen.dart';
import 'profile_placeholder_screen.dart';
import 'style_preferences_screen.dart';

// ═══════════════════════════════════════════════════════
//  PROFILE SCREEN
// ═══════════════════════════════════════════════════════

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  void _navigate(BuildContext context, Widget screen) {
    Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => screen,
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          const begin = Offset(1.0, 0.0);
          const end = Offset.zero;
          final tween = Tween(begin: begin, end: end)
              .chain(CurveTween(curve: Curves.easeInOut));
          return SlideTransition(
            position: animation.drive(tween),
            child: child,
          );
        },
        transitionDuration: const Duration(milliseconds: 300),
      ),
    );
  }

  void _placeholder(BuildContext context, String title) {
    _navigate(context, ProfilePlaceholderScreen(title: title));
  }

  void _showDarkModeSnackbar(BuildContext context) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Dark mode coming soon',
          style: GoogleFonts.manrope(
            fontSize: 13,
            fontWeight: FontWeight.w400,
            color: AppColors.softWhite,
          ),
        ),
        backgroundColor: AppColors.matteBlack,
        behavior: SnackBarBehavior.floating,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
        margin: const EdgeInsets.only(left: 24, right: 24, bottom: 80),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _showSignOutSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.softWhite,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Are you sure you want\nto sign out?',
                style: AppTypography.heading.copyWith(
                  fontSize: 20,
                  color: AppColors.matteBlack,
                  height: 1.3,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 28),

              // Sign Out button
              SizedBox(
                width: double.infinity,
                height: 48,
                child: TextButton(
                  onPressed: () {
                    Navigator.pop(ctx);
                    Navigator.of(context).pushAndRemoveUntil(
                      PageRouteBuilder(
                        pageBuilder: (c, a, s) => const LoginScreen(),
                        transitionsBuilder: (c, a, s, child) {
                          return FadeTransition(opacity: a, child: child);
                        },
                        transitionDuration: const Duration(milliseconds: 400),
                      ),
                      (route) => false,
                    );
                  },
                  style: TextButton.styleFrom(
                    backgroundColor: AppColors.matteBlack,
                    shape: const RoundedRectangleBorder(
                      borderRadius: BorderRadius.zero,
                    ),
                    splashFactory: NoSplash.splashFactory,
                  ),
                  child: Text(
                    'SIGN OUT',
                    style: GoogleFonts.manrope(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 2.5,
                      color: AppColors.softWhite,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),

              // Cancel button
              SizedBox(
                width: double.infinity,
                height: 48,
                child: TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  style: TextButton.styleFrom(
                    backgroundColor: AppColors.softWhite,
                    shape: const RoundedRectangleBorder(
                      borderRadius: BorderRadius.zero,
                      side: BorderSide(color: AppColors.matteBlack, width: 0.8),
                    ),
                    splashFactory: NoSplash.splashFactory,
                  ),
                  child: Text(
                    'CANCEL',
                    style: GoogleFonts.manrope(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 2.5,
                      color: AppColors.matteBlack,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildTopBar(context),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 40),
            child: Column(
              children: [
                _buildUserHeader(),
                const SizedBox(height: 28),
                _buildSection(context, 'MY ACCOUNT', [
                  _Tile('My Orders', Icons.shopping_bag_outlined,
                      () => HomeScreen.switchTab(context, 3)),
                  _Tile('Saved Addresses', Icons.location_on_outlined,
                      () => _placeholder(context, 'Saved Addresses')),
                  _Tile('Payment Methods', Icons.credit_card_outlined,
                      () => _placeholder(context, 'Payment Methods')),
                  _Tile('My Reviews', Icons.rate_review_outlined,
                      () => _placeholder(context, 'My Reviews')),
                ]),
                const SizedBox(height: 22),
                _buildSection(context, 'PREFERENCES', [
                  _Tile('Style Preferences', Icons.style_outlined,
                      () => _navigate(context, const StylePreferencesScreen())),
                  _Tile('Size Guide', Icons.straighten_outlined,
                      () => _placeholder(context, 'Size Guide')),
                  _Tile('Notifications', Icons.notifications_none_outlined,
                      () => _placeholder(context, 'Notifications')),
                  _Tile('Language & Region', Icons.language_outlined,
                      () => _placeholder(context, 'Language & Region')),
                ]),
                const SizedBox(height: 22),
                _buildSection(context, 'SUPPORT', [
                  _Tile('Help Center', Icons.help_outline,
                      () => _placeholder(context, 'Help Center')),
                  _Tile('Returns & Exchanges', Icons.swap_horiz_outlined,
                      () => _placeholder(context, 'Returns & Exchanges')),
                  _Tile('Contact Us', Icons.mail_outline,
                      () => _placeholder(context, 'Contact Us')),
                  _Tile('About FleekFit', Icons.info_outline,
                      () => _placeholder(context, 'About FleekFit')),
                ]),
                const SizedBox(height: 22),

                // Dark mode tile
                _buildDarkModeTile(context),
                const SizedBox(height: 40),

                // Sign out
                GestureDetector(
                  onTap: () => _showSignOutSheet(context),
                  child: Text(
                    'Sign Out',
                    style: GoogleFonts.manrope(
                      fontSize: 13,
                      fontWeight: FontWeight.w400,
                      color: AppColors.mutedNeutral,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ─── Top Bar ───

  Widget _buildTopBar(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;

    return Container(
      padding: EdgeInsets.only(top: topPadding, left: 16, right: 16),
      decoration: const BoxDecoration(
        color: AppColors.softWhite,
        border: Border(
          bottom: BorderSide(color: AppColors.divider, width: 0.5),
        ),
      ),
      child: SizedBox(
        height: 56,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const SizedBox(width: 22),
            Text(
              'MY PROFILE',
              style: AppTypography.heading.copyWith(
                fontSize: 18,
                letterSpacing: 3.0,
                color: AppColors.matteBlack,
              ),
            ),
            GestureDetector(
              onTap: () => _placeholder(context, 'Settings'),
              child: const Icon(
                Icons.settings_outlined,
                size: 20,
                color: AppColors.mutedNeutral,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── User Header ───

  Widget _buildUserHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 32, 24, 0),
      child: Column(
        children: [
          // Avatar
          Stack(
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Color(0xFFE8E0D0),
                ),
                child: Center(
                  child: Text(
                    'BS',
                    style: AppTypography.heading.copyWith(
                      fontSize: 26,
                      color: AppColors.matteBlack,
                    ),
                  ),
                ),
              ),
              Positioned(
                bottom: 0,
                right: 0,
                child: Container(
                  width: 26,
                  height: 26,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.softWhite,
                    border: Border.all(color: AppColors.divider, width: 0.8),
                  ),
                  child: const Icon(
                    Icons.edit_outlined,
                    size: 12,
                    color: AppColors.mutedNeutral,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Name
          Text(
            'Bhavesh Sharma',
            style: AppTypography.heading.copyWith(
              fontSize: 22,
              color: AppColors.matteBlack,
            ),
          ),
          const SizedBox(height: 4),

          // Email
          Text(
            'bhavesh@fleekfit.com',
            style: GoogleFonts.manrope(
              fontSize: 12,
              fontWeight: FontWeight.w400,
              color: AppColors.mutedNeutral,
            ),
          ),
          const SizedBox(height: 22),

          // Stats row
          Container(
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
            decoration: BoxDecoration(
              color: const Color(0xFFE8E0D0).withValues(alpha: 0.3),
              border: Border.all(color: AppColors.divider, width: 0.8),
            ),
            child: Row(
              children: [
                _statItem('12', 'ORDERS'),
                _statDivider(),
                _statItem('4', 'SAVED'),
                _statDivider(),
                _statItem('2', 'REVIEWS'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _statItem(String number, String label) {
    return Expanded(
      child: Column(
        children: [
          Text(
            number,
            style: AppTypography.heading.copyWith(
              fontSize: 20,
              color: AppColors.matteBlack,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: GoogleFonts.manrope(
              fontSize: 8,
              fontWeight: FontWeight.w500,
              letterSpacing: 2.0,
              color: AppColors.mutedNeutral,
            ),
          ),
        ],
      ),
    );
  }

  Widget _statDivider() {
    return Container(
      width: 0.5,
      height: 32,
      color: AppColors.divider,
    );
  }

  // ─── Section Group ───

  Widget _buildSection(BuildContext context, String label, List<_Tile> tiles) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: GoogleFonts.manrope(
              fontSize: 9,
              fontWeight: FontWeight.w500,
              letterSpacing: 3.0,
              color: AppColors.mutedNeutral,
            ),
          ),
          const SizedBox(height: 10),
          Container(
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.divider, width: 0.8),
            ),
            child: Column(
              children: List.generate(tiles.length, (index) {
                final tile = tiles[index];
                final isLast = index == tiles.length - 1;
                return Column(
                  children: [
                    _buildTile(tile),
                    if (!isLast)
                      Container(
                        height: 0.5,
                        margin: const EdgeInsets.symmetric(horizontal: 16),
                        color: AppColors.divider,
                      ),
                  ],
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTile(_Tile tile) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: tile.onTap,
        splashColor: AppColors.divider.withValues(alpha: 0.3),
        highlightColor: AppColors.divider.withValues(alpha: 0.2),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Icon(tile.icon, size: 18, color: AppColors.mutedNeutral),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  tile.label,
                  style: GoogleFonts.manrope(
                    fontSize: 13,
                    fontWeight: FontWeight.w400,
                    color: AppColors.charcoal,
                  ),
                ),
              ),
              const Icon(
                Icons.chevron_right,
                size: 18,
                color: AppColors.mutedNeutral,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ─── Dark Mode Tile ───

  Widget _buildDarkModeTile(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: GestureDetector(
        onTap: () => _showDarkModeSnackbar(context),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: Row(
            children: [
              const Icon(
                Icons.dark_mode_outlined,
                size: 18,
                color: AppColors.mutedNeutral,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  'Dark Mode',
                  style: GoogleFonts.manrope(
                    fontSize: 13,
                    fontWeight: FontWeight.w400,
                    color: AppColors.charcoal,
                  ),
                ),
              ),
              SizedBox(
                height: 24,
                child: Switch(
                  value: false,
                  onChanged: (_) => _showDarkModeSnackbar(context),
                  activeThumbColor: AppColors.matteBlack,
                  inactiveThumbColor: AppColors.mutedNeutral,
                  inactiveTrackColor: AppColors.divider,
                  trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Tile data ───

class _Tile {
  final String label;
  final IconData icon;
  final VoidCallback onTap;

  const _Tile(this.label, this.icon, this.onTap);
}
