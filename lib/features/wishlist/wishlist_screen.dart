import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_typography.dart';
import '../../core/widgets/progressive_image.dart';
import '../cart/cart_provider.dart';
import '../home/home_screen.dart';
import 'wishlist_provider.dart';
import 'models/wishlist_item_model.dart';

class WishlistScreen extends StatefulWidget {
  const WishlistScreen({super.key});

  @override
  State<WishlistScreen> createState() => _WishlistScreenState();
}

class _WishlistScreenState extends State<WishlistScreen> {
  bool _isGridView = true;

  void _moveToBag(WishlistItemModel item) async {
    final prod = item.product;
    if (prod == null) return;

    final cart = context.read<CartProvider>();
    final wishlist = context.read<WishlistProvider>();

    // Add to cart with default size
    final size = prod.sizes.isNotEmpty ? prod.sizes.first : 'M';
    await cart.addItem(prod.id, size, 1);
    
    // Optionally remove from wishlist automatically to feel like "moving"
    await wishlist.removeItem(prod.id);

    if (mounted) {
      _showMovedToBagBottomSheet(prod.name, size);
    }
  }

  void _showMovedToBagBottomSheet(String name, String size) {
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
                'MOVED TO BAG',
                style: AppTypography.label.copyWith(
                  fontSize: 10,
                  letterSpacing: 3.0,
                  color: AppColors.mutedNeutral,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                name,
                style: AppTypography.heading.copyWith(
                  fontSize: 18,
                  color: AppColors.matteBlack,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'Size $size',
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

  void _showSortSheet() {
    final wishlist = context.read<WishlistProvider>();

    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.softWhite,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
      builder: (context) => StatefulBuilder(
        builder: (context, setSheetState) {
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 32,
                      height: 3,
                      decoration: BoxDecoration(
                        color: AppColors.divider,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'SORT BY',
                    style: GoogleFonts.manrope(
                      fontSize: 9,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 3.0,
                      color: AppColors.mutedNeutral,
                    ),
                  ),
                  const SizedBox(height: 18),
                  _sortOption('Recently Added', WishlistSort.recentlyAdded, wishlist, setSheetState),
                  const SizedBox(height: 14),
                  _sortOption('Price: Low to High', WishlistSort.priceLowToHigh, wishlist, setSheetState),
                  const SizedBox(height: 14),
                  _sortOption('Price: High to Low', WishlistSort.priceHighToLow, wishlist, setSheetState),
                  const SizedBox(height: 10),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _sortOption(String label, WishlistSort sort, WishlistProvider wishlist, StateSetter setSheetState) {
    final isSelected = wishlist.currentSort == sort;
    return GestureDetector(
      onTap: () {
        wishlist.setSort(sort);
        setSheetState(() {});
        Navigator.pop(context);
      },
      behavior: HitTestBehavior.opaque,
      child: Row(
        children: [
          Container(
            width: 16,
            height: 16,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: isSelected ? AppColors.matteBlack : AppColors.mutedNeutral,
                width: 1.0,
              ),
            ),
            child: isSelected
                ? Center(
                    child: Container(
                      width: 7,
                      height: 7,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.matteBlack,
                      ),
                    ),
                  )
                : null,
          ),
          const SizedBox(width: 12),
          Text(
            label,
            style: GoogleFonts.manrope(
              fontSize: 13,
              fontWeight: FontWeight.w400,
              color: isSelected ? AppColors.matteBlack : AppColors.charcoal,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<WishlistProvider>(
      builder: (context, wishlist, _) {
        if (wishlist.isLoading && wishlist.isEmpty) {
          return const Scaffold(
            backgroundColor: AppColors.softWhite,
            body: Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(AppColors.matteBlack),
                strokeWidth: 2,
              ),
            ),
          );
        }

        return Scaffold(
          backgroundColor: AppColors.softWhite,
          body: Column(
            children: [
              _buildTopBar(),
              if (!wishlist.isEmpty) _buildSubBar(wishlist),
              Expanded(
                child: wishlist.isEmpty
                    ? _buildEmptyState()
                    : _isGridView
                        ? _buildGridView(wishlist)
                        : _buildListView(wishlist),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTopBar() {
    final topPadding = MediaQuery.of(context).padding.top;
    return Container(
      padding: EdgeInsets.only(top: topPadding, left: 16, right: 16),
      decoration: const BoxDecoration(
        color: AppColors.softWhite,
        border: Border(bottom: BorderSide(color: AppColors.divider, width: 0.5)),
      ),
      child: SizedBox(
        height: 56,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const SizedBox(width: 40),
            Text(
              'SAVED PIECES',
              style: AppTypography.heading.copyWith(
                fontSize: 14,
                letterSpacing: 4.0,
                color: AppColors.matteBlack,
              ),
            ),
            GestureDetector(
              onTap: () => setState(() => _isGridView = !_isGridView),
              child: SizedBox(
                width: 40,
                child: Align(
                  alignment: Alignment.centerRight,
                  child: Icon(
                    _isGridView ? Icons.view_list_outlined : Icons.grid_view_outlined,
                    size: 20,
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

  Widget _buildSubBar(WishlistProvider wishlist) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            '${wishlist.itemCount} Pieces',
            style: GoogleFonts.manrope(
              fontSize: 11,
              fontWeight: FontWeight.w400,
              color: AppColors.mutedNeutral,
            ),
          ),
          GestureDetector(
            onTap: _showSortSheet,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'SORT',
                  style: GoogleFonts.manrope(
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 1.5,
                    color: AppColors.matteBlack,
                  ),
                ),
                const SizedBox(width: 4),
                const Icon(
                  Icons.keyboard_arrow_down,
                  size: 16,
                  color: AppColors.matteBlack,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 48),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.favorite_border,
              size: 56,
              color: AppColors.mutedNeutral.withValues(alpha: 0.5),
            ),
            const SizedBox(height: 24),
            Text(
              'Nothing saved yet.',
              style: AppTypography.heading.copyWith(
                fontSize: 22,
                color: AppColors.matteBlack,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Save timeless pieces and curate your personal collection.',
              style: GoogleFonts.manrope(
                fontSize: 13,
                fontWeight: FontWeight.w400,
                color: AppColors.mutedNeutral,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: TextButton(
                onPressed: () => HomeScreen.switchTab(context, 0),
                style: TextButton.styleFrom(
                  backgroundColor: AppColors.matteBlack,
                  shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.zero,
                  ),
                  splashFactory: NoSplash.splashFactory,
                ),
                child: Text(
                  'DISCOVER COLLECTIONS',
                  style: GoogleFonts.manrope(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 3.0,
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

  Widget _buildGridView(WishlistProvider wishlist) {
    final items = wishlist.items;
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      child: GridView.builder(
        key: const ValueKey('grid'),
        padding: const EdgeInsets.fromLTRB(24, 4, 24, 32),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 16,
          mainAxisSpacing: 24,
          childAspectRatio: 0.52,
        ),
        itemCount: items.length,
        itemBuilder: (context, index) {
          final item = items[index];
          final isLeftColumn = index % 2 == 0;
          final imageHeight = isLeftColumn ? 210.0 : 190.0;
          return _GridCard(
            item: item,
            imageHeight: imageHeight,
            onRemove: () => wishlist.removeItem(item.productId),
            onMoveToBag: () => _moveToBag(item),
          );
        },
      ),
    );
  }

  Widget _buildListView(WishlistProvider wishlist) {
    final items = wishlist.items;
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      child: ListView.builder(
        key: const ValueKey('list'),
        padding: const EdgeInsets.fromLTRB(0, 4, 0, 32),
        itemCount: items.length,
        itemBuilder: (context, index) {
          final item = items[index];
          return _ListCard(
            item: item,
            onRemove: () => wishlist.removeItem(item.productId),
            onMoveToBag: () => _moveToBag(item),
          );
        },
      ),
    );
  }
}

class _GridCard extends StatelessWidget {
  final WishlistItemModel item;
  final double imageHeight;
  final VoidCallback onRemove;
  final VoidCallback onMoveToBag;

  const _GridCard({
    required this.item,
    required this.imageHeight,
    required this.onRemove,
    required this.onMoveToBag,
  });

  @override
  Widget build(BuildContext context) {
    final prod = item.product;
    if (prod == null) return const SizedBox();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Stack(
          children: [
            Container(
              width: double.infinity,
              height: imageHeight,
              color: prod.placeholderColor,
              child: item.product?.primaryImage != null
                  ? ProgressiveImage(
                      imageUrl: item.product!.primaryImage!,
                      fit: BoxFit.cover,
                    )
                  : const SizedBox(),
            ),
            Positioned(
              top: 10,
              right: 10,
              child: GestureDetector(
                onTap: onRemove,
                child: const Icon(
                  Icons.favorite,
                  size: 18,
                  color: AppColors.matteBlack,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                prod.categoryLabel.toUpperCase(),
                style: GoogleFonts.manrope(
                  fontSize: 8,
                  fontWeight: FontWeight.w500,
                  letterSpacing: 2.0,
                  color: AppColors.mutedNeutral,
                ),
              ),
              Text(
                prod.name,
                style: AppTypography.heading.copyWith(
                  fontSize: 14,
                  color: AppColors.matteBlack,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                prod.formattedPrice,
                style: GoogleFonts.manrope(
                  fontSize: 11,
                  fontWeight: FontWeight.w400,
                  color: AppColors.mutedNeutral,
                ),
              ),
              GestureDetector(
                onTap: onMoveToBag,
                child: Text(
                  'MOVE TO BAG',
                  style: GoogleFonts.manrope(
                    fontSize: 9,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 2.0,
                    color: AppColors.matteBlack,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ListCard extends StatelessWidget {
  final WishlistItemModel item;
  final VoidCallback onRemove;
  final VoidCallback onMoveToBag;

  const _ListCard({
    required this.item,
    required this.onRemove,
    required this.onMoveToBag,
  });

  @override
  Widget build(BuildContext context) {
    final prod = item.product;
    if (prod == null) return const SizedBox();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 100,
                height: 130,
                color: prod.placeholderColor,
                child: prod.primaryImage != null
                    ? ProgressiveImage(
                        imageUrl: prod.primaryImage!,
                        fit: BoxFit.cover,
                      )
                    : const SizedBox(),
              ),
              const SizedBox(width: 18),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      prod.categoryLabel.toUpperCase(),
                      style: GoogleFonts.manrope(
                        fontSize: 8,
                        fontWeight: FontWeight.w500,
                        letterSpacing: 2.0,
                        color: AppColors.mutedNeutral,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      prod.name,
                      style: AppTypography.heading.copyWith(
                        fontSize: 16,
                        color: AppColors.matteBlack,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      prod.formattedPrice,
                      style: GoogleFonts.manrope(
                        fontSize: 13,
                        fontWeight: FontWeight.w400,
                        color: AppColors.mutedNeutral,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        GestureDetector(
                          onTap: onMoveToBag,
                          child: Text(
                            'MOVE TO BAG',
                            style: GoogleFonts.manrope(
                              fontSize: 9,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 2.0,
                              color: AppColors.matteBlack,
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Container(
                            width: 0.5,
                            height: 10,
                            color: AppColors.divider,
                          ),
                        ),
                        GestureDetector(
                          onTap: onRemove,
                          child: Text(
                            'REMOVE',
                            style: GoogleFonts.manrope(
                              fontSize: 9,
                              fontWeight: FontWeight.w500,
                              letterSpacing: 2.0,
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
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Container(height: 0.5, color: AppColors.divider),
        ),
      ],
    );
  }
}
