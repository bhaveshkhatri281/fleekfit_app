import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import 'app_colors.dart';

/// Reusable shimmer loading widgets for the FleekFit brand.
/// Uses subtle warm beige and soft white tones for a premium feel.

class AppShimmer extends StatelessWidget {
  final Widget child;
  const AppShimmer({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: const Color(0xFFE8E0D0).withValues(alpha: 0.4),
      highlightColor: AppColors.softWhite,
      period: const Duration(milliseconds: 1500),
      child: child,
    );
  }
}

/// Shimmer for a product card grid (home screen style)
class ShimmerProductGrid extends StatelessWidget {
  final int count;
  const ShimmerProductGrid({super.key, this.count = 4});

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: SizedBox(
        height: 230,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 24),
          physics: const NeverScrollableScrollPhysics(),
          itemCount: count,
          separatorBuilder: (_, __) => const SizedBox(width: 14),
          itemBuilder: (_, __) => SizedBox(
            width: 160,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 160,
                  height: 180,
                  color: Colors.white,
                ),
                const SizedBox(height: 10),
                Container(width: 100, height: 10, color: Colors.white),
                const SizedBox(height: 6),
                Container(width: 60, height: 10, color: Colors.white),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Shimmer for a list of order cards
class ShimmerOrderList extends StatelessWidget {
  final int count;
  const ShimmerOrderList({super.key, this.count = 3});

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        physics: const NeverScrollableScrollPhysics(),
        itemCount: count,
        itemBuilder: (_, __) => Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Container(
            height: 120,
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: Colors.white),
            ),
          ),
        ),
      ),
    );
  }
}

/// Shimmer for wishlist grid cards
class ShimmerWishlistGrid extends StatelessWidget {
  const ShimmerWishlistGrid({super.key});

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: GridView.builder(
        padding: const EdgeInsets.fromLTRB(24, 4, 24, 32),
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 16,
          mainAxisSpacing: 20,
          childAspectRatio: 0.52,
        ),
        itemCount: 4,
        itemBuilder: (_, __) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Container(
                width: double.infinity,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 8),
            Container(width: 60, height: 8, color: Colors.white),
            const SizedBox(height: 4),
            Container(width: 100, height: 10, color: Colors.white),
            const SizedBox(height: 4),
            Container(width: 50, height: 8, color: Colors.white),
          ],
        ),
      ),
    );
  }
}
