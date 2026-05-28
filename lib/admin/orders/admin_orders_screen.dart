import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_typography.dart';
import '../../features/orders/providers/order_provider.dart';
import '../../features/orders/models/order_model.dart';
import 'package:google_fonts/google_fonts.dart';

class AdminOrdersScreen extends StatelessWidget {
  const AdminOrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(48),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Orders', style: AppTypography.heading.copyWith(fontSize: 28)),
          const SizedBox(height: 32),
          Expanded(
            child: Consumer<OrderProvider>(
              builder: (context, provider, _) {
                final orders = provider.orders;

                if (provider.isLoading) {
                  return const Center(child: CircularProgressIndicator(color: AppColors.matteBlack));
                }

                if (orders.isEmpty) {
                  return const Text('No orders yet.');
                }

                return ListView.separated(
                  itemCount: orders.length,
                  separatorBuilder: (_, __) => const Divider(color: AppColors.divider),
                  itemBuilder: (context, index) {
                    final order = orders[index];
                    return _OrderAdminRow(order: order);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _OrderAdminRow extends StatelessWidget {
  final OrderModel order;

  const _OrderAdminRow({required this.order});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Order #${order.id.substring(0, 8).toUpperCase()}', style: AppTypography.heading.copyWith(fontSize: 14)),
                const SizedBox(height: 4),
                Text('${order.items.length} items', style: AppTypography.body.copyWith(fontSize: 12, color: AppColors.mutedNeutral)),
              ],
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              '\$${order.totalAmount.toStringAsFixed(2)}',
              style: GoogleFonts.manrope(fontWeight: FontWeight.w600, fontSize: 14),
            ),
          ),
          Expanded(
            flex: 2,
            child: _buildStatusBadge(order.status),
          ),
          IconButton(
            icon: const Icon(Icons.arrow_forward_ios, size: 16),
            onPressed: () {
              // Open order details modal or screen
            },
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    Color bgColor = AppColors.divider;
    Color textColor = AppColors.charcoal;

    if (status.toLowerCase() == 'processing') {
      bgColor = AppColors.warmBeige;
      textColor = AppColors.matteBlack;
    } else if (status.toLowerCase() == 'shipped') {
      bgColor = Colors.blue.withValues(alpha: 0.1);
      textColor = Colors.blue.shade700;
    } else if (status.toLowerCase() == 'delivered') {
      bgColor = Colors.green.withValues(alpha: 0.1);
      textColor = Colors.green.shade700;
    } else if (status.toLowerCase() == 'cancelled') {
      bgColor = Colors.red.withValues(alpha: 0.1);
      textColor = Colors.red.shade700;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status.toUpperCase(),
        style: AppTypography.body.copyWith(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.0,
          color: textColor,
        ),
      ),
    );
  }
}
