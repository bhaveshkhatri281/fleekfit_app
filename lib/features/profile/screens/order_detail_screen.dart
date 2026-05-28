import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_typography.dart';
import '../../../core/widgets/progressive_image.dart';
import '../../orders/models/order_model.dart';

class OrderDetailScreen extends StatelessWidget {
  final OrderModel order;

  const OrderDetailScreen({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.softWhite,
      body: SafeArea(
        child: Column(
          children: [
            _buildTopBar(context),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildOrderSummaryHeader(),
                    const SizedBox(height: 32),
                    _buildTrackingTimeline(),
                    const SizedBox(height: 40),
                    _buildItemsList(),
                    const SizedBox(height: 40),
                    _buildFinancialSummary(),
                  ],
                ),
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
            'ORDER DETAILS',
            style: AppTypography.heading.copyWith(
              fontSize: 14,
              letterSpacing: 4.0,
              color: AppColors.matteBlack,
            ),
          ),
          const SizedBox(width: 56),
        ],
      ),
    );
  }

  Widget _buildOrderSummaryHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              order.orderNumber,
              style: AppTypography.heading.copyWith(
                fontSize: 18,
                color: AppColors.matteBlack,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              order.formattedDate,
              style: GoogleFonts.manrope(
                fontSize: 12,
                fontWeight: FontWeight.w400,
                color: AppColors.mutedNeutral,
              ),
            ),
          ],
        ),
        Text(
          order.formattedTotal,
          style: GoogleFonts.manrope(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: AppColors.charcoal,
          ),
        ),
      ],
    );
  }

  Widget _buildTrackingTimeline() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle('TRACKING'),
        const SizedBox(height: 20),
        _timelineStep('Order Placed', true, isFirst: true),
        _timelineStep('Processing', order.status != 'placed', isLast: false),
        _timelineStep('Shipped', order.status == 'shipped' || order.status == 'delivered', isLast: false),
        _timelineStep('Delivered', order.status == 'delivered', isLast: true),
      ],
    );
  }

  Widget _timelineStep(String label, bool completed, {bool isFirst = false, bool isLast = false}) {
    return IntrinsicHeight(
      child: Row(
        children: [
          Column(
            children: [
              Container(
                width: 14,
                height: 14,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: completed ? AppColors.matteBlack : Colors.transparent,
                  border: Border.all(color: completed ? AppColors.matteBlack : AppColors.divider),
                ),
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 1,
                    color: completed ? AppColors.matteBlack : AppColors.divider,
                  ),
                ),
            ],
          ),
          const SizedBox(width: 16),
          Padding(
            padding: EdgeInsets.only(bottom: isLast ? 0 : 32),
            child: Text(
              label.toUpperCase(),
              style: GoogleFonts.manrope(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                letterSpacing: 2.0,
                color: completed ? AppColors.matteBlack : AppColors.mutedNeutral,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildItemsList() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle('PURCHASED ITEMS'),
        const SizedBox(height: 20),
        ...order.items.map((item) => Padding(
              padding: const EdgeInsets.only(bottom: 24),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 72,
                    height: 96,
                    color: AppColors.divider,
                    child: item.productImageSnapshot != null
                        ? ProgressiveImage(
                            imageUrl: item.productImageSnapshot!, 
                            fit: BoxFit.cover,
                          )
                        : const SizedBox(),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.productNameSnapshot,
                          style: AppTypography.heading.copyWith(
                            fontSize: 14,
                            color: AppColors.matteBlack,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Size: ${item.variantId}  ×${item.quantity}',
                          style: GoogleFonts.manrope(
                            fontSize: 11,
                            fontWeight: FontWeight.w400,
                            color: AppColors.mutedNeutral,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          '₹${(item.productPriceSnapshot * item.quantity).toStringAsFixed(0)}',
                          style: GoogleFonts.manrope(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: AppColors.charcoal,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            )),
      ],
    );
  }

  Widget _buildFinancialSummary() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle('ORDER SUMMARY'),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.divider, width: 0.8),
          ),
          child: Column(
            children: [
              _summaryRow('Subtotal', '₹${order.subtotal.toStringAsFixed(0)}'),
              const SizedBox(height: 12),
              _summaryRow(
                'Delivery',
                order.deliveryFee == 0 ? 'Free' : '₹${order.deliveryFee.toStringAsFixed(0)}',
              ),
              const SizedBox(height: 12),
              _summaryRow('Estimated Tax', '₹${order.taxAmount.toStringAsFixed(0)}'),
              const SizedBox(height: 16),
              Container(height: 0.5, color: AppColors.divider),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Total',
                    style: GoogleFonts.manrope(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.matteBlack,
                    ),
                  ),
                  Text(
                    order.formattedTotal,
                    style: AppTypography.heading.copyWith(
                      fontSize: 16,
                      color: AppColors.matteBlack,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _summaryRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: GoogleFonts.manrope(
            fontSize: 12,
            fontWeight: FontWeight.w400,
            color: AppColors.mutedNeutral,
          ),
        ),
        Text(
          value,
          style: GoogleFonts.manrope(
            fontSize: 12,
            fontWeight: FontWeight.w400,
            color: AppColors.charcoal,
          ),
        ),
      ],
    );
  }

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: GoogleFonts.manrope(
        fontSize: 9,
        fontWeight: FontWeight.w500,
        letterSpacing: 3.0,
        color: AppColors.mutedNeutral,
      ),
    );
  }
}
