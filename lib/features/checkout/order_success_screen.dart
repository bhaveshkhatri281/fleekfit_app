import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_typography.dart';
import '../home/home_screen.dart';
import '../orders/models/order_model.dart';

class OrderSuccessScreen extends StatelessWidget {
  final OrderModel order;

  const OrderSuccessScreen({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.softWhite,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 48),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Subtle Success Icon
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.mutedNeutral, width: 0.8),
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.check,
                      size: 24,
                      color: AppColors.matteBlack,
                    ),
                  ),
                ),
                const SizedBox(height: 32),

                // Title
                Text(
                  'Your order has been placed successfully.',
                  style: AppTypography.heading.copyWith(
                    fontSize: 20,
                    color: AppColors.matteBlack,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),

                // Tone Message
                Text(
                  'Timeless pieces are on their way.',
                  style: GoogleFonts.manrope(
                    fontSize: 13,
                    fontWeight: FontWeight.w400,
                    color: AppColors.mutedNeutral,
                  ),
                ),
                const SizedBox(height: 32),

                // Details
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    border: Border.all(color: AppColors.divider, width: 0.8),
                  ),
                  child: Column(
                    children: [
                      _detailRow('ORDER NUMBER', order.orderNumber),
                      const SizedBox(height: 16),
                      _detailRow('TOTAL', order.formattedTotal),
                      const SizedBox(height: 16),
                      _detailRow('DELIVERY', '3-5 Business Days'),
                    ],
                  ),
                ),
                const SizedBox(height: 48),

                // Actions
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: TextButton(
                    onPressed: () {
                      Navigator.of(context).pushAndRemoveUntil(
                        MaterialPageRoute(builder: (_) => const HomeScreen()),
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
                      'CONTINUE SHOPPING',
                      style: GoogleFonts.manrope(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        letterSpacing: 3.0,
                        color: AppColors.softWhite,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                GestureDetector(
                  onTap: () {
                    // Navigate to orders list - For now route to home with profile tab
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(builder: (_) => const HomeScreen()),
                      (route) => false,
                    );
                    HomeScreen.switchTab(context, 3);
                  },
                  child: Text(
                    'VIEW ORDERS',
                    style: GoogleFonts.manrope(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 2.0,
                      color: AppColors.matteBlack,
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

  Widget _detailRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: GoogleFonts.manrope(
            fontSize: 9,
            fontWeight: FontWeight.w500,
            letterSpacing: 2.0,
            color: AppColors.mutedNeutral,
          ),
        ),
        Text(
          value,
          style: GoogleFonts.manrope(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: AppColors.charcoal,
          ),
        ),
      ],
    );
  }
}
