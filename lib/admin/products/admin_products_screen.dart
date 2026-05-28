import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_typography.dart';
import 'package:provider/provider.dart';
import '../../features/home/providers/product_provider.dart';
import '../../features/home/models/product_model.dart';
import 'admin_product_editor.dart';

class AdminProductsScreen extends StatelessWidget {
  const AdminProductsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(48),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Products', style: AppTypography.heading.copyWith(fontSize: 28)),
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const AdminProductEditor()),
                  );
                },
                icon: const Icon(Icons.add, size: 16),
                label: const Text('Add Product'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.matteBlack,
                  foregroundColor: AppColors.softWhite,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                ),
              ),
            ],
          ),
          const SizedBox(height: 32),
          Expanded(
            child: Consumer<ProductProvider>(
              builder: (context, provider, _) {
                final products = provider.featuredProducts; // Quick dummy usage of loaded products for now

                if (provider.isLoadingHome) {
                  return const Center(child: CircularProgressIndicator(color: AppColors.matteBlack));
                }

                return ListView.separated(
                  itemCount: products.length,
                  separatorBuilder: (_, __) => const Divider(color: AppColors.divider),
                  itemBuilder: (context, index) {
                    final product = products[index];
                    return _ProductAdminRow(product: product);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ProductAdminRow extends StatelessWidget {
  final ProductModel product;

  const _ProductAdminRow({required this.product});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 64,
            color: product.placeholderColor,
            child: product.primaryImage != null
                ? Image.network(product.primaryImage!, fit: BoxFit.cover)
                : null,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(product.name, style: AppTypography.heading.copyWith(fontSize: 14)),
                const SizedBox(height: 4),
                Text(product.formattedPrice, style: AppTypography.body.copyWith(fontSize: 12)),
              ],
            ),
          ),
          Text(
            '${product.stockQuantity} in stock',
            style: AppTypography.body.copyWith(
              fontSize: 12,
              color: product.stockQuantity > 5 ? AppColors.charcoal : Colors.red,
            ),
          ),
          const SizedBox(width: 32),
          IconButton(
            icon: const Icon(Icons.edit_outlined, size: 20),
            onPressed: () {
              // Edit Product
            },
          ),
        ],
      ),
    );
  }
}
