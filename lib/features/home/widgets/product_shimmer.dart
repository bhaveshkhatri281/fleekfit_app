import 'package:flutter/material.dart';

class ProductShimmer extends StatelessWidget {
  const ProductShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _shimmerBlock(120, 16),
        const SizedBox(height: 24),
        SizedBox(
          height: 280,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: 4,
            separatorBuilder: (_, __) => const SizedBox(width: 16),
            itemBuilder: (_, __) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _shimmerBlock(170, 220),
                const SizedBox(height: 10),
                _shimmerBlock(120, 12),
                const SizedBox(height: 6),
                _shimmerBlock(60, 10),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _shimmerBlock(double width, double height) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        // Soft neutral tone for premium placeholder
        color: const Color(0xFFE8E0D0).withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }
}
