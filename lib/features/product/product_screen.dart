import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_typography.dart';
import '../cart/cart_model.dart';
import '../cart/cart_provider.dart';
import '../wishlist/wishlist_provider.dart';
import 'product_model.dart';

// ─── Companion products for "Complete the Look" ───

const _companionProducts = [
  ProductModel(
    id: 'c1',
    name: 'Merino Turtleneck',
    price: '₹4,490',
    category: 'KNITWEAR',
    imageColors: [Color(0xFFD5CFC5)],
  ),
  ProductModel(
    id: 'c2',
    name: 'Relaxed Wool Trousers',
    price: '₹4,990',
    category: 'BOTTOMS',
    imageColors: [Color(0xFFE0D8CC)],
  ),
  ProductModel(
    id: 'c3',
    name: 'Leather Chelsea Boots',
    price: '₹8,990',
    category: 'FOOTWEAR',
    imageColors: [Color(0xFFD8D2C8)],
  ),
];

const _sizes = ['XS', 'S', 'M', 'L', 'XL', 'XXL'];

// ═══════════════════════════════════════════════════════
//  PRODUCT SCREEN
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

  @override
  void dispose() {
    _imageController.dispose();
    super.dispose();
  }

  void _toggleWishlist() {
    final priceStr = widget.product.price
        .replaceAll('₹', '')
        .replaceAll(',', '')
        .trim();
    final priceValue = double.tryParse(priceStr) ?? 0;

    context.read<WishlistProvider>().toggleItem(WishlistItem(
      id: widget.product.id,
      name: widget.product.name,
      category: widget.product.category,
      price: priceValue,
      imageColor: widget.product.imageColors.first,
    ));
  }

  void _onAddToCart() {
    final selectedSizeLabel =
        _selectedSize >= 0 ? _sizes[_selectedSize] : 'M';

    // Parse price string to double
    final priceStr = widget.product.price
        .replaceAll('₹', '')
        .replaceAll(',', '')
        .trim();
    final priceValue = double.tryParse(priceStr) ?? 0;

    final cartItem = CartItem(
      id: '${widget.product.id}_$selectedSizeLabel',
      name: widget.product.name,
      category: widget.product.category,
      size: selectedSizeLabel,
      price: priceValue,
      quantity: 1,
      imageColor: widget.product.imageColors.first,
    );

    context.read<CartProvider>().addItem(cartItem);

    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Added to cart',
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
              // Section 1: Image gallery
              SliverToBoxAdapter(child: _buildImageGallery(context)),

              // Section 2: Product details
              SliverToBoxAdapter(child: _buildProductDetails()),

              // Section 3: Size selector
              SliverToBoxAdapter(child: _buildSizeSelector()),

              // Section 4: Description
              SliverToBoxAdapter(child: _buildDescription()),

              // Section 5: Complete the look
              SliverToBoxAdapter(child: _buildCompleteTheLook()),

              // Bottom padding for action bar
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
            // Back arrow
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

            // Wishlist heart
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
    final images = widget.product.imageColors;

    return SizedBox(
      height: height,
      child: Stack(
        children: [
          // Swipeable images
          PageView.builder(
            controller: _imageController,
            onPageChanged: (i) => setState(() => _currentImage = i),
            itemCount: images.length,
            itemBuilder: (context, index) {
              return Container(color: images[index]);
            },
          ),

          // Image count label — top right
          Positioned(
            top: MediaQuery.of(context).padding.top + 64,
            right: 20,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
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

          // Dot indicator — bottom center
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
          // Category
          Text(
            widget.product.category,
            style: AppTypography.label.copyWith(
              fontSize: 9,
              letterSpacing: 3.0,
              color: AppColors.mutedNeutral,
            ),
          ),
          const SizedBox(height: 8),

          // Product name
          Text(
            widget.product.name,
            style: AppTypography.heading.copyWith(
              fontSize: 28,
              color: AppColors.matteBlack,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 10),

          // Price
          Text(
            widget.product.price,
            style: GoogleFonts.manrope(
              fontSize: 16,
              fontWeight: FontWeight.w400,
              color: AppColors.charcoal,
            ),
          ),
          const SizedBox(height: 20),

          // Divider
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
          // Label + Size Guide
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

          // Size boxes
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
                          : Border.all(
                              color: AppColors.divider,
                              width: 0.8,
                            ),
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
          const SizedBox(height: 8),

          Text(
            'Read More',
            style: GoogleFonts.manrope(
              fontSize: 11,
              fontWeight: FontWeight.w400,
              color: AppColors.mutedNeutral,
            ),
          ),

          const SizedBox(height: 24),
          Container(height: 0.5, color: AppColors.divider),
        ],
      ),
    );
  }

  // ─── Section 5: Complete the Look ───

  Widget _buildCompleteTheLook() {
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
          height: 230,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 24),
            itemCount: _companionProducts.length,
            separatorBuilder: (_, __) => const SizedBox(width: 14),
            itemBuilder: (context, index) {
              final p = _companionProducts[index];
              return SizedBox(
                width: 150,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Image placeholder
                    Container(
                      width: 150,
                      height: 180,
                      color: p.imageColors.first,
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
                      p.price,
                      style: GoogleFonts.manrope(
                        fontSize: 11,
                        fontWeight: FontWeight.w400,
                        color: AppColors.mutedNeutral,
                      ),
                    ),
                  ],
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
          // Wishlist button — 35%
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

          // Add to Cart button — 65%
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
