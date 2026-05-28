import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_typography.dart';
import '../../core/widgets/progressive_image.dart';
import 'cart_provider.dart';
import 'models/cart_item_model.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;

    return Scaffold(
      backgroundColor: AppColors.softWhite,
      body: Column(
        children: [
          // ─── Top Navigation ───
          Container(
            padding: EdgeInsets.only(top: topPadding + 16, bottom: 16),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: AppColors.divider, width: 0.5)),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: Padding(
                    padding: const EdgeInsets.only(left: 16),
                    child: IconButton(
                      icon: const Icon(Icons.arrow_back, color: AppColors.matteBlack, size: 22),
                      onPressed: () => Navigator.of(context).pop(),
                      splashColor: Colors.transparent,
                      highlightColor: Colors.transparent,
                    ),
                  ),
                ),
                Text(
                  'SHOPPING BAG',
                  style: AppTypography.heading.copyWith(
                    fontSize: 14,
                    letterSpacing: 4.0,
                    color: AppColors.matteBlack,
                  ),
                ),
              ],
            ),
          ),

          // ─── Cart Content ───
          Expanded(
            child: Consumer<CartProvider>(
              builder: (context, provider, _) {
                if (provider.isLoading) {
                  return const Center(
                    child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(AppColors.matteBlack),
                      strokeWidth: 2.0,
                    ),
                  );
                }

                if (provider.items.isEmpty) {
                  return _buildEmptyState(context);
                }

                return Column(
                  children: [
                    if (provider.errorMessage != null)
                      _buildErrorBanner(provider.errorMessage!),

                    Expanded(
                      child: ListView.separated(
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
                        itemCount: provider.items.length,
                        separatorBuilder: (_, __) => const Padding(
                          padding: EdgeInsets.symmetric(vertical: 24),
                          child: Divider(color: AppColors.divider, height: 1, thickness: 0.5),
                        ),
                        itemBuilder: (context, index) {
                          return _buildCartItem(context, provider, provider.items[index]);
                        },
                      ),
                    ),

                    // ─── Totals & Checkout ───
                    _buildCheckoutSection(context, provider),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 48),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.shopping_bag_outlined,
              size: 48,
              color: AppColors.mutedNeutral,
            ),
            const SizedBox(height: 24),
            Text(
              'Your bag is currently empty.',
              style: AppTypography.heading.copyWith(
                fontSize: 22,
                color: AppColors.matteBlack,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              'Curate your next look with timeless essentials.',
              style: GoogleFonts.manrope(
                fontSize: 13,
                fontWeight: FontWeight.w400,
                color: AppColors.mutedNeutral,
                height: 1.6,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 36),
            GestureDetector(
              onTap: () => Navigator.of(context).pop(),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
                decoration: BoxDecoration(
                  border: Border.all(color: AppColors.matteBlack, width: 0.8),
                ),
                child: Text(
                  'CONTINUE SHOPPING',
                  style: GoogleFonts.manrope(
                    fontSize: 11,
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
    );
  }

  Widget _buildErrorBanner(String msg) {
    return Container(
      width: double.infinity,
      color: const Color(0xFFF9F7F5),
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 24),
      child: Text(
        msg,
        style: GoogleFonts.manrope(
          fontSize: 12,
          fontWeight: FontWeight.w400,
          color: AppColors.charcoal,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }

  Widget _buildCartItem(BuildContext context, CartProvider provider, CartItemModel item) {
    final prod = item.product;
    if (prod == null) return const SizedBox();

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Image
        Container(
          width: 100,
          height: 140,
          color: prod.placeholderColor,
          child: item.product?.primaryImage != null
              ? ProgressiveImage(
                  imageUrl: item.product!.primaryImage!,
                  width: 90,
                  height: 120,
                  fit: BoxFit.cover,
                )
              : const SizedBox(),
        ),
        const SizedBox(width: 20),
        
        // Details
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      prod.name,
                      style: AppTypography.heading.copyWith(
                        fontSize: 16,
                        color: AppColors.matteBlack,
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: () => provider.removeItem(item.id),
                    child: const Icon(Icons.close, size: 18, color: AppColors.mutedNeutral),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                'Size: ${item.variantId}',
                style: GoogleFonts.manrope(
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
                  color: AppColors.mutedNeutral,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                prod.formattedPrice,
                style: GoogleFonts.manrope(
                  fontSize: 13,
                  fontWeight: FontWeight.w400,
                  color: AppColors.charcoal,
                ),
              ),
              const SizedBox(height: 16),
              
              // Quantity controls
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  GestureDetector(
                    onTap: () => provider.updateQuantity(item.id, item.quantity - 1),
                    child: const Icon(Icons.remove, size: 16, color: AppColors.mutedNeutral),
                  ),
                  const SizedBox(width: 16),
                  Text(
                    '${item.quantity}',
                    style: GoogleFonts.manrope(
                      fontSize: 13,
                      fontWeight: FontWeight.w400,
                      color: AppColors.matteBlack,
                    ),
                  ),
                  const SizedBox(width: 16),
                  GestureDetector(
                    onTap: () => provider.updateQuantity(item.id, item.quantity + 1),
                    child: const Icon(Icons.add, size: 16, color: AppColors.mutedNeutral),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCheckoutSection(BuildContext context, CartProvider provider) {
    final paddingBottom = MediaQuery.of(context).padding.bottom;
    final pricing = provider.pricing;

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.softWhite,
        border: Border(top: BorderSide(color: AppColors.divider, width: 0.5)),
      ),
      padding: EdgeInsets.fromLTRB(24, 24, 24, paddingBottom + 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildTotalRow('Subtotal', pricing.formattedSubtotal),
          const SizedBox(height: 12),
          _buildTotalRow('Estimated Delivery', pricing.formattedShipping),
          const SizedBox(height: 12),
          _buildTotalRow('Tax', 'Included'),
          const SizedBox(height: 20),
          const Divider(color: AppColors.divider, height: 1, thickness: 0.5),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Total',
                style: AppTypography.heading.copyWith(
                  fontSize: 16,
                  color: AppColors.matteBlack,
                ),
              ),
              Text(
                pricing.formattedTotal,
                style: GoogleFonts.manrope(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: AppColors.matteBlack,
                ),
              ),
            ],
          ),
          const SizedBox(height: 32),
          
          // Checkout Button
          GestureDetector(
            onTap: provider.isSyncing ? null : () {},
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 18),
              decoration: BoxDecoration(
                color: AppColors.matteBlack,
                border: Border.all(color: AppColors.matteBlack, width: 0.8),
              ),
              child: Center(
                child: provider.isSyncing
                    ? const SizedBox(
                        height: 14,
                        width: 14,
                        child: CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation<Color>(AppColors.softWhite),
                          strokeWidth: 2,
                        ),
                      )
                    : Text(
                        'CHECKOUT',
                        style: GoogleFonts.manrope(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 3.0,
                          color: AppColors.softWhite,
                        ),
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTotalRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: GoogleFonts.manrope(
            fontSize: 13,
            fontWeight: FontWeight.w400,
            color: AppColors.mutedNeutral,
          ),
        ),
        Text(
          value,
          style: GoogleFonts.manrope(
            fontSize: 13,
            fontWeight: FontWeight.w400,
            color: AppColors.charcoal,
          ),
        ),
      ],
    );
  }
}
