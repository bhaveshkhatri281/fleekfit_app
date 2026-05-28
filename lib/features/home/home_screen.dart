import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_typography.dart';
import '../../core/widgets/progressive_image.dart';
import '../cart/cart_provider.dart';
import '../cart/cart_screen.dart';
import '../discover/discover_screen.dart';
import '../wishlist/wishlist_provider.dart';
import '../wishlist/wishlist_screen.dart';
import '../orders/orders_screen.dart';
import '../profile/profile_screen.dart';
import '../product/product_screen.dart';
import '../search/search_screen.dart';
import 'models/product_model.dart';
import 'models/collection_model.dart';
import 'providers/product_provider.dart';
import 'widgets/category_selector.dart';
import 'widgets/editorial_collection_banner.dart';
import 'widgets/product_shimmer.dart';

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
              _navItem(3, Icons.shopping_bag_outlined,
                  Icons.shopping_bag_outlined,
                  badge: cart.itemCount),
              _navItem(4, Icons.person_outline, Icons.person_outline),
            ],
          ),
        );
      },
    );
  }

  Widget _navItem(int index, IconData icon, IconData activeIcon,
      {int badge = 0}) {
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
              color:
                  isActive ? AppColors.matteBlack : AppColors.mutedNeutral,
            ),
            if (badge > 0)
              Positioned(
                top: -4,
                right: -8,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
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
//  HOME CONTENT — Scrollable editorial feed (data-driven)
// ═══════════════════════════════════════════════════════

class _HomeContent extends StatefulWidget {
  const _HomeContent();

  @override
  State<_HomeContent> createState() => _HomeContentState();
}

class _HomeContentState extends State<_HomeContent> {
  final ScrollController _scrollController = ScrollController();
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
    return Consumer<ProductProvider>(
      builder: (context, provider, _) {
        if (provider.isLoadingHome && provider.featuredProducts.isEmpty) {
          return Container(
            color: AppColors.softWhite,
            child: const SingleChildScrollView(
              child: ProductShimmer(),
            ),
          );
        }

        if (provider.hasError && provider.featuredProducts.isEmpty) {
          return _buildErrorState(context, provider);
        }

        return Stack(
          children: [
            // ─── Scrollable content ───
            RefreshIndicator(
              onRefresh: provider.refresh,
              color: AppColors.matteBlack,
              backgroundColor: AppColors.softWhite,
              child: CustomScrollView(
                controller: _scrollController,
                physics: const AlwaysScrollableScrollPhysics(
                    parent: BouncingScrollPhysics()),
                slivers: [
                  // Section 1: Hero Banner
                  SliverToBoxAdapter(
                      child: _buildHeroBanner(context)),

                  // Section 2: Category pills
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 28),
                      child: CategorySelector(categories: provider.categories),
                    ),
                  ),

                  // Section 3: Featured Products
                  if (provider.featuredProducts.isNotEmpty)
                    SliverToBoxAdapter(
                        child: _buildProductSection(
                      'Featured',
                      provider.featuredProducts,
                    )),

                  // Spacing
                  const SliverToBoxAdapter(child: SizedBox(height: 44)),

                  // Section 4: Trending Now (Masonry Grid)
                  if (provider.trendingProducts.isNotEmpty)
                    SliverToBoxAdapter(
                        child: _buildTrendingGrid(provider.trendingProducts)),

                  // Spacing
                  const SliverToBoxAdapter(child: SizedBox(height: 44)),

                  // Section 5: Editorial Collections
                  if (provider.collections.isNotEmpty)
                    SliverToBoxAdapter(
                        child: _buildCollections(provider.collections)),

                  // Bottom padding for nav bar
                  const SliverToBoxAdapter(child: SizedBox(height: 32)),
                ],
              ),
            ),

            // ─── Fixed top nav bar ───
            _buildTopNavBar(context),
          ],
        );
      },
    );
  }

  // ─── Error State ───

  Widget _buildErrorState(BuildContext context, ProductProvider provider) {
    return Container(
      color: AppColors.softWhite,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 48),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Something went awry.',
                style: AppTypography.heading.copyWith(
                  fontSize: 22,
                  color: AppColors.matteBlack,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                provider.errorMessage ?? 'Please try again.',
                style: GoogleFonts.manrope(
                  fontSize: 13,
                  fontWeight: FontWeight.w400,
                  color: AppColors.mutedNeutral,
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              GestureDetector(
                onTap: () => provider.refresh(),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 28, vertical: 14),
                  decoration: BoxDecoration(
                    border: Border.all(
                        color: AppColors.matteBlack, width: 0.8),
                  ),
                  child: Text(
                    'RETRY',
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
      ),
    );
  }

  // ─── Top Navigation Bar ───

  Widget _buildTopNavBar(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;
    final iconColor =
        _scrolledPastHero ? AppColors.matteBlack : AppColors.softWhite;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeInOut,
      padding:
          EdgeInsets.only(top: topPadding, left: 20, right: 20),
      height: topPadding + 56,
      decoration: BoxDecoration(
        color: _scrolledPastHero
            ? AppColors.softWhite
            : Colors.transparent,
        boxShadow: _scrolledPastHero
            ? [
                BoxShadow(
                  color:
                      AppColors.matteBlack.withValues(alpha: 0.05),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ]
            : null,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Search icon → navigate to SearchScreen
          GestureDetector(
            onTap: () {
              Navigator.of(context).push(
                PageRouteBuilder(
                  pageBuilder: (context, animation, secondaryAnimation) =>
                      const SearchScreen(),
                  transitionsBuilder: (context, animation, secondaryAnimation, child) {
                    return FadeTransition(opacity: animation, child: child);
                  },
                  transitionDuration: const Duration(milliseconds: 300),
                ),
              );
            },
            child:
                Icon(Icons.search, size: 22, color: iconColor),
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
                  pageBuilder:
                      (context, animation, secondaryAnimation) =>
                          const CartScreen(),
                  transitionsBuilder: (context, animation,
                      secondaryAnimation, child) {
                    return FadeTransition(
                        opacity: animation, child: child);
                  },
                  transitionDuration:
                      const Duration(milliseconds: 350),
                ),
              );
            },
            child: Consumer<CartProvider>(
              builder: (context, cart, _) {
                return Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Icon(Icons.shopping_bag_outlined,
                        size: 22, color: iconColor),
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
          Container(
            color: const Color(0xFF2A2A2A),
            child: ProgressiveImage(
              imageUrl: 'https://images.unsplash.com/photo-1490481651871-ab68de25d43d?w=800',
              fit: BoxFit.cover,
              color: Colors.black.withValues(alpha: 0.2),
              colorBlendMode: BlendMode.darken,
            ),
          ),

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
                  'WINTER ESSENTIALS',
                  style: AppTypography.label.copyWith(
                    fontSize: 9,
                    letterSpacing: 3.5,
                    color: AppColors.softWhite.withValues(alpha: 0.8),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Less is Luxury.',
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
                    color: AppColors.softWhite
                        .withValues(alpha: 0.7),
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
                    color: AppColors.softWhite
                        .withValues(alpha: 0.7),
                  ),
                ),
                const SizedBox(width: 6),
                Icon(
                  Icons.arrow_forward,
                  size: 13,
                  color: AppColors.softWhite
                      .withValues(alpha: 0.7),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ─── Section 3: Product horizontal list ───

  Widget _buildProductSection(
      String title, List<ProductModel> products) {
    return Column(
      children: [
        _sectionHeader(title, 'View All'),
        const SizedBox(height: 18),
        SizedBox(
          height: 280,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding:
                const EdgeInsets.symmetric(horizontal: 24),
            itemCount: products.length,
            separatorBuilder: (_, __) =>
                const SizedBox(width: 16),
            itemBuilder: (context, index) {
              return _ProductCard(
                product: products[index],
                width: 170,
                imageHeight: 220,
              );
            },
          ),
        ),
      ],
    );
  }

  // ─── Section 4: Trending Now (masonry grid) ───

  Widget _buildTrendingGrid(List<ProductModel> trending) {
    return Column(
      children: [
        _sectionHeader('Trending Now', 'View All'),
        const SizedBox(height: 18),
        Padding(
          padding:
              const EdgeInsets.symmetric(horizontal: 24),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Left column — taller cards
              Expanded(
                child: Column(
                  children: List.generate(
                    (trending.length / 2).ceil(),
                    (index) {
                      final i = index * 2;
                      if (i >= trending.length) {
                        return const SizedBox.shrink();
                      }
                      return Padding(
                        padding: EdgeInsets.only(
                          bottom: i + 2 < trending.length
                              ? 16.0
                              : 0,
                        ),
                        child: _ProductCard(
                          product: trending[i],
                          width: double.infinity,
                          imageHeight:
                              index.isEven ? 240 : 200,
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
                      (trending.length / 2).floor(),
                      (index) {
                        final i = index * 2 + 1;
                        if (i >= trending.length) {
                          return const SizedBox.shrink();
                        }
                        return Padding(
                          padding: EdgeInsets.only(
                            bottom: i + 2 < trending.length
                                ? 16.0
                                : 0,
                          ),
                          child: _ProductCard(
                            product: trending[i],
                            width: double.infinity,
                            imageHeight:
                                index.isEven ? 200 : 240,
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

  // ─── Section 5: Collections ───

  Widget _buildCollections(
      List<CollectionModel> collections) {
    return Column(
      children: [
        _sectionHeader('Collections', null),
        const SizedBox(height: 18),
        SizedBox(
          height: 200,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding:
                const EdgeInsets.symmetric(horizontal: 24),
            itemCount: collections.length,
            separatorBuilder: (_, __) =>
                const SizedBox(width: 16),
            itemBuilder: (context, index) {
              return EditorialCollectionBanner(collection: collections[index]);
            },
          ),
        ),
      ],
    );
  }

  // ─── Section Header Helper ───

  Widget _sectionHeader(String title, String? action) {
    return Padding(
      padding:
          const EdgeInsets.symmetric(horizontal: 24),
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
//  PRODUCT CARD (data-driven)
// ═══════════════════════════════════════════════════════

class _ProductCard extends StatelessWidget {
  final ProductModel product;
  final double width;
  final double imageHeight;

  const _ProductCard({
    required this.product,
    required this.width,
    required this.imageHeight,
  });

  void _openProduct(BuildContext context) {
    context.read<ProductProvider>().trackViewProduct(product.id);
    Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder:
            (context, animation, secondaryAnimation) =>
                ProductScreen(product: product),
        transitionsBuilder:
            (context, animation, secondaryAnimation, child) {
          return FadeTransition(
              opacity: animation, child: child);
        },
        transitionDuration:
            const Duration(milliseconds: 350),
      ),
    );
  }

  void _toggleWishlist(BuildContext context) {
    final wishlist = context.read<WishlistProvider>();
    wishlist.toggleItem(product.id);
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<WishlistProvider>(
      builder: (context, wishlist, _) {
        final isWishlisted =
            wishlist.isWishlisted(product.id);

        return GestureDetector(
          onTap: () => _openProduct(context),
          child: SizedBox(
            width: width,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Image
                Stack(
                  children: [
                    if (product.primaryImage != null)
                      ProgressiveImage(
                        imageUrl: product.primaryImage!,
                        width: width,
                        height: imageHeight,
                        fit: BoxFit.cover,
                      )
                    else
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
                        onTap: () =>
                            _toggleWishlist(context),
                        child: Icon(
                          isWishlisted
                              ? Icons.favorite
                              : Icons.favorite_border,
                          size: 18,
                          color: isWishlisted
                              ? AppColors.matteBlack
                              : AppColors.charcoal
                                  .withValues(alpha: 0.5),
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
                  product.formattedPrice,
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
