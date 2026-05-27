import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_typography.dart';
import '../home/home_screen.dart';

class OrderConfirmationScreen extends StatelessWidget {
  const OrderConfirmationScreen({super.key});

  void _navigateToOrders(BuildContext context) {
    Navigator.of(context).pushAndRemoveUntil(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            const HomeScreen(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
        transitionDuration: const Duration(milliseconds: 400),
      ),
      (route) => false,
    );
    // Switch to Orders tab after navigation completes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (context.mounted) {
        HomeScreen.switchTab(context, 3);
      }
    });
  }

  void _navigateToHome(BuildContext context) {
    Navigator.of(context).pushAndRemoveUntil(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            const HomeScreen(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
        transitionDuration: const Duration(milliseconds: 400),
      ),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.softWhite,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Checkmark icon
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.matteBlack,
                      width: 1.0,
                    ),
                  ),
                  child: const Icon(
                    Icons.check,
                    size: 28,
                    color: AppColors.matteBlack,
                  ),
                ),
                const SizedBox(height: 28),

                // Title
                Text(
                  'Order Placed.',
                  style: AppTypography.display.copyWith(
                    fontSize: 32,
                    color: AppColors.matteBlack,
                  ),
                ),
                const SizedBox(height: 12),

                // Subtitle
                Text(
                  'Your order has been confirmed.',
                  style: GoogleFonts.manrope(
                    fontSize: 13,
                    fontWeight: FontWeight.w400,
                    color: AppColors.mutedNeutral,
                  ),
                ),
                const SizedBox(height: 10),

                // Order number
                Text(
                  'Order #FF-00123',
                  style: GoogleFonts.manrope(
                    fontSize: 11,
                    fontWeight: FontWeight.w400,
                    letterSpacing: 2.0,
                    color: AppColors.charcoal,
                  ),
                ),
                const SizedBox(height: 40),

                // Track Order button
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: TextButton(
                    onPressed: () => _navigateToOrders(context),
                    style: TextButton.styleFrom(
                      backgroundColor: AppColors.matteBlack,
                      shape: const RoundedRectangleBorder(
                        borderRadius: BorderRadius.zero,
                      ),
                      splashFactory: NoSplash.splashFactory,
                    ),
                    child: Text(
                      'TRACK ORDER',
                      style: GoogleFonts.manrope(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        letterSpacing: 3.0,
                        color: AppColors.softWhite,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),

                // Continue Shopping button
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: TextButton(
                    onPressed: () => _navigateToHome(context),
                    style: TextButton.styleFrom(
                      backgroundColor: AppColors.softWhite,
                      shape: const RoundedRectangleBorder(
                        borderRadius: BorderRadius.zero,
                        side: BorderSide(
                          color: AppColors.matteBlack,
                          width: 0.8,
                        ),
                      ),
                      splashFactory: NoSplash.splashFactory,
                    ),
                    child: Text(
                      'CONTINUE SHOPPING',
                      style: GoogleFonts.manrope(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        letterSpacing: 3.0,
                        color: AppColors.matteBlack,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
