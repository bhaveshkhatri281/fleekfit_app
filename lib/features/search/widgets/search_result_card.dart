import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_typography.dart';
import '../../../core/widgets/progressive_image.dart';
import '../../home/models/product_model.dart';
import '../../product/product_screen.dart';
import '../../home/providers/product_provider.dart';

class SearchResultCard extends StatelessWidget {
  final ProductModel product;

  const SearchResultCard({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        // Track analytics
        context.read<ProductProvider>().trackViewProduct(product.id);
        
        Navigator.of(context).push(
          PageRouteBuilder(
            pageBuilder: (context, animation, secondaryAnimation) =>
                ProductScreen(product: product),
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              return FadeTransition(opacity: animation, child: child);
            },
            transitionDuration: const Duration(milliseconds: 350),
          ),
        );
      },
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image
            Container(
              width: 80,
              height: 100,
              color: product.placeholderColor,
              child: product.primaryImage != null
                  ? ProgressiveImage(
                      imageUrl: product.primaryImage!,
                      width: 80,
                      height: 100,
                      fit: BoxFit.cover,
                    )
                  : const SizedBox(),
            ),
            const SizedBox(width: 16),
            // Details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.categoryLabel,
                    style: AppTypography.label.copyWith(
                      fontSize: 8,
                      letterSpacing: 2.0,
                      color: AppColors.mutedNeutral,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    product.name,
                    style: AppTypography.heading.copyWith(
                      fontSize: 16,
                      color: AppColors.matteBlack,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    product.formattedPrice,
                    style: GoogleFonts.manrope(
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                      color: AppColors.charcoal,
                    ),
                  ),
                ],
              ),
            ),
            // Arrow
            const Padding(
              padding: EdgeInsets.only(top: 8),
              child: Icon(
                Icons.arrow_forward_ios,
                size: 14,
                color: AppColors.mutedNeutral,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
