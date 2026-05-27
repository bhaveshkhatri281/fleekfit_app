import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_typography.dart';
import '../cart/cart_model.dart';
import '../cart/cart_provider.dart';
import '../home/home_screen.dart';
import 'wishlist_provider.dart';

class WishlistScreen extends StatefulWidget {
  const WishlistScreen({super.key});

  @override
  State<WishlistScreen> createState() => _WishlistScreenState();
}

class _WishlistScreenState extends State<WishlistScreen> {
  bool _isGridView = true;

  void _addToBag(WishlistItem item) {
    final cart = context.read<CartProvider>();
    cart.addItem(CartItem(
      id: '${item.id}_M',
      name: item.name,
      category: item.category,
      size: 'M',
      price: item.price,
      quantity: 1,
      imageColor: item.imageColor,
    ));

    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Added to bag',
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

  void _showShareSnackbar() {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Sharing coming soon',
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
                  // Handle bar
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

                  _sortOption(
                    'Recently Added',
                    WishlistSort.recentlyAdded,
                    wishlist,
                    setSheetState,
                  ),
                  const SizedBox(height: 14),
                  _sortOption(
                    'Price: Low to High',
                    WishlistSort.priceLowToHigh,
                    wishlist,
                    setSheetState,
                  ),
                  const SizedBox(height: 14),
                  _sortOption(
                    'Price: High to Low',
                    WishlistSort.priceHighToLow,
                    wishlist,
                    setSheetState,
                  ),
                  const SizedBox(height: 10),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _sortOption(
    String label,
    WishlistSort sort,
    WishlistProvider wishlist,
    StateSetter setSheetState,
  ) {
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
        return Column(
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
        );
      },
    );
  }

  // ─── Top Bar ───

  Widget _buildTopBar() {
    final topPadding = MediaQuery.of(context).padding.top;

    return Container(
      padding: EdgeInsets.only(top: topPadding, left: 16, right: 16),
      decoration: const BoxDecoration(
        color: AppColors.softWhite,
        border: Border(
          bottom: BorderSide(color: AppColors.divider, width: 0.5),
        ),
      ),
      child: SizedBox(
        height: 56,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Share
            GestureDetector(
              onTap: _showShareSnackbar,
              child: Text(
                'SHARE',
                style: GoogleFonts.manrope(
                  fontSize: 9,
                  fontWeight: FontWeight.w500,
                  letterSpacing: 2.0,
                  color: AppColors.mutedNeutral,
                ),
              ),
            ),

            // Title
            Text(
              'SAVED PIECES',
              style: AppTypography.heading.copyWith(
                fontSize: 18,
                letterSpacing: 3.0,
                color: AppColors.matteBlack,
              ),
            ),

            // Grid toggle
            GestureDetector(
              onTap: () => setState(() => _isGridView = !_isGridView),
              child: Icon(
                _isGridView ? Icons.view_list_outlined : Icons.grid_view_outlined,
                size: 20,
                color: AppColors.matteBlack,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── Sub Bar (Count + Sort) ───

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

  // ─── Empty State ───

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
              'Save pieces you love and find them here.',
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
                  'EXPLORE NEW ARRIVALS',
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

  // ─── Grid View ───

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
          mainAxisSpacing: 20,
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
            onRemove: () => wishlist.removeItem(item.id),
            onAddToBag: () => _addToBag(item),
          );
        },
      ),
    );
  }

  // ─── List View ───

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
            onRemove: () => wishlist.removeItem(item.id),
            onAddToBag: () => _addToBag(item),
          );
        },
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════
//  GRID CARD
// ═══════════════════════════════════════════════════════

class _GridCard extends StatelessWidget {
  final WishlistItem item;
  final double imageHeight;
  final VoidCallback onRemove;
  final VoidCallback onAddToBag;

  const _GridCard({
    required this.item,
    required this.imageHeight,
    required this.onRemove,
    required this.onAddToBag,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Image placeholder + heart
        Stack(
          children: [
            Container(
              width: double.infinity,
              height: imageHeight,
              color: item.imageColor,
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

        // Text content — Expanded to fill remaining space without overflow
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Category
              Text(
                item.category.toUpperCase(),
                style: GoogleFonts.manrope(
                  fontSize: 8,
                  fontWeight: FontWeight.w500,
                  letterSpacing: 2.0,
                  color: AppColors.mutedNeutral,
                ),
              ),

              // Name
              Text(
                item.name,
                style: AppTypography.heading.copyWith(
                  fontSize: 14,
                  color: AppColors.matteBlack,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),

              // Price
              Text(
                '₹${item.price.toStringAsFixed(0)}',
                style: GoogleFonts.manrope(
                  fontSize: 11,
                  fontWeight: FontWeight.w400,
                  color: AppColors.mutedNeutral,
                ),
              ),

              // ADD TO BAG link
              GestureDetector(
                onTap: onAddToBag,
                child: Text(
                  'ADD TO BAG',
                  style: GoogleFonts.manrope(
                    fontSize: 9,
                    fontWeight: FontWeight.w500,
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

// ═══════════════════════════════════════════════════════
//  LIST CARD
// ═══════════════════════════════════════════════════════

class _ListCard extends StatelessWidget {
  final WishlistItem item;
  final VoidCallback onRemove;
  final VoidCallback onAddToBag;

  const _ListCard({
    required this.item,
    required this.onRemove,
    required this.onAddToBag,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Image placeholder
              Container(
                width: 100,
                height: 120,
                color: item.imageColor,
              ),
              const SizedBox(width: 18),

              // Details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Category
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

                    // Name
                    Text(
                      item.name,
                      style: AppTypography.heading.copyWith(
                        fontSize: 16,
                        color: AppColors.matteBlack,
                      ),
                    ),
                    const SizedBox(height: 4),

                    // Price
                    Text(
                      '₹${item.price.toStringAsFixed(0)}',
                      style: GoogleFonts.manrope(
                        fontSize: 13,
                        fontWeight: FontWeight.w400,
                        color: AppColors.mutedNeutral,
                      ),
                    ),
                    const SizedBox(height: 10),

                    // Size pills
                    Row(
                      children: ['XS', 'S', 'M', 'L', 'XL']
                          .map((s) => Padding(
                                padding: const EdgeInsets.only(right: 6),
                                child: Container(
                                  width: 30,
                                  height: 26,
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                      color: s == 'M'
                                          ? AppColors.matteBlack
                                          : AppColors.divider,
                                      width: s == 'M' ? 1.0 : 0.8,
                                    ),
                                    color: s == 'M'
                                        ? AppColors.matteBlack
                                        : AppColors.softWhite,
                                  ),
                                  child: Center(
                                    child: Text(
                                      s,
                                      style: GoogleFonts.manrope(
                                        fontSize: 9,
                                        fontWeight: FontWeight.w400,
                                        color: s == 'M'
                                            ? AppColors.softWhite
                                            : AppColors.charcoal,
                                      ),
                                    ),
                                  ),
                                ),
                              ))
                          .toList(),
                    ),
                    const SizedBox(height: 12),

                    // ADD TO BAG + REMOVE
                    Row(
                      children: [
                        GestureDetector(
                          onTap: onAddToBag,
                          child: Text(
                            'ADD TO BAG',
                            style: GoogleFonts.manrope(
                              fontSize: 9,
                              fontWeight: FontWeight.w500,
                              letterSpacing: 2.0,
                              color: AppColors.matteBlack,
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 10),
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
        // Divider
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Container(height: 0.5, color: AppColors.divider),
        ),
      ],
    );
  }
}
