import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_typography.dart';
import '../cart/cart_provider.dart';
import '../cart/cart_screen.dart';
import '../discover/discover_screen.dart';
import '../wishlist/wishlist_provider.dart';
import '../wishlist/wishlist_screen.dart';
import '../orders/orders_screen.dart';
import '../profile/profile_screen.dart';
import '../product/product_model.dart';
import '../product/product_screen.dart';

// ─── Mock data ───

class _Product {
  final String name;
  final String price;
  final String category;
  final Color placeholderColor;

  const _Product({
    required this.name,
    required this.price,
    this.category = 'FASHION',
    required this.placeholderColor,
  });
}

const _newArrivals = [
  _Product(name: 'Linen Oversized Shirt', price: '₹3,490', category: 'TOPS', placeholderColor: Color(0xFFE8E0D0)),
  _Product(name: 'Relaxed Wool Trousers', price: '₹4,990', category: 'BOTTOMS', placeholderColor: Color(0xFFD5CFC5)),
  _Product(name: 'Cashmere Crew Knit', price: '₹6,290', category: 'KNITWEAR', placeholderColor: Color(0xFFE0D8CC)),
  _Product(name: 'Cotton Poplin Dress', price: '₹3,990', category: 'DRESSES', placeholderColor: Color(0xFFD8D2C8)),
  _Product(name: 'Silk Blend Camisole', price: '₹2,790', category: 'TOPS', placeholderColor: Color(0xFFE5DDD1)),
];

const _trending = [
  _Product(name: 'Structured Blazer', price: '₹7,490', category: 'OUTERWEAR', placeholderColor: Color(0xFFD5CFC5)),
  _Product(name: 'Pleated Midi Skirt', price: '₹3,290', category: 'BOTTOMS', placeholderColor: Color(0xFFE0D8CC)),
  _Product(name: 'Merino Turtleneck', price: '₹4,490', category: 'KNITWEAR', placeholderColor: Color(0xFFE8E0D0)),
  _Product(name: 'Wide Leg Culottes', price: '₹3,790', category: 'BOTTOMS', placeholderColor: Color(0xFFD8D2C8)),
  _Product(name: 'Draped Coat', price: '₹9,990', category: 'OUTERWEAR', placeholderColor: Color(0xFFD2CCC2)),
  _Product(name: 'Ribbed Tank', price: '₹1,490', category: 'TOPS', placeholderColor: Color(0xFFE5DDD1)),
];

class _Collection {
  final String name;
  final String season;
  final Color placeholderColor;

  const _Collection({
    required this.name,
    required this.season,
    required this.placeholderColor,
  });
}

const _collections = [
  _Collection(name: 'The Essentials', season: 'SPRING / SUMMER 2025', placeholderColor: Color(0xFF3A3530)),
  _Collection(name: 'After Hours', season: 'EVENING EDIT', placeholderColor: Color(0xFF2E2820)),
  _Collection(name: 'Quiet Luxury', season: 'AUTUMN / WINTER 2025', placeholderColor: Color(0xFF2A2A2A)),
];

const _categories = ['All', 'New Arrivals', 'Tops', 'Bottoms', 'Outerwear', 'Accessories'];

// ═══════════════════════════════════════════════════════
//  HOME SCREEN — Main shell with bottom navigation
// ═══════════════════════════════════════════════════════

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();

  /// Allows child widgets to switch tabs
  static void switchTab(BuildContext context, int index) {
    final state = context.findAncestorStateOfType<_HomeScreenState>();
    state?._switchTo(index);
  }
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentTab = 0;

  final _screens = const <Widget>[
    _HomeContent(),
    DiscoverScreen(),
    WishlistScreen(),
    OrdersScreen(),
    ProfileScreen(),
  ];

  void _switchTo(int index) {
    setState(() => _currentTab = index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.softWhite,
      body: IndexedStack(
        index: _currentTab,
        children: _screens,
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildBottomNav() {
    return Consumer<CartProvider>(
      builder: (context, cart, _) {
        return Container(
          decoration: const BoxDecoration(
            color: AppColors.softWhite,
            border: Border(
              top: BorderSide(color: AppColors.divider, width: 0.5),
            ),
          ),
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).padding.bottom,
            top: 8,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _navItem(0, Icons.home_outlined, Icons.home_outlined),
              _navItem(1, Icons.explore_outlined, Icons.explore_outlined),
              _navItem(2, Icons.favorite_border, Icons.favorite_border),
              _navItem(3, Icons.shopping_bag_outlined, Icons.shopping_bag_outlined, badge: cart.itemCount),
              _navItem(4, Icons.person_outline, Icons.person_outline),
            ],
          ),
        );
      },
    );
  }

  Widget _navItem(int index, IconData icon, IconData activeIcon, {int badge = 0}) {
    final isActive = _currentTab == index;
    return GestureDetector(
      onTap: () => setState(() => _currentTab = index),
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Icon(
              isActive ? activeIcon : icon,
              size: 22,
              color: isActive ? AppColors.matteBlack : AppColors.mutedNeutral,
            ),
            if (badge > 0)
              Positioned(
                top: -4,
                right: -8,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                  decoration: const BoxDecoration(
                    color: AppColors.matteBlack,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    '$badge',
                    style: GoogleFonts.manrope(
                      fontSize: 8,
                      fontWeight: FontWeight.w500,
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
}

// ═══════════════════════════════════════════════════════
//  HOME CONTENT — Scrollable editorial feed
// ═══════════════════════════════════════════════════════

class _HomeContent extends StatefulWidget {
  const _HomeContent();

  @override
  State<_HomeContent> createState() => _HomeContentState();
}

class _HomeContentState extends State<_HomeContent> {
  final ScrollController _scrollController = ScrollController();
  int _activeCategory = 0;
  bool _scrolledPastHero = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    final heroThreshold = MediaQuery.of(context).size.height * 0.35;
    final scrolled = _scrollController.offset > heroThreshold;
    if (scrolled != _scrolledPastHero) {
      setState(() => _scrolledPastHero = scrolled);
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // ─── Scrollable content ───
        CustomScrollView(
          controller: _scrollController,
          slivers: [
            // Section 1: Hero Banner
            SliverToBoxAdapter(child: _buildHeroBanner(context)),

            // Section 2: Category pills
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 28),
                child: _buildCategoryPills(),
              ),
            ),

            // Section 3: New Arrivals
            SliverToBoxAdapter(child: _buildNewArrivals()),

            // Spacing
            const SliverToBoxAdapter(child: SizedBox(height: 44)),

            // Section 4: Featured Editorial Banner
            SliverToBoxAdapter(child: _buildEditorialBanner(context)),

            // Spacing
            const SliverToBoxAdapter(child: SizedBox(height: 44)),

            // Section 5: Trending Now
            SliverToBoxAdapter(child: _buildTrendingNow()),

            // Spacing
            const SliverToBoxAdapter(child: SizedBox(height: 44)),

            // Section 6: Collections
            SliverToBoxAdapter(child: _buildCollections()),

            // Bottom padding for nav bar
            const SliverToBoxAdapter(child: SizedBox(height: 32)),
          ],
        ),

        // ─── Fixed top nav bar ───
        _buildTopNavBar(context),
      ],
    );
  }

  // ─── Top Navigation Bar ───

  Widget _buildTopNavBar(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;
    final iconColor = _scrolledPastHero ? AppColors.matteBlack : AppColors.softWhite;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeInOut,
      padding: EdgeInsets.only(top: topPadding, left: 20, right: 20),
      height: topPadding + 56,
      decoration: BoxDecoration(
        color: _scrolledPastHero
            ? AppColors.softWhite
            : Colors.transparent,
        boxShadow: _scrolledPastHero
            ? [
                BoxShadow(
                  color: AppColors.matteBlack.withValues(alpha: 0.05),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ]
            : null,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Search icon → switch to Discover tab
          GestureDetector(
            onTap: () => HomeScreen.switchTab(context, 1),
            child: Icon(Icons.search, size: 22, color: iconColor),
          ),

          // Wordmark
          Text(
            'FLEEKFIT',
            style: AppTypography.wordmark.copyWith(
              fontSize: 14,
              letterSpacing: 6.0,
              color: iconColor,
            ),
          ),

          // Bag icon with dot
          GestureDetector(
            onTap: () {
              Navigator.of(context).push(
                PageRouteBuilder(
                  pageBuilder: (context, animation, secondaryAnimation) =>
                      const CartScreen(),
                  transitionsBuilder:
                      (context, animation, secondaryAnimation, child) {
                    return FadeTransition(opacity: animation, child: child);
                  },
                  transitionDuration: const Duration(milliseconds: 350),
                ),
              );
            },
            child: Consumer<CartProvider>(
              builder: (context, cart, _) {
                return Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Icon(Icons.shopping_bag_outlined, size: 22, color: iconColor),
                    if (cart.itemCount > 0)
                      Positioned(
                        top: -4,
                        right: -8,
                        child: Container(
                          width: 16,
                          height: 16,
                          decoration: const BoxDecoration(
                            color: AppColors.matteBlack,
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Text(
                              '${cart.itemCount}',
                              style: GoogleFonts.manrope(
                                fontSize: 8,
                                fontWeight: FontWeight.w500,
                                color: AppColors.softWhite,
                              ),
                            ),
                          ),
                        ),
                      )
                    else
                      Positioned(
                        top: 0,
                        right: 0,
                        child: Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: _scrolledPastHero
                                ? AppColors.matteBlack
                                : AppColors.softWhite,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // ─── Section 1: Hero Banner ───

  Widget _buildHeroBanner(BuildContext context) {
    final height = MediaQuery.of(context).size.height * 0.65;

    return SizedBox(
      height: height,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Background
          Container(color: const Color(0xFF2A2A2A)),

          // Subtle gradient overlay
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: height * 0.6,
            child: const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Color(0xAA1A1A1A),
                  ],
                ),
              ),
            ),
          ),

          // Text overlay — bottom left
          Positioned(
            left: 24,
            right: 24,
            bottom: 36,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'NEW COLLECTION',
                  style: AppTypography.label.copyWith(
                    fontSize: 9,
                    letterSpacing: 3.5,
                    color: AppColors.mutedNeutral,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'The Edit.',
                  style: AppTypography.display.copyWith(
                    fontSize: 42,
                    color: AppColors.softWhite,
                    height: 1.15,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Curated looks for the modern wardrobe.',
                  style: AppTypography.body.copyWith(
                    fontSize: 13,
                    color: AppColors.softWhite.withValues(alpha: 0.7),
                  ),
                ),
              ],
            ),
          ),

          // Explore link — bottom right
          Positioned(
            right: 24,
            bottom: 40,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Explore',
                  style: GoogleFonts.manrope(
                    fontSize: 11,
                    fontWeight: FontWeight.w400,
                    letterSpacing: 1.0,
                    color: AppColors.softWhite.withValues(alpha: 0.7),
                  ),
                ),
                const SizedBox(width: 6),
                Icon(
                  Icons.arrow_forward,
                  size: 13,
                  color: AppColors.softWhite.withValues(alpha: 0.7),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ─── Section 2: Category Pills ───

  Widget _buildCategoryPills() {
    return SizedBox(
      height: 36,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        itemCount: _categories.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (context, index) {
          final isActive = index == _activeCategory;
          return GestureDetector(
            onTap: () => setState(() => _activeCategory = index),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
              decoration: BoxDecoration(
                color: isActive ? AppColors.matteBlack : AppColors.softWhite,
                borderRadius: BorderRadius.circular(4),
                border: isActive
                    ? null
                    : Border.all(color: AppColors.divider, width: 0.8),
              ),
              child: Center(
                child: Text(
                  _categories[index].toUpperCase(),
                  style: GoogleFonts.manrope(
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 1.8,
                    color: isActive ? AppColors.softWhite : AppColors.charcoal,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // ─── Section 3: New Arrivals ───

  Widget _buildNewArrivals() {
    return Column(
      children: [
        _sectionHeader('New Arrivals', 'View All'),
        const SizedBox(height: 18),
        SizedBox(
          height: 280,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 24),
            itemCount: _newArrivals.length,
            separatorBuilder: (_, __) => const SizedBox(width: 16),
            itemBuilder: (context, index) {
              return _ProductCard(
                product: _newArrivals[index],
                width: 170,
                imageHeight: 220,
              );
            },
          ),
        ),
      ],
    );
  }

  // ─── Section 4: Featured Editorial Banner ───

  Widget _buildEditorialBanner(BuildContext context) {
    final height = MediaQuery.of(context).size.height * 0.35;

    return SizedBox(
      height: height,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Container(color: const Color(0xFF2E2820)),

          // Centered text
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'EXCLUSIVE DROP',
                  style: AppTypography.label.copyWith(
                    fontSize: 9,
                    letterSpacing: 3.5,
                    color: AppColors.mutedNeutral,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'Minimal. Refined. Yours.',
                  style: AppTypography.display.copyWith(
                    fontSize: 30,
                    color: AppColors.softWhite,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 24),
                // Shop Now button
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: AppColors.softWhite.withValues(alpha: 0.6),
                      width: 0.8,
                    ),
                  ),
                  child: Text(
                    'SHOP NOW',
                    style: GoogleFonts.manrope(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 3.0,
                      color: AppColors.softWhite,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ─── Section 5: Trending Now ───

  Widget _buildTrendingNow() {
    return Column(
      children: [
        _sectionHeader('Trending Now', 'View All'),
        const SizedBox(height: 18),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Left column — taller cards
              Expanded(
                child: Column(
                  children: List.generate(
                    (_trending.length / 2).ceil(),
                    (index) {
                      final i = index * 2;
                      if (i >= _trending.length) {
                        return const SizedBox.shrink();
                      }
                      return Padding(
                        padding: EdgeInsets.only(
                          bottom: i + 2 < _trending.length ? 16.0 : 0,
                        ),
                        child: _ProductCard(
                          product: _trending[i],
                          width: double.infinity,
                          imageHeight: index.isEven ? 240 : 200,
                        ),
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(width: 16),
              // Right column — shorter cards, offset
              Expanded(
                child: Column(
                  children: [
                    const SizedBox(height: 32),
                    ...List.generate(
                      (_trending.length / 2).floor(),
                      (index) {
                        final i = index * 2 + 1;
                        if (i >= _trending.length) {
                          return const SizedBox.shrink();
                        }
                        return Padding(
                          padding: EdgeInsets.only(
                            bottom: i + 2 < _trending.length ? 16.0 : 0,
                          ),
                          child: _ProductCard(
                            product: _trending[i],
                            width: double.infinity,
                            imageHeight: index.isEven ? 200 : 240,
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ─── Section 6: Collections ───

  Widget _buildCollections() {
    return Column(
      children: [
        _sectionHeader('Collections', null),
        const SizedBox(height: 18),
        SizedBox(
          height: 200,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 24),
            itemCount: _collections.length,
            separatorBuilder: (_, __) => const SizedBox(width: 16),
            itemBuilder: (context, index) {
              final collection = _collections[index];
              final cardWidth = MediaQuery.of(context).size.width * 0.75;
              return SizedBox(
                width: cardWidth,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Container(color: collection.placeholderColor),
                    Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            collection.season,
                            style: AppTypography.label.copyWith(
                              fontSize: 8,
                              letterSpacing: 3.0,
                              color: AppColors.mutedNeutral,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            collection.name,
                            style: AppTypography.heading.copyWith(
                              fontSize: 22,
                              color: AppColors.softWhite,
                            ),
                          ),
                        ],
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

  // ─── Section Header Helper ───

  Widget _sectionHeader(String title, String? action) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Text(
            title,
            style: AppTypography.heading.copyWith(
              fontSize: 22,
              color: AppColors.matteBlack,
            ),
          ),
          if (action != null)
            Text(
              action,
              style: GoogleFonts.manrope(
                fontSize: 11,
                fontWeight: FontWeight.w400,
                letterSpacing: 0.5,
                color: AppColors.mutedNeutral,
              ),
            ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════
//  PRODUCT CARD
// ═══════════════════════════════════════════════════════

class _ProductCard extends StatelessWidget {
  final _Product product;
  final double width;
  final double imageHeight;

  const _ProductCard({
    required this.product,
    required this.width,
    required this.imageHeight,
  });

  String get _wishlistId => product.name.hashCode.toString();

  void _openProduct(BuildContext context) {
    final model = ProductModel(
      id: product.name.hashCode.toString(),
      name: product.name,
      price: product.price,
      category: product.category,
      imageColors: [
        product.placeholderColor,
        const Color(0xFF3A3530),
        const Color(0xFFD4C9B8),
      ],
    );
    Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            ProductScreen(product: model),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
        transitionDuration: const Duration(milliseconds: 350),
      ),
    );
  }

  void _toggleWishlist(BuildContext context) {
    final priceStr = product.price
        .replaceAll('₹', '')
        .replaceAll(',', '')
        .trim();
    final priceValue = double.tryParse(priceStr) ?? 0;

    final wishlist = context.read<WishlistProvider>();
    wishlist.toggleItem(WishlistItem(
      id: _wishlistId,
      name: product.name,
      category: product.category,
      price: priceValue,
      imageColor: product.placeholderColor,
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<WishlistProvider>(
      builder: (context, wishlist, _) {
        final isWishlisted = wishlist.isWishlisted(_wishlistId);

        return GestureDetector(
          onTap: () => _openProduct(context),
          child: SizedBox(
            width: width,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Image placeholder
                Stack(
                  children: [
                    Container(
                      width: width,
                      height: imageHeight,
                      color: product.placeholderColor,
                    ),
                    // Wishlist heart
                    Positioned(
                      top: 10,
                      right: 10,
                      child: GestureDetector(
                        onTap: () => _toggleWishlist(context),
                        child: Icon(
                          isWishlisted ? Icons.favorite : Icons.favorite_border,
                          size: 18,
                          color: isWishlisted
                              ? AppColors.matteBlack
                              : AppColors.charcoal.withValues(alpha: 0.5),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                // Product name
                Text(
                  product.name,
                  style: GoogleFonts.manrope(
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                    color: AppColors.charcoal,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                // Price
                Text(
                  product.price,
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
    );
  }
}
