import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_typography.dart';
import '../cart/cart_model.dart';
import '../cart/cart_provider.dart';

// ═══════════════════════════════════════════════════════
//  DATA
// ═══════════════════════════════════════════════════════

class _Category {
  final String name;
  final Color color;
  const _Category(this.name, this.color);
}

const _categories = [
  _Category('Minimal Edit', Color(0xFF2A2A2A)),
  _Category('Autumn Looks', Color(0xFF2E2820)),
  _Category('Smart Casual', Color(0xFF3A3830)),
  _Category('Evening Wear', Color(0xFF252830)),
  _Category('Resort Collection', Color(0xFF322820)),
  _Category('Street Style', Color(0xFF2A2A2A)),
];

class _OutfitCard {
  final String id;
  final String title;
  final String tags;
  final Color color;
  final double leftHeight;
  final double rightHeight;

  const _OutfitCard({
    required this.id,
    required this.title,
    required this.tags,
    required this.color,
    this.leftHeight = 240,
    this.rightHeight = 280,
  });
}

const _outfitCards = [
  _OutfitCard(id: 'o1', title: 'The Minimal Monday', tags: 'Coat +3', color: Color(0xFFD2CCC2), leftHeight: 240, rightHeight: 280),
  _OutfitCard(id: 'o2', title: 'Evening in Stockholm', tags: 'Blazer +2', color: Color(0xFF3A3530), leftHeight: 300, rightHeight: 220),
  _OutfitCard(id: 'o3', title: 'Weekend Layers', tags: 'Knit +4', color: Color(0xFFE0D8CC), leftHeight: 260, rightHeight: 310),
  _OutfitCard(id: 'o4', title: 'The Quiet Luxury', tags: 'Trousers +2', color: Color(0xFFD5CFC5), leftHeight: 240, rightHeight: 280),
  _OutfitCard(id: 'o5', title: 'Office Elegance', tags: 'Shirt +3', color: Color(0xFF2E2820), leftHeight: 300, rightHeight: 220),
  _OutfitCard(id: 'o6', title: 'Resort Mornings', tags: 'Linen +2', color: Color(0xFFE8E0D0), leftHeight: 260, rightHeight: 310),
];

class _Creator {
  final String name;
  final String lookCount;
  final Color avatarColor;
  final List<Color> previews;

  const _Creator({
    required this.name,
    required this.lookCount,
    required this.avatarColor,
    required this.previews,
  });
}

const _creators = [
  _Creator(name: 'Anya K.', lookCount: '12 Looks', avatarColor: Color(0xFFE8E0D0), previews: [Color(0xFFD2CCC2), Color(0xFF3A3530), Color(0xFFE0D8CC)]),
  _Creator(name: 'Marcus L.', lookCount: '8 Looks', avatarColor: Color(0xFFD5CFC5), previews: [Color(0xFF2E2820), Color(0xFFD5CFC5), Color(0xFFE8E0D0)]),
  _Creator(name: 'Sofia R.', lookCount: '15 Looks', avatarColor: Color(0xFFE0D8CC), previews: [Color(0xFFE8E0D0), Color(0xFF3A3530), Color(0xFFD2CCC2)]),
  _Creator(name: 'James T.', lookCount: '6 Looks', avatarColor: Color(0xFFD2CCC2), previews: [Color(0xFFD5CFC5), Color(0xFF2E2820), Color(0xFFE0D8CC)]),
];

class _RecentProduct {
  final String name;
  final String price;
  final Color color;
  const _RecentProduct(this.name, this.price, this.color);
}

const _recentProducts = [
  _RecentProduct('Merino Turtleneck', '₹4,490', Color(0xFFD5CFC5)),
  _RecentProduct('Relaxed Trousers', '₹4,990', Color(0xFFE0D8CC)),
  _RecentProduct('Chelsea Boots', '₹8,990', Color(0xFFD8D2C8)),
  _RecentProduct('Linen Blazer', '₹6,490', Color(0xFFE8E0D0)),
];

// ═══════════════════════════════════════════════════════
//  DISCOVER SCREEN
// ═══════════════════════════════════════════════════════

class DiscoverScreen extends StatefulWidget {
  const DiscoverScreen({super.key});

  @override
  State<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends State<DiscoverScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocus = FocusNode();
  int _activeCategory = -1;
  final Set<int> _followedCreators = {};

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  void _addToBag(String name, double price, Color color) {
    context.read<CartProvider>().addItem(CartItem(
      id: '${name.hashCode}_M',
      name: name,
      category: 'Apparel',
      size: 'M',
      price: price,
      quantity: 1,
      imageColor: color,
    ));
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Added to bag',
          style: GoogleFonts.manrope(fontSize: 13, fontWeight: FontWeight.w400, color: AppColors.softWhite),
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
    return GestureDetector(
      onTap: () => _searchFocus.unfocus(),
      child: Column(
        children: [
          _buildTopBar(context),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSearchBar(),
                  const SizedBox(height: 24),
                  _buildTrendingCategories(),
                  const SizedBox(height: 28),
                  _buildOutfitFeed(),
                  const SizedBox(height: 28),
                  _buildCreatorCollections(),
                  const SizedBox(height: 28),
                  _buildMoodBoardBanner(),
                  const SizedBox(height: 28),
                  _buildRecentlyViewed(),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─── Top Bar ───

  Widget _buildTopBar(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;
    return Container(
      padding: EdgeInsets.only(top: topPadding),
      decoration: const BoxDecoration(
        color: AppColors.softWhite,
        border: Border(bottom: BorderSide(color: AppColors.divider, width: 0.5)),
      ),
      child: SizedBox(
        height: 56,
        child: Center(
          child: Text(
            'DISCOVER',
            style: AppTypography.heading.copyWith(
              fontSize: 18, letterSpacing: 3.0, color: AppColors.matteBlack,
            ),
          ),
        ),
      ),
    );
  }

  // ─── Section 1: Search Bar ───

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 18, 24, 0),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _searchController,
              focusNode: _searchFocus,
              style: GoogleFonts.manrope(fontSize: 13, fontWeight: FontWeight.w400, color: AppColors.charcoal),
              cursorColor: AppColors.matteBlack,
              cursorWidth: 1.0,
              decoration: InputDecoration(
                isDense: true,
                contentPadding: const EdgeInsets.only(bottom: 10),
                prefixIcon: const Padding(
                  padding: EdgeInsets.only(right: 10),
                  child: Icon(Icons.search, size: 18, color: AppColors.mutedNeutral),
                ),
                prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
                hintText: 'Search styles, pieces, looks...',
                hintStyle: GoogleFonts.manrope(
                  fontSize: 13, fontWeight: FontWeight.w400, fontStyle: FontStyle.italic,
                  color: AppColors.mutedNeutral,
                ),
                border: InputBorder.none,
                enabledBorder: const UnderlineInputBorder(
                  borderSide: BorderSide(color: AppColors.divider, width: 0.8),
                ),
                focusedBorder: const UnderlineInputBorder(
                  borderSide: BorderSide(color: AppColors.matteBlack, width: 1.0),
                ),
              ),
            ),
          ),
          const SizedBox(width: 14),
          GestureDetector(
            onTap: () => _showFilterSheet(context),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.tune, size: 14, color: AppColors.mutedNeutral),
                const SizedBox(width: 4),
                Text(
                  'FILTER',
                  style: GoogleFonts.manrope(
                    fontSize: 9, fontWeight: FontWeight.w500, letterSpacing: 1.5,
                    color: AppColors.mutedNeutral,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ─── Section 2: Trending Categories ───

  Widget _buildTrendingCategories() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: _sectionLabel('TRENDING NOW'),
        ),
        const SizedBox(height: 14),
        SizedBox(
          height: 180,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 24),
            itemCount: _categories.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final cat = _categories[index];
              final isActive = _activeCategory == index;
              return GestureDetector(
                onTap: () => setState(() =>
                    _activeCategory = _activeCategory == index ? -1 : index),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: MediaQuery.of(context).size.width * 0.38,
                  decoration: BoxDecoration(
                    color: cat.color,
                    border: isActive
                        ? Border.all(color: AppColors.matteBlack, width: 2.0)
                        : null,
                  ),
                  child: Stack(
                    children: [
                      // Gradient
                      Positioned(
                        left: 0, right: 0, bottom: 0, height: 70,
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [Colors.transparent, Colors.black.withValues(alpha: 0.5)],
                            ),
                          ),
                        ),
                      ),
                      // Name
                      Positioned(
                        left: 12, right: 12, bottom: 14,
                        child: Text(
                          cat.name,
                          style: AppTypography.heading.copyWith(
                            fontSize: 15, color: AppColors.softWhite,
                          ),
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

  // ─── Section 3: Editorial Outfit Feed ───

  Widget _buildOutfitFeed() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _sectionLabel('CURATED FOR YOU'),
              Text(
                'See All',
                style: GoogleFonts.manrope(
                  fontSize: 11, fontWeight: FontWeight.w400, color: AppColors.mutedNeutral,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Masonry grid
          _buildMasonryGrid(),
        ],
      ),
    );
  }

  Widget _buildMasonryGrid() {
    final leftItems = <_OutfitCard>[];
    final rightItems = <_OutfitCard>[];
    for (int i = 0; i < _outfitCards.length; i++) {
      if (i % 2 == 0) {
        leftItems.add(_outfitCards[i]);
      } else {
        rightItems.add(_outfitCards[i]);
      }
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Left column
        Expanded(
          child: Column(
            children: leftItems.asMap().entries.map((entry) {
              final card = entry.value;
              final heights = [240.0, 300.0, 260.0];
              final h = heights[entry.key % heights.length];
              return Padding(
                padding: const EdgeInsets.only(bottom: 12, right: 6),
                child: _buildOutfitCard(card, h),
              );
            }).toList(),
          ),
        ),
        // Right column
        Expanded(
          child: Column(
            children: rightItems.asMap().entries.map((entry) {
              final card = entry.value;
              final heights = [280.0, 220.0, 310.0];
              final h = heights[entry.key % heights.length];
              return Padding(
                padding: const EdgeInsets.only(bottom: 12, left: 6),
                child: _buildOutfitCard(card, h),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildOutfitCard(_OutfitCard card, double height) {
    return GestureDetector(
      onTap: () => _showOutfitDetail(context, card),
      child: SizedBox(
        width: double.infinity,
        height: height,
        child: Stack(
          children: [
            Container(color: card.color),
            // Heart
            Positioned(
              top: 10, right: 10,
              child: Icon(
                Icons.favorite_border, size: 18,
                color: AppColors.softWhite.withValues(alpha: 0.8),
              ),
            ),
            // Bottom gradient + info
            Positioned(
              left: 0, right: 0, bottom: 0, height: 80,
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.transparent, Colors.black.withValues(alpha: 0.55)],
                  ),
                ),
              ),
            ),
            Positioned(
              left: 10, right: 10, bottom: 12,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    card.title,
                    style: AppTypography.heading.copyWith(
                      fontSize: 13, color: AppColors.softWhite,
                    ),
                    maxLines: 1, overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    color: Colors.white.withValues(alpha: 0.15),
                    child: Text(
                      card.tags,
                      style: GoogleFonts.manrope(
                        fontSize: 8, fontWeight: FontWeight.w400, letterSpacing: 1.0,
                        color: AppColors.softWhite,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── Section 4: Creator Collections ───

  Widget _buildCreatorCollections() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _sectionLabel('CREATOR COLLECTIONS'),
              Text('View All', style: GoogleFonts.manrope(
                fontSize: 11, fontWeight: FontWeight.w400, color: AppColors.mutedNeutral,
              )),
            ],
          ),
        ),
        const SizedBox(height: 14),
        SizedBox(
          height: 220,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 24),
            itemCount: _creators.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final creator = _creators[index];
              final isFollowed = _followedCreators.contains(index);
              return Container(
                width: 150,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  border: Border.all(color: AppColors.divider, width: 0.8),
                ),
                child: Column(
                  children: [
                    // Avatar
                    Container(
                      width: 40, height: 40,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle, color: creator.avatarColor,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      creator.name,
                      style: GoogleFonts.manrope(
                        fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.charcoal,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      creator.lookCount,
                      style: GoogleFonts.manrope(
                        fontSize: 10, fontWeight: FontWeight.w400, color: AppColors.mutedNeutral,
                      ),
                    ),
                    const SizedBox(height: 10),
                    // Preview row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: creator.previews.map((c) => Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 2),
                        child: Container(width: 32, height: 38, color: c),
                      )).toList(),
                    ),
                    const Spacer(),
                    // Follow button
                    GestureDetector(
                      onTap: () => setState(() {
                        if (isFollowed) {
                          _followedCreators.remove(index);
                        } else {
                          _followedCreators.add(index);
                        }
                      }),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        decoration: BoxDecoration(
                          color: isFollowed ? AppColors.matteBlack : AppColors.softWhite,
                          border: isFollowed
                              ? null
                              : Border.all(color: AppColors.matteBlack, width: 0.8),
                        ),
                        child: Center(
                          child: Text(
                            isFollowed ? 'FOLLOWING' : 'FOLLOW',
                            style: GoogleFonts.manrope(
                              fontSize: 8, fontWeight: FontWeight.w500, letterSpacing: 2.0,
                              color: isFollowed ? AppColors.softWhite : AppColors.matteBlack,
                            ),
                          ),
                        ),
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

  // ─── Section 5: Mood Board Banner ───

  Widget _buildMoodBoardBanner() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Container(
        width: double.infinity,
        height: 260,
        color: const Color(0xFF2E2820),
        child: Stack(
          children: [
            // Bottom gradient
            Positioned(
              left: 0, right: 0, bottom: 0, height: 140,
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.transparent, Colors.black.withValues(alpha: 0.4)],
                  ),
                ),
              ),
            ),
            // Text overlay
            Positioned(
              left: 20, right: 20, bottom: 24,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'THE EDIT',
                    style: GoogleFonts.manrope(
                      fontSize: 8, fontWeight: FontWeight.w500, letterSpacing: 3.0,
                      color: AppColors.mutedNeutral,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Dress for the life\nyou want.',
                    style: AppTypography.display.copyWith(
                      fontSize: 26, color: AppColors.softWhite, height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(
                      border: Border.all(color: AppColors.softWhite, width: 0.8),
                    ),
                    child: Text(
                      'EXPLORE',
                      style: GoogleFonts.manrope(
                        fontSize: 9, fontWeight: FontWeight.w500, letterSpacing: 2.5,
                        color: AppColors.softWhite,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── Section 6: Recently Viewed ───

  Widget _buildRecentlyViewed() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: _sectionLabel('RECENTLY VIEWED'),
        ),
        const SizedBox(height: 14),
        SizedBox(
          height: 200,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 24),
            itemCount: _recentProducts.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final p = _recentProducts[index];
              return SizedBox(
                width: 130,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(width: 130, height: 150, color: p.color),
                    const SizedBox(height: 8),
                    Text(
                      p.name,
                      style: GoogleFonts.manrope(
                        fontSize: 12, fontWeight: FontWeight.w400, color: AppColors.charcoal,
                      ),
                      maxLines: 1, overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      p.price,
                      style: GoogleFonts.manrope(
                        fontSize: 11, fontWeight: FontWeight.w400, color: AppColors.mutedNeutral,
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

  // ─── Outfit Detail Bottom Sheet ───

  void _showOutfitDetail(BuildContext context, _OutfitCard card) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.softWhite,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
      builder: (ctx) {
        final height = MediaQuery.of(ctx).size.height * 0.85;
        return SizedBox(
          height: height,
          child: Column(
            children: [
              // Handle
              const SizedBox(height: 10),
              Container(
                width: 32, height: 3,
                decoration: BoxDecoration(
                  color: AppColors.divider,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 6),

              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Image
                      Container(
                        width: double.infinity,
                        height: height * 0.4,
                        color: card.color,
                      ),

                      Padding(
                        padding: const EdgeInsets.fromLTRB(24, 22, 24, 24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              card.title,
                              style: AppTypography.display.copyWith(
                                fontSize: 26, color: AppColors.matteBlack,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              'A carefully curated ensemble that captures the essence of modern minimal fashion. Each piece is chosen to complement the other, creating a cohesive and elevated look.',
                              style: GoogleFonts.manrope(
                                fontSize: 13, fontWeight: FontWeight.w400,
                                color: AppColors.mutedNeutral, height: 1.7,
                              ),
                            ),
                            const SizedBox(height: 24),

                            _sectionLabel('SHOP THIS LOOK'),
                            const SizedBox(height: 14),
                          ],
                        ),
                      ),

                      // Products row
                      SizedBox(
                        height: 230,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(horizontal: 24),
                          itemCount: 4,
                          separatorBuilder: (_, __) => const SizedBox(width: 12),
                          itemBuilder: (context, index) {
                            final names = ['Wool Overcoat', 'Tapered Trousers', 'Merino Knit', 'Chelsea Boots'];
                            final prices = [4999.0, 2499.0, 4490.0, 8990.0];
                            final colors = [const Color(0xFFE8E0D0), const Color(0xFF3A3530), const Color(0xFFD5CFC5), const Color(0xFFD8D2C8)];
                            return SizedBox(
                              width: 130,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(width: 130, height: 150, color: colors[index]),
                                  const SizedBox(height: 8),
                                  Text(
                                    names[index],
                                    style: GoogleFonts.manrope(
                                      fontSize: 12, fontWeight: FontWeight.w400, color: AppColors.charcoal,
                                    ),
                                    maxLines: 1, overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    '₹${prices[index].toStringAsFixed(0)}',
                                    style: GoogleFonts.manrope(
                                      fontSize: 11, fontWeight: FontWeight.w400, color: AppColors.mutedNeutral,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  GestureDetector(
                                    onTap: () => _addToBag(names[index], prices[index], colors[index]),
                                    child: Text(
                                      'ADD TO BAG',
                                      style: GoogleFonts.manrope(
                                        fontSize: 9, fontWeight: FontWeight.w500, letterSpacing: 2.0,
                                        color: AppColors.matteBlack,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 18),

                      // Save outfit button
                      Padding(
                        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                        child: SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: TextButton(
                            onPressed: () => Navigator.pop(ctx),
                            style: TextButton.styleFrom(
                              backgroundColor: AppColors.softWhite,
                              shape: const RoundedRectangleBorder(
                                borderRadius: BorderRadius.zero,
                                side: BorderSide(color: AppColors.matteBlack, width: 0.8),
                              ),
                              splashFactory: NoSplash.splashFactory,
                            ),
                            child: Text(
                              'SAVE OUTFIT',
                              style: GoogleFonts.manrope(
                                fontSize: 12, fontWeight: FontWeight.w500, letterSpacing: 2.5,
                                color: AppColors.matteBlack,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // ─── Filter Bottom Sheet ───

  void _showFilterSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.softWhite,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
      builder: (ctx) {
        final height = MediaQuery.of(ctx).size.height * 0.70;
        return _FilterSheet(
          height: height,
          onApply: () {
            Navigator.pop(ctx);
            ScaffoldMessenger.of(context).clearSnackBars();
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'Filters applied',
                  style: GoogleFonts.manrope(fontSize: 13, fontWeight: FontWeight.w400, color: AppColors.softWhite),
                ),
                backgroundColor: AppColors.matteBlack,
                behavior: SnackBarBehavior.floating,
                shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
                margin: const EdgeInsets.only(left: 24, right: 24, bottom: 80),
                duration: const Duration(seconds: 2),
              ),
            );
          },
        );
      },
    );
  }

  // ─── Helpers ───

  Widget _sectionLabel(String text) {
    return Text(
      text,
      style: GoogleFonts.manrope(
        fontSize: 9, fontWeight: FontWeight.w500, letterSpacing: 3.0,
        color: AppColors.mutedNeutral,
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════
//  FILTER SHEET
// ═══════════════════════════════════════════════════════

class _FilterSheet extends StatefulWidget {
  final double height;
  final VoidCallback onApply;
  const _FilterSheet({required this.height, required this.onApply});

  @override
  State<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<_FilterSheet> {
  final Set<String> _categories = {'All'};
  final Set<String> _styles = {};
  int _sortBy = 0;
  RangeValues _priceRange = const RangeValues(0, 10000);

  final _categoryOptions = ['All', 'Tops', 'Bottoms', 'Outerwear', 'Accessories', 'Shoes'];
  final _styleOptions = ['Minimal', 'Classic', 'Casual', 'Formal', 'Evening', 'Resort'];
  final _sortOptions = ['Trending', 'New Arrivals', 'Price Low to High', 'Price High to Low'];

  void _clearAll() {
    setState(() {
      _categories.clear();
      _categories.add('All');
      _styles.clear();
      _sortBy = 0;
      _priceRange = const RangeValues(0, 10000);
    });
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: widget.height,
      child: Column(
        children: [
          // Handle
          const SizedBox(height: 10),
          Container(
            width: 32, height: 3,
            decoration: BoxDecoration(
              color: AppColors.divider, borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 14),

          // Title
          Text(
            'FILTER',
            style: AppTypography.heading.copyWith(
              fontSize: 18, color: AppColors.matteBlack, letterSpacing: 3.0,
            ),
          ),
          const SizedBox(height: 18),

          // Content
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Category
                  _filterLabel('CATEGORY'),
                  const SizedBox(height: 10),
                  _buildTagWrap(_categoryOptions, _categories),
                  const SizedBox(height: 22),

                  // Style
                  _filterLabel('STYLE'),
                  const SizedBox(height: 10),
                  _buildTagWrap(_styleOptions, _styles),
                  const SizedBox(height: 22),

                  // Price range
                  _filterLabel('PRICE RANGE'),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '₹${_priceRange.start.toStringAsFixed(0)}',
                        style: GoogleFonts.manrope(fontSize: 12, fontWeight: FontWeight.w400, color: AppColors.charcoal),
                      ),
                      Text(
                        '₹${_priceRange.end.toStringAsFixed(0)}',
                        style: GoogleFonts.manrope(fontSize: 12, fontWeight: FontWeight.w400, color: AppColors.charcoal),
                      ),
                    ],
                  ),
                  SliderTheme(
                    data: SliderThemeData(
                      activeTrackColor: AppColors.matteBlack,
                      inactiveTrackColor: AppColors.divider,
                      thumbColor: AppColors.matteBlack,
                      overlayColor: AppColors.matteBlack.withValues(alpha: 0.1),
                      trackHeight: 1.5,
                      thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
                    ),
                    child: RangeSlider(
                      values: _priceRange,
                      min: 0, max: 10000,
                      divisions: 100,
                      onChanged: (v) => setState(() => _priceRange = v),
                    ),
                  ),
                  const SizedBox(height: 18),

                  // Sort
                  _filterLabel('SORT BY'),
                  const SizedBox(height: 10),
                  ...List.generate(_sortOptions.length, (i) {
                    final isSelected = _sortBy == i;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: GestureDetector(
                        onTap: () => setState(() => _sortBy = i),
                        behavior: HitTestBehavior.opaque,
                        child: Row(
                          children: [
                            Container(
                              width: 16, height: 16,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: isSelected ? AppColors.matteBlack : AppColors.mutedNeutral,
                                  width: 1.0,
                                ),
                              ),
                              child: isSelected
                                  ? Center(child: Container(
                                      width: 7, height: 7,
                                      decoration: const BoxDecoration(
                                        shape: BoxShape.circle, color: AppColors.matteBlack,
                                      ),
                                    ))
                                  : null,
                            ),
                            const SizedBox(width: 10),
                            Text(
                              _sortOptions[i],
                              style: GoogleFonts.manrope(
                                fontSize: 13, fontWeight: FontWeight.w400,
                                color: isSelected ? AppColors.matteBlack : AppColors.charcoal,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                  const SizedBox(height: 8),
                ],
              ),
            ),
          ),

          // Bottom buttons
          Container(
            padding: const EdgeInsets.fromLTRB(24, 14, 24, 14),
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: AppColors.divider, width: 0.5)),
            ),
            child: SafeArea(
              child: Row(
                children: [
                  // Clear All
                  Expanded(
                    flex: 40,
                    child: SizedBox(
                      height: 46,
                      child: TextButton(
                        onPressed: _clearAll,
                        style: TextButton.styleFrom(
                          backgroundColor: AppColors.softWhite,
                          shape: const RoundedRectangleBorder(
                            borderRadius: BorderRadius.zero,
                            side: BorderSide(color: AppColors.divider, width: 0.8),
                          ),
                          splashFactory: NoSplash.splashFactory,
                        ),
                        child: Text(
                          'CLEAR ALL',
                          style: GoogleFonts.manrope(
                            fontSize: 10, fontWeight: FontWeight.w500, letterSpacing: 2.0,
                            color: AppColors.mutedNeutral,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  // Apply Filters
                  Expanded(
                    flex: 60,
                    child: SizedBox(
                      height: 46,
                      child: TextButton(
                        onPressed: widget.onApply,
                        style: TextButton.styleFrom(
                          backgroundColor: AppColors.matteBlack,
                          shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
                          splashFactory: NoSplash.splashFactory,
                        ),
                        child: Text(
                          'APPLY FILTERS',
                          style: GoogleFonts.manrope(
                            fontSize: 10, fontWeight: FontWeight.w500, letterSpacing: 2.0,
                            color: AppColors.softWhite,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTagWrap(List<String> options, Set<String> selected) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: options.map((tag) {
        final isSelected = selected.contains(tag);
        return GestureDetector(
          onTap: () => setState(() {
            if (isSelected) { selected.remove(tag); } else { selected.add(tag); }
          }),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: isSelected ? AppColors.matteBlack : AppColors.softWhite,
              border: isSelected ? null : Border.all(color: AppColors.divider, width: 0.8),
            ),
            child: Text(
              tag,
              style: GoogleFonts.manrope(
                fontSize: 11, fontWeight: FontWeight.w400,
                color: isSelected ? AppColors.softWhite : AppColors.mutedNeutral,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _filterLabel(String text) {
    return Text(
      text,
      style: GoogleFonts.manrope(
        fontSize: 9, fontWeight: FontWeight.w500, letterSpacing: 3.0,
        color: AppColors.mutedNeutral,
      ),
    );
  }
}
