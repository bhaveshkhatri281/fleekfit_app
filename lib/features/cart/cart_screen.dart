import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_typography.dart';
import '../checkout/checkout_screen.dart';
import 'cart_model.dart';
import 'cart_provider.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final _promoController = TextEditingController();

  @override
  void dispose() {
    _promoController.dispose();
    super.dispose();
  }

  void _showPromoSnackbar() {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Invalid promo code',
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

  void _navigateToCheckout() {
    Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            const CheckoutScreen(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
        transitionDuration: const Duration(milliseconds: 350),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.softWhite,
      body: Consumer<CartProvider>(
        builder: (context, cart, _) {
          return Column(
            children: [
              // Top bar
              _buildTopBar(context, cart),

              // Content
              Expanded(
                child: cart.isEmpty
                    ? _buildEmptyState(context)
                    : _buildCartContent(cart),
              ),

              // Bottom action bar (only when cart has items)
              if (!cart.isEmpty) _buildBottomBar(context),
            ],
          );
        },
      ),
    );
  }

  // ─── Top Bar ───

  Widget _buildTopBar(BuildContext context, CartProvider cart) {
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
          // Back arrow
          GestureDetector(
            onTap: () => Navigator.of(context).pop(),
            child: const Icon(
              Icons.arrow_back,
              size: 22,
              color: AppColors.matteBlack,
            ),
          ),

          // Title
          Text(
            'MY BAG',
            style: AppTypography.heading.copyWith(
              fontSize: 18,
              letterSpacing: 3.0,
              color: AppColors.matteBlack,
            ),
          ),

          // Clear cart
          GestureDetector(
            onTap: cart.isEmpty ? null : () => cart.clearCart(),
            child: Icon(
              Icons.delete_outline,
              size: 22,
              color: cart.isEmpty
                  ? AppColors.divider
                  : AppColors.mutedNeutral,
            ),
          ),
        ],
      ),
    );
  }

  // ─── Empty State ───

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 48),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.shopping_bag_outlined,
              size: 64,
              color: AppColors.mutedNeutral.withValues(alpha: 0.5),
            ),
            const SizedBox(height: 24),
            Text(
              'Your bag is empty.',
              style: AppTypography.heading.copyWith(
                fontSize: 22,
                color: AppColors.matteBlack,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Discover pieces made for you.',
              style: GoogleFonts.manrope(
                fontSize: 13,
                fontWeight: FontWeight.w400,
                color: AppColors.mutedNeutral,
              ),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: TextButton(
                onPressed: () => Navigator.of(context).pop(),
                style: TextButton.styleFrom(
                  backgroundColor: AppColors.matteBlack,
                  shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.zero,
                  ),
                  splashFactory: NoSplash.splashFactory,
                ),
                child: Text(
                  'EXPLORE',
                  style: GoogleFonts.manrope(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 4.0,
                    color: AppColors.softWhite,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── Cart Content ───

  Widget _buildCartContent(CartProvider cart) {
    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Cart items
          AnimatedList(
            key: ValueKey(cart.items.length),
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            initialItemCount: cart.items.length,
            itemBuilder: (context, index, animation) {
              if (index >= cart.items.length) return const SizedBox.shrink();
              return FadeTransition(
                opacity: animation,
                child: _CartItemRow(item: cart.items[index]),
              );
            },
          ),

          const SizedBox(height: 8),

          // Promo code
          _buildPromoCode(),

          const SizedBox(height: 8),

          // Order summary
          _buildOrderSummary(cart),
        ],
      ),
    );
  }

  // ─── Promo Code ───

  Widget _buildPromoCode() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'PROMO CODE',
            style: AppTypography.label.copyWith(
              fontSize: 9,
              letterSpacing: 2.5,
              color: AppColors.mutedNeutral,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _promoController,
                  style: GoogleFonts.manrope(
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                    color: AppColors.charcoal,
                  ),
                  cursorColor: AppColors.matteBlack,
                  cursorWidth: 1.0,
                  decoration: InputDecoration(
                    isDense: true,
                    contentPadding: const EdgeInsets.only(bottom: 10),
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
                    hintText: 'Enter code',
                    hintStyle: GoogleFonts.manrope(
                      fontSize: 13,
                      fontWeight: FontWeight.w400,
                      color: AppColors.mutedNeutral.withValues(alpha: 0.5),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              GestureDetector(
                onTap: _showPromoSnackbar,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    'APPLY',
                    style: GoogleFonts.manrope(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 2.0,
                      color: AppColors.matteBlack,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ─── Order Summary ───

  Widget _buildOrderSummary(CartProvider cart) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(height: 0.5, color: AppColors.divider),
          const SizedBox(height: 20),

          Text(
            'ORDER SUMMARY',
            style: AppTypography.label.copyWith(
              fontSize: 9,
              letterSpacing: 3.0,
              color: AppColors.mutedNeutral,
            ),
          ),
          const SizedBox(height: 18),

          _summaryRow('Subtotal', '₹${cart.subtotal.toStringAsFixed(0)}'),
          const SizedBox(height: 12),
          _summaryRow(
            'Shipping',
            cart.shipping == 0 ? 'Free' : '₹${cart.shipping.toStringAsFixed(0)}',
            valueColor: cart.shipping == 0 ? AppColors.mutedNeutral : null,
          ),
          const SizedBox(height: 12),
          _summaryRow('Estimated Tax', '₹${cart.tax.toStringAsFixed(0)}'),

          const SizedBox(height: 16),
          Container(height: 0.5, color: AppColors.divider),
          const SizedBox(height: 16),

          // Total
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
                '₹${cart.total.toStringAsFixed(0)}',
                style: AppTypography.heading.copyWith(
                  fontSize: 20,
                  color: AppColors.matteBlack,
                ),
              ),
            ],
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

  // ─── Bottom Action Bar ───

  Widget _buildBottomBar(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    return Container(
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: 14,
        bottom: bottomPadding + 10,
      ),
      decoration: const BoxDecoration(
        color: AppColors.softWhite,
        border: Border(
          top: BorderSide(color: AppColors.divider, width: 0.5),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: double.infinity,
            height: 50,
            child: TextButton(
              onPressed: _navigateToCheckout,
              style: TextButton.styleFrom(
                backgroundColor: AppColors.matteBlack,
                shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.zero,
                ),
                splashFactory: NoSplash.splashFactory,
              ),
              child: Text(
                'PROCEED TO CHECKOUT',
                style: GoogleFonts.manrope(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  letterSpacing: 3.0,
                  color: AppColors.softWhite,
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Free shipping on all orders',
            style: GoogleFonts.manrope(
              fontSize: 10,
              fontWeight: FontWeight.w400,
              color: AppColors.mutedNeutral,
            ),
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════
//  CART ITEM ROW
// ═══════════════════════════════════════════════════════

class _CartItemRow extends StatelessWidget {
  final CartItem item;

  const _CartItemRow({required this.item});

  @override
  Widget build(BuildContext context) {
    final cart = context.read<CartProvider>();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Image placeholder
              Container(
                width: 90,
                height: 120,
                color: item.imageColor,
              ),
              const SizedBox(width: 18),

              // Product details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Category
                    Text(
                      item.category.toUpperCase(),
                      style: AppTypography.label.copyWith(
                        fontSize: 8,
                        letterSpacing: 2.5,
                        color: AppColors.mutedNeutral,
                      ),
                    ),
                    const SizedBox(height: 4),

                    // Name
                    Text(
                      item.name,
                      style: GoogleFonts.manrope(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: AppColors.charcoal,
                      ),
                    ),
                    const SizedBox(height: 4),

                    // Size
                    Text(
                      'Size: ${item.size}',
                      style: GoogleFonts.manrope(
                        fontSize: 11,
                        fontWeight: FontWeight.w400,
                        color: AppColors.mutedNeutral,
                      ),
                    ),
                    const SizedBox(height: 8),

                    // Price
                    Text(
                      '₹${item.price.toStringAsFixed(0)}',
                      style: GoogleFonts.manrope(
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                        color: AppColors.matteBlack,
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Quantity controls + Remove
                    Row(
                      children: [
                        // Minus
                        GestureDetector(
                          onTap: () => cart.decrementQuantity(item.id),
                          child: Container(
                            width: 30,
                            height: 30,
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: AppColors.divider,
                                width: 0.8,
                              ),
                            ),
                            child: const Icon(
                              Icons.remove,
                              size: 14,
                              color: AppColors.matteBlack,
                            ),
                          ),
                        ),

                        // Quantity
                        SizedBox(
                          width: 40,
                          child: Center(
                            child: Text(
                              '${item.quantity}',
                              style: GoogleFonts.manrope(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                color: AppColors.matteBlack,
                              ),
                            ),
                          ),
                        ),

                        // Plus
                        GestureDetector(
                          onTap: () => cart.incrementQuantity(item.id),
                          child: Container(
                            width: 30,
                            height: 30,
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: AppColors.divider,
                                width: 0.8,
                              ),
                            ),
                            child: const Icon(
                              Icons.add,
                              size: 14,
                              color: AppColors.matteBlack,
                            ),
                          ),
                        ),

                        const Spacer(),

                        // Remove
                        GestureDetector(
                          onTap: () => cart.removeItem(item.id),
                          child: Text(
                            'Remove',
                            style: GoogleFonts.manrope(
                              fontSize: 11,
                              fontWeight: FontWeight.w400,
                              color: AppColors.mutedNeutral,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        // Divider
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Container(height: 0.5, color: AppColors.divider),
        ),
      ],
    );
  }
}
