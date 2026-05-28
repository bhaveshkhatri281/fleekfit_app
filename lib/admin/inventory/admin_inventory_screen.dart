import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_typography.dart';
import '../../features/home/providers/product_provider.dart';
import '../../features/home/models/product_model.dart';

class AdminInventoryScreen extends StatelessWidget {
  const AdminInventoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(48),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Inventory', style: AppTypography.heading.copyWith(fontSize: 28)),
          const SizedBox(height: 32),
          Expanded(
            child: Consumer<ProductProvider>(
              builder: (context, provider, _) {
                final products = provider.featuredProducts; // Quick dummy usage

                if (provider.isLoadingHome) {
                  return const Center(child: CircularProgressIndicator(color: AppColors.matteBlack));
                }

                return ListView.separated(
                  itemCount: products.length,
                  separatorBuilder: (_, __) => const Divider(color: AppColors.divider),
                  itemBuilder: (context, index) {
                    final product = products[index];
                    return _InventoryRow(product: product);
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

class _InventoryRow extends StatelessWidget {
  final ProductModel product;

  const _InventoryRow({required this.product});

  @override
  Widget build(BuildContext context) {
    final bool isLowStock = product.stockQuantity <= 5;
    
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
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
                Text('ID: ${product.id.substring(0, 8).toUpperCase()}', style: AppTypography.body.copyWith(fontSize: 10, color: AppColors.mutedNeutral)),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: isLowStock ? Colors.red.withValues(alpha: 0.1) : AppColors.warmBeige.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              isLowStock ? 'LOW STOCK: ${product.stockQuantity}' : '${product.stockQuantity} in stock',
              style: AppTypography.body.copyWith(
                fontSize: 12,
                color: isLowStock ? Colors.red : AppColors.matteBlack,
              ),
            ),
          ),
          const SizedBox(width: 32),
          SizedBox(
            width: 80,
            child: TextFormField(
              initialValue: product.stockQuantity.toString(),
              decoration: const InputDecoration(
                isDense: true,
                labelText: 'Update',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
            ),
          ),
          const SizedBox(width: 16),
          IconButton(
            icon: const Icon(Icons.check_circle_outline, size: 20),
            onPressed: () {
              // Update stock via repository
            },
          ),
        ],
      ),
    );
  }
}
