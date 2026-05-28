import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_typography.dart';
import '../../../core/widgets/progressive_image.dart';
import '../../orders/providers/order_provider.dart';
import '../../orders/models/order_model.dart';
import 'order_detail_screen.dart';

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Optionally fetch if needed, though AuthListener does it on login
    return Scaffold(
      backgroundColor: AppColors.softWhite,
      body: SafeArea(
        child: Column(
          children: [
            _buildTopBar(context),
            Expanded(
              child: Consumer<OrderProvider>(
                builder: (context, orderProvider, _) {
                  if (orderProvider.isLoading && orderProvider.orders.isEmpty) {
                    return const Center(
                      child: CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(AppColors.matteBlack),
                        strokeWidth: 2,
                      ),
                    );
                  }

                  if (orderProvider.orders.isEmpty) {
                    return _buildEmptyState();
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
                    itemCount: orderProvider.orders.length,
                    itemBuilder: (context, index) {
                      final order = orderProvider.orders[index];
                      return _buildOrderCard(context, order);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar(BuildContext context) {
    return Container(
      height: 56,
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.divider, width: 0.5)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          GestureDetector(
            onTap: () => Navigator.of(context).pop(),
            child: const SizedBox(
              width: 56,
              height: 56,
              child: Icon(Icons.arrow_back_ios_new, size: 16, color: AppColors.matteBlack),
            ),
          ),
          Text(
            'ORDERS',
            style: AppTypography.heading.copyWith(
              fontSize: 14,
              letterSpacing: 4.0,
              color: AppColors.matteBlack,
            ),
          ),
          const SizedBox(width: 56), // Balance
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.local_shipping_outlined,
            size: 48,
            color: AppColors.mutedNeutral.withValues(alpha: 0.5),
          ),
          const SizedBox(height: 24),
          Text(
            'No orders found.',
            style: AppTypography.heading.copyWith(
              fontSize: 18,
              color: AppColors.matteBlack,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'When you purchase pieces, they will appear here.',
            style: GoogleFonts.manrope(
              fontSize: 12,
              fontWeight: FontWeight.w400,
              color: AppColors.mutedNeutral,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderCard(BuildContext context, OrderModel order) {
    return GestureDetector(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => OrderDetailScreen(order: order)),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 24),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.divider, width: 0.8),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  order.orderNumber,
                  style: GoogleFonts.manrope(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 2.0,
                    color: AppColors.matteBlack,
                  ),
                ),
                _buildStatusPill(order.status),
              ],
            ),
            const SizedBox(height: 16),
            Container(height: 0.5, color: AppColors.divider),
            const SizedBox(height: 16),
            Row(
              children: [
                ...order.items.take(3).map((item) => Padding(
                      padding: const EdgeInsets.only(right: 12),
                      child: Container(
                        width: 48,
                        height: 64,
                        color: AppColors.divider,
                        // If you had images cached locally you could display them
                        child: item.productImageSnapshot != null
                            ? ProgressiveImage(
                                imageUrl: item.productImageSnapshot!, 
                                fit: BoxFit.cover,
                              )
                            : const SizedBox(),
                      ),
                    )),
                if (order.items.length > 3)
                  Text(
                    '+${order.items.length - 3}',
                    style: GoogleFonts.manrope(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: AppColors.mutedNeutral,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  order.formattedDate,
                  style: GoogleFonts.manrope(
                    fontSize: 11,
                    fontWeight: FontWeight.w400,
                    color: AppColors.mutedNeutral,
                  ),
                ),
                Text(
                  order.formattedTotal,
                  style: GoogleFonts.manrope(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.charcoal,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusPill(String status) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.divider.withValues(alpha: 0.5),
        border: Border.all(color: AppColors.mutedNeutral.withValues(alpha: 0.3), width: 0.5),
      ),
      child: Text(
        status.toUpperCase(),
        style: GoogleFonts.manrope(
          fontSize: 8,
          fontWeight: FontWeight.w500,
          letterSpacing: 1.5,
          color: AppColors.charcoal,
        ),
      ),
    );
  }
}
