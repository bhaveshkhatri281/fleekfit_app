import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_typography.dart';
import 'order_model.dart';

class OrderDetailScreen extends StatefulWidget {
  final OrderModel order;

  const OrderDetailScreen({super.key, required this.order});

  @override
  State<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);
    _pulseAnimation = Tween<double>(begin: 0.4, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  void _showCancelSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.softWhite,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Are you sure you want to cancel?',
                style: AppTypography.heading.copyWith(
                  fontSize: 20,
                  color: AppColors.matteBlack,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'This action cannot be undone.',
                style: GoogleFonts.manrope(
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
                  color: AppColors.mutedNeutral,
                ),
              ),
              const SizedBox(height: 28),
              // Yes Cancel
              SizedBox(
                width: double.infinity,
                height: 48,
                child: TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                    Navigator.pop(context);
                  },
                  style: TextButton.styleFrom(
                    backgroundColor: const Color(0xFFF5E6E6),
                    shape: const RoundedRectangleBorder(
                      borderRadius: BorderRadius.zero,
                    ),
                    splashFactory: NoSplash.splashFactory,
                  ),
                  child: Text(
                    'YES, CANCEL',
                    style: GoogleFonts.manrope(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 2.5,
                      color: const Color(0xFF8B4D4D),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              // Keep Order
              SizedBox(
                width: double.infinity,
                height: 48,
                child: TextButton(
                  onPressed: () => Navigator.pop(context),
                  style: TextButton.styleFrom(
                    backgroundColor: AppColors.matteBlack,
                    shape: const RoundedRectangleBorder(
                      borderRadius: BorderRadius.zero,
                    ),
                    splashFactory: NoSplash.splashFactory,
                  ),
                  child: Text(
                    'KEEP ORDER',
                    style: GoogleFonts.manrope(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 2.5,
                      color: AppColors.softWhite,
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
    final order = widget.order;
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    return Scaffold(
      backgroundColor: AppColors.softWhite,
      body: Column(
        children: [
          _buildTopBar(context),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildStatusBanner(order),
                  const SizedBox(height: 28),
                  _buildTrackingTimeline(order),
                  const SizedBox(height: 28),
                  _buildDeliveryAddress(),
                  const SizedBox(height: 28),
                  _buildOrderItems(order),
                  const SizedBox(height: 28),
                  _buildPaymentSummary(order),
                  SizedBox(height: 80 + bottomPadding),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomSheet: _buildBottomBar(context, order, bottomPadding),
    );
  }

  // ─── Top Bar ───

  Widget _buildTopBar(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;

    return Container(
      padding: EdgeInsets.only(top: topPadding, left: 16, right: 16),
      height: topPadding + 56,
      decoration: const BoxDecoration(
        color: AppColors.softWhite,
        border: Border(
          bottom: BorderSide(color: AppColors.divider, width: 0.5),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          GestureDetector(
            onTap: () => Navigator.of(context).pop(),
            child: const Icon(Icons.arrow_back, size: 22, color: AppColors.matteBlack),
          ),
          Text(
            'Order ${widget.order.id}',
            style: AppTypography.heading.copyWith(
              fontSize: 16,
              color: AppColors.matteBlack,
            ),
          ),
          const SizedBox(width: 22),
        ],
      ),
    );
  }

  // ─── Status Banner ───

  Widget _buildStatusBanner(OrderModel order) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 22),
      color: const Color(0xFFE8E0D0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              order.statusMessage,
              style: AppTypography.heading.copyWith(
                fontSize: 18,
                color: AppColors.matteBlack,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                'Est. Delivery',
                style: GoogleFonts.manrope(
                  fontSize: 9,
                  fontWeight: FontWeight.w400,
                  color: AppColors.mutedNeutral,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                order.estimatedDelivery,
                style: GoogleFonts.manrope(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: AppColors.charcoal,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ─── Tracking Timeline ───

  Widget _buildTrackingTimeline(OrderModel order) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionLabel('TRACKING'),
          const SizedBox(height: 18),

          ...List.generate(order.trackingSteps.length, (index) {
            final step = order.trackingSteps[index];
            final isLast = index == order.trackingSteps.length - 1;

            return IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Timeline column
                  SizedBox(
                    width: 24,
                    child: Column(
                      children: [
                        // Circle
                        if (step.isCurrent)
                          AnimatedBuilder(
                            animation: _pulseAnimation,
                            builder: (context, child) {
                              return Container(
                                width: 14,
                                height: 14,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: AppColors.matteBlack
                                        .withValues(alpha: _pulseAnimation.value),
                                    width: 1.5,
                                  ),
                                ),
                                child: Center(
                                  child: Container(
                                    width: 5,
                                    height: 5,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: AppColors.matteBlack
                                          .withValues(alpha: _pulseAnimation.value),
                                    ),
                                  ),
                                ),
                              );
                            },
                          )
                        else
                          Container(
                            width: 14,
                            height: 14,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: step.isCompleted
                                  ? AppColors.matteBlack
                                  : Colors.transparent,
                              border: Border.all(
                                color: step.isCompleted
                                    ? AppColors.matteBlack
                                    : AppColors.mutedNeutral,
                                width: 1.0,
                              ),
                            ),
                            child: step.isCompleted
                                ? const Icon(
                                    Icons.check,
                                    size: 8,
                                    color: AppColors.softWhite,
                                  )
                                : null,
                          ),

                        // Connecting line
                        if (!isLast)
                          Expanded(
                            child: Container(
                              width: 1.0,
                              margin: const EdgeInsets.symmetric(vertical: 4),
                              color: step.isCompleted
                                  ? AppColors.matteBlack
                                  : AppColors.divider,
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 14),

                  // Step content
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(bottom: isLast ? 0 : 22),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  step.title,
                                  style: GoogleFonts.manrope(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                    color: (step.isCompleted || step.isCurrent)
                                        ? AppColors.charcoal
                                        : AppColors.mutedNeutral,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  step.description,
                                  style: GoogleFonts.manrope(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w400,
                                    color: AppColors.mutedNeutral,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (step.timestamp != null)
                            Text(
                              step.timestamp!,
                              style: GoogleFonts.manrope(
                                fontSize: 10,
                                fontWeight: FontWeight.w400,
                                color: AppColors.mutedNeutral,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  // ─── Delivery Address ───

  Widget _buildDeliveryAddress() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionLabel('DELIVERING TO'),
          const SizedBox(height: 14),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.divider, width: 0.8),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Bhavesh Sharma',
                  style: GoogleFonts.manrope(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: AppColors.charcoal,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '42, Brigade Road, Koramangala\nBengaluru, Karnataka 560034\nIndia',
                  style: GoogleFonts.manrope(
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                    color: AppColors.mutedNeutral,
                    height: 1.7,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ─── Order Items ───

  Widget _buildOrderItems(OrderModel order) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionLabel('ITEMS IN THIS ORDER'),
          const SizedBox(height: 14),

          ...order.items.map((item) => Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    border: Border.all(color: AppColors.divider, width: 0.8),
                  ),
                  child: Row(
                    children: [
                      // Image placeholder
                      Container(
                        width: 64,
                        height: 80,
                        color: item.imageColor,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.category.toUpperCase(),
                              style: GoogleFonts.manrope(
                                fontSize: 8,
                                fontWeight: FontWeight.w500,
                                letterSpacing: 2.0,
                                color: AppColors.mutedNeutral,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              item.name,
                              style: GoogleFonts.manrope(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                color: AppColors.charcoal,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Size: ${item.size}  ×${item.quantity}',
                              style: GoogleFonts.manrope(
                                fontSize: 11,
                                fontWeight: FontWeight.w400,
                                color: AppColors.mutedNeutral,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              '₹${item.price.toStringAsFixed(0)}',
                              style: GoogleFonts.manrope(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: AppColors.matteBlack,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              )),
        ],
      ),
    );
  }

  // ─── Payment Summary ───

  Widget _buildPaymentSummary(OrderModel order) {
    final subtotal = order.items.fold<double>(
      0,
      (sum, item) => sum + (item.price * item.quantity),
    );
    final tax = subtotal * 0.05;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionLabel('PAYMENT SUMMARY'),
          const SizedBox(height: 14),

          _summaryRow('Subtotal', '₹${subtotal.toStringAsFixed(0)}'),
          const SizedBox(height: 10),
          _summaryRow('Shipping', 'Free', valueColor: AppColors.mutedNeutral),
          const SizedBox(height: 10),
          _summaryRow('Estimated Tax', '₹${tax.toStringAsFixed(0)}'),

          const SizedBox(height: 14),
          Container(height: 0.5, color: AppColors.divider),
          const SizedBox(height: 14),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Total',
                style: GoogleFonts.manrope(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: AppColors.matteBlack,
                ),
              ),
              Text(
                '₹${order.total.toStringAsFixed(0)}',
                style: AppTypography.heading.copyWith(
                  fontSize: 20,
                  color: AppColors.matteBlack,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          Text(
            'Paid via Credit Card',
            style: GoogleFonts.manrope(
              fontSize: 11,
              fontWeight: FontWeight.w400,
              color: AppColors.mutedNeutral,
            ),
          ),
        ],
      ),
    );
  }

  Widget _summaryRow(String label, String value, {Color? valueColor}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: GoogleFonts.manrope(
            fontSize: 13,
            fontWeight: FontWeight.w400,
            color: AppColors.charcoal,
          ),
        ),
        Text(
          value,
          style: GoogleFonts.manrope(
            fontSize: 13,
            fontWeight: FontWeight.w400,
            color: valueColor ?? AppColors.charcoal,
          ),
        ),
      ],
    );
  }

  // ─── Bottom Bar ───

  Widget _buildBottomBar(BuildContext context, OrderModel order, double bottomPadding) {
    final isDelivered = order.status == OrderStatus.delivered;

    return Container(
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: 14,
        bottom: bottomPadding + 14,
      ),
      decoration: const BoxDecoration(
        color: AppColors.softWhite,
        border: Border(
          top: BorderSide(color: AppColors.divider, width: 0.5),
        ),
      ),
      child: SizedBox(
        width: double.infinity,
        height: 50,
        child: TextButton(
          onPressed: isDelivered ? () => Navigator.pop(context) : _showCancelSheet,
          style: TextButton.styleFrom(
            backgroundColor: isDelivered ? AppColors.matteBlack : AppColors.softWhite,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.zero,
              side: isDelivered
                  ? BorderSide.none
                  : const BorderSide(color: AppColors.matteBlack, width: 0.8),
            ),
            splashFactory: NoSplash.splashFactory,
          ),
          child: Text(
            isDelivered ? 'REORDER' : 'CANCEL ORDER',
            style: GoogleFonts.manrope(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              letterSpacing: 2.5,
              color: isDelivered ? AppColors.softWhite : AppColors.matteBlack,
            ),
          ),
        ),
      ),
    );
  }

  // ─── Helpers ───

  Widget _sectionLabel(String text) {
    return Text(
      text,
      style: GoogleFonts.manrope(
        fontSize: 9,
        fontWeight: FontWeight.w500,
        letterSpacing: 3.0,
        color: AppColors.mutedNeutral,
      ),
    );
  }
}
