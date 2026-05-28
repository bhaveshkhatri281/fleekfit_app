import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_typography.dart';
import '../../core/widgets/progressive_image.dart';
import '../../core/repositories/product_repository.dart';
import '../cart/cart_provider.dart';
import '../wishlist/wishlist_provider.dart';
import '../home/models/product_model.dart';

// ═══════════════════════════════════════════════════════
//  PRODUCT SCREEN — Data-driven product detail page
// ═══════════════════════════════════════════════════════

class ProductScreen extends StatefulWidget {
  final ProductModel product;

  const ProductScreen({super.key, required this.product});

  @override
  State<ProductScreen> createState() => _ProductScreenState();
}

class _ProductScreenState extends State<ProductScreen> {
  final PageController _imageController = PageController();
  int _currentImage = 0;
  int _selectedSize = -1;

  // Related products (loaded from DB)
  List<ProductModel> _relatedProducts = [];
  bool _loadingRelated = true;

  @override
  void initState() {
    super.initState();
    _loadRelatedProducts();
  }

  Future<void> _loadRelatedProducts() async {
    final repo = ProductRepository();
    final related = await repo.getRelatedProducts(
      widget.product.id,
      widget.product.categoryId,
      limit: 4,
    );
    if (mounted) {
      setState(() {
        _relatedProducts = related;
        _loadingRelated = false;
      });
    }
  }

  @override
  void dispose() {
    _imageController.dispose();
    super.dispose();
  }

  List<String> get _sizes => widget.product.sizes.isNotEmpty
      ? widget.product.sizes
      : ['XS', 'S', 'M', 'L', 'XL', 'XXL'];

  void _toggleWishlist() {
    context.read<WishlistProvider>().toggleItem(widget.product.id);
  }

  void _onAddToCart() async {
    final selectedSizeLabel = _selectedSize >= 0 ? _sizes[_selectedSize] : _sizes.first;

    // Call persistent cart provider
    await context.read<CartProvider>().addItem(widget.product.id, selectedSizeLabel, 1);

    if (mounted) {
      _showAddedToCartBottomSheet();
    }
  }

  void _showAddedToCartBottomSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.softWhite,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
      barrierColor: Colors.black.withValues(alpha: 0.15),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'ADDED TO BAG',
                style: AppTypography.label.copyWith(
                  fontSize: 10,
                  letterSpacing: 3.0,
                  color: AppColors.mutedNeutral,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                widget.product.name,
                style: AppTypography.heading.copyWith(
                  fontSize: 18,
                  color: AppColors.matteBlack,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'Size ${(_selectedSize >= 0 ? _sizes[_selectedSize] : _sizes.first)}',
                style: GoogleFonts.manrope(
                  fontSize: 13,
                  fontWeight: FontWeight.w400,
                  color: AppColors.charcoal,
                ),
              ),
              const SizedBox(height: 32),
              GestureDetector(
                onTap: () => Navigator.of(context).pop(),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  decoration: BoxDecoration(
                    color: AppColors.matteBlack,
                    border: Border.all(color: AppColors.matteBlack, width: 0.8),
                  ),
                  child: Center(
                    child: Text(
                      'CONTINUE',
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
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    return Scaffold(
      backgroundColor: AppColors.softWhite,
      body: Stack(
        children: [
          // ─── Scrollable content ───
          CustomScrollView(
            slivers: [
              SliverToBoxAdapter(child: _buildImageGallery(context)),
              SliverToBoxAdapter(child: _buildProductDetails()),
              SliverToBoxAdapter(child: _buildSizeSelector()),
              SliverToBoxAdapter(child: _buildDescription()),
              if (widget.product.material != null)
                SliverToBoxAdapter(child: _buildMaterialInfo()),
              SliverToBoxAdapter(child: _buildCompleteTheLook()),
              SliverToBoxAdapter(
                child: SizedBox(height: 80 + bottomPadding),
              ),
            ],
          ),

          // ─── Fixed top bar ───
          _buildTopBar(context),

          // ─── Fixed bottom action bar ───
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: _buildBottomActionBar(bottomPadding),
          ),
        ],
      ),
    );
  }

  // ─── Top Navigation Bar ───

  Widget _buildTopBar(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;

    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: Container(
        padding: EdgeInsets.only(top: topPadding, left: 16, right: 16),
        height: topPadding + 56,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            GestureDetector(
              onTap: () => Navigator.of(context).pop(),
              child: Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: AppColors.matteBlack.withValues(alpha: 0.2),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.arrow_back,
                  size: 20,
                  color: AppColors.softWhite,
                ),
              ),
            ),
            Consumer<WishlistProvider>(
              builder: (context, wishlist, _) {
                final isWishlisted = wishlist.isWishlisted(widget.product.id);
                return GestureDetector(
                  onTap: () => _toggleWishlist(),
                  child: Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: AppColors.matteBlack.withValues(alpha: 0.2),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      isWishlisted ? Icons.favorite : Icons.favorite_border,
                      size: 20,
                      color: AppColors.softWhite,
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  // ─── Section 1: Image Gallery ───

  Widget _buildImageGallery(BuildContext context) {
    final height = MediaQuery.of(context).size.height * 0.58;
    final images = widget.product.images;
    final hasImages = images.isNotEmpty;

    return SizedBox(
      height: height,
      child: Stack(
        children: [
          PageView.builder(
            controller: _imageController,
            onPageChanged: (i) => setState(() => _currentImage = i),
            itemCount: hasImages ? images.length : 1,
            itemBuilder: (context, index) {
              if (!hasImages) {
                return Container(color: widget.product.placeholderColor);
              }
              return ProgressiveImage(
                imageUrl: images[index],
                fit: BoxFit.cover,
              );
            },
          ),

          // Image counter
          if (hasImages && images.length > 1)
            Positioned(
              top: MediaQuery.of(context).padding.top + 64,
              right: 20,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.matteBlack.withValues(alpha: 0.25),
                  borderRadius: BorderRadius.circular(2),
                ),
                child: Text(
                  '${_currentImage + 1} / ${images.length}',
                  style: GoogleFonts.manrope(
                    fontSize: 10,
                    fontWeight: FontWeight.w400,
                    letterSpacing: 1.0,
                    color: AppColors.softWhite,
                  ),
                ),
              ),
            ),

          // Dots
          if (hasImages && images.length > 1)
            Positioned(
              left: 0,
              right: 0,
              bottom: 16,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(images.length, (index) {
                  final isActive = index == _currentImage;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeInOut,
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    width: isActive ? 20.0 : 6.0,
                    height: 6.0,
                    decoration: BoxDecoration(
                      color: isActive
                          ? AppColors.matteBlack
                          : AppColors.mutedNeutral.withValues(alpha: 0.5),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  );
                }),
              ),
            ),
        ],
      ),
    );
  }

  // ─── Section 2: Product Details ───

  Widget _buildProductDetails() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 28, 24, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.product.categoryLabel,
            style: AppTypography.label.copyWith(
              fontSize: 9,
              letterSpacing: 3.0,
              color: AppColors.mutedNeutral,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            widget.product.name,
            style: AppTypography.heading.copyWith(
              fontSize: 28,
              color: AppColors.matteBlack,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Text(
                widget.product.formattedPrice,
                style: GoogleFonts.manrope(
                  fontSize: 16,
                  fontWeight: FontWeight.w400,
                  color: AppColors.charcoal,
                ),
              ),
              if (widget.product.isOnSale) ...[
                const SizedBox(width: 10),
                Text(
                  widget.product.formattedCompareAtPrice!,
                  style: GoogleFonts.manrope(
                    fontSize: 13,
                    fontWeight: FontWeight.w400,
                    color: AppColors.mutedNeutral,
                    decoration: TextDecoration.lineThrough,
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 20),
          Container(height: 0.5, color: AppColors.divider),
        ],
      ),
    );
  }

  // ─── Section 3: Size Selector ───

  Widget _buildSizeSelector() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'SELECT SIZE',
                style: AppTypography.label.copyWith(
                  fontSize: 9,
                  letterSpacing: 3.0,
                  color: AppColors.mutedNeutral,
                ),
              ),
              Text(
                'Size Guide',
                style: GoogleFonts.manrope(
                  fontSize: 10,
                  fontWeight: FontWeight.w400,
                  color: AppColors.mutedNeutral,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: List.generate(_sizes.length, (index) {
              final isSelected = index == _selectedSize;
              return Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _selectedSize = index),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: EdgeInsets.only(
                      right: index < _sizes.length - 1 ? 8 : 0,
                    ),
                    height: 44,
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.matteBlack
                          : AppColors.softWhite,
                      border: isSelected
                          ? null
                          : Border.all(color: AppColors.divider, width: 0.8),
                    ),
                    child: Center(
                      child: Text(
                        _sizes[index],
                        style: GoogleFonts.manrope(
                          fontSize: 12,
                          fontWeight: FontWeight.w400,
                          letterSpacing: 0.5,
                          color: isSelected
                              ? AppColors.softWhite
                              : AppColors.charcoal,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 24),
          Container(height: 0.5, color: AppColors.divider),
        ],
      ),
    );
  }

  // ─── Section 4: Description ───

  Widget _buildDescription() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'DETAILS',
            style: AppTypography.label.copyWith(
              fontSize: 9,
              letterSpacing: 3.0,
              color: AppColors.mutedNeutral,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            widget.product.description,
            style: GoogleFonts.manrope(
              fontSize: 13,
              fontWeight: FontWeight.w400,
              color: AppColors.charcoal,
              height: 1.7,
            ),
          ),
          const SizedBox(height: 24),
          Container(height: 0.5, color: AppColors.divider),
        ],
      ),
    );
  }

  // ─── Material Info ───

  Widget _buildMaterialInfo() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'MATERIAL & CARE',
            style: AppTypography.label.copyWith(
              fontSize: 9,
              letterSpacing: 3.0,
              color: AppColors.mutedNeutral,
            ),
          ),
          const SizedBox(height: 14),
          if (widget.product.material != null)
            _materialRow('Material', widget.product.material!),
          if (widget.product.careInstructions != null)
            _materialRow('Care', widget.product.careInstructions!),
          if (widget.product.colors.isNotEmpty)
            _materialRow('Colors', widget.product.colors.join(', ')),
          const SizedBox(height: 24),
          Container(height: 0.5, color: AppColors.divider),
        ],
      ),
    );
  }

  Widget _materialRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              label,
              style: GoogleFonts.manrope(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: AppColors.charcoal,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: GoogleFonts.manrope(
                fontSize: 12,
                fontWeight: FontWeight.w400,
                color: AppColors.mutedNeutral,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─── Section 5: Complete the Look (from related products) ───

  Widget _buildCompleteTheLook() {
    if (_loadingRelated) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(24, 28, 24, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Complete the Look',
              style: AppTypography.heading.copyWith(
                fontSize: 22,
                color: AppColors.matteBlack,
              ),
            ),
            const SizedBox(height: 18),
            SizedBox(
              height: 230,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: 3,
                separatorBuilder: (_, __) => const SizedBox(width: 14),
                itemBuilder: (_, __) => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 150,
                      height: 180,
                      color: const Color(0xFFE8E0D0).withValues(alpha: 0.5),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      width: 100,
                      height: 12,
                      color: const Color(0xFFE8E0D0).withValues(alpha: 0.5),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    }

    if (_relatedProducts.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 28, 24, 0),
          child: Text(
            'Complete the Look',
            style: AppTypography.heading.copyWith(
              fontSize: 22,
              color: AppColors.matteBlack,
            ),
          ),
        ),
        const SizedBox(height: 18),
        SizedBox(
          height: 265,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 24),
            itemCount: _relatedProducts.length,
            separatorBuilder: (_, __) => const SizedBox(width: 14),
            itemBuilder: (context, index) {
              final p = _relatedProducts[index];
              return GestureDetector(
                onTap: () {
                  Navigator.of(context).push(
                    PageRouteBuilder(
                      pageBuilder: (c, a, s) => ProductScreen(product: p),
                      transitionsBuilder: (c, a, s, child) =>
                          FadeTransition(opacity: a, child: child),
                      transitionDuration: const Duration(milliseconds: 350),
                    ),
                  );
                },
                child: SizedBox(
                  width: 150,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (p.primaryImage != null)
                        ProgressiveImage(
                          imageUrl: p.primaryImage!,
                          width: 150,
                          height: 200,
                          fit: BoxFit.cover,
                        )
                      else
                        Container(
                          width: 150,
                          height: 200,
                          color: p.placeholderColor,
                        ),
                      const SizedBox(height: 10),
                      Text(
                        p.name,
                        style: GoogleFonts.manrope(
                          fontSize: 12,
                          fontWeight: FontWeight.w400,
                          color: AppColors.charcoal,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 3),
                      Text(
                        p.formattedPrice,
                        style: GoogleFonts.manrope(
                          fontSize: 11,
                          fontWeight: FontWeight.w400,
                          color: AppColors.mutedNeutral,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  // ─── Bottom Action Bar ───

  Widget _buildBottomActionBar(double bottomPadding) {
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
      child: Row(
        children: [
          // Wishlist button
          Expanded(
            flex: 35,
            child: SizedBox(
              height: 50,
              child: TextButton(
                onPressed: () => _toggleWishlist(),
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
                  'WISHLIST',
                  style: GoogleFonts.manrope(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 2.5,
                    color: AppColors.matteBlack,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),

          // Add to Cart button
          Expanded(
            flex: 65,
            child: SizedBox(
              height: 50,
              child: TextButton(
                onPressed: _onAddToCart,
                style: TextButton.styleFrom(
                  backgroundColor: AppColors.matteBlack,
                  shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.zero,
                  ),
                  splashFactory: NoSplash.splashFactory,
                ),
                child: Text(
                  'ADD TO CART',
                  style: GoogleFonts.manrope(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 2.5,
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
}
