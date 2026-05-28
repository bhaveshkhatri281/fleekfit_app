import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_typography.dart';
import '../../features/home/providers/product_provider.dart';
import '../../features/home/models/collection_model.dart';
import '../../core/widgets/progressive_image.dart';

class AdminCollectionsScreen extends StatelessWidget {
  const AdminCollectionsScreen({super.key});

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
              Text('Collections & Campaigns', style: AppTypography.heading.copyWith(fontSize: 28)),
              ElevatedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.add, size: 16),
                label: const Text('Create Collection'),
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
                final collections = provider.collections;

                if (provider.isLoadingHome) {
                  return const Center(child: CircularProgressIndicator(color: AppColors.matteBlack));
                }

                if (collections.isEmpty) {
                  return const Text('No collections available.');
                }

                return ListView.separated(
                  itemCount: collections.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 24),
                  itemBuilder: (context, index) {
                    final collection = collections[index];
                    return _CollectionAdminCard(collection: collection);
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

class _CollectionAdminCard extends StatelessWidget {
  final CollectionModel collection;

  const _CollectionAdminCard({required this.collection});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (collection.imageUrl != null)
            SizedBox(
              height: 120,
              width: double.infinity,
              child: ProgressiveImage(
                imageUrl: collection.imageUrl!,
                fit: BoxFit.cover,
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(24),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(collection.name, style: AppTypography.heading.copyWith(fontSize: 18)),
                      if (collection.description != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          collection.description!,
                          style: AppTypography.body.copyWith(color: AppColors.mutedNeutral),
                        ),
                      ],
                    ],
                  ),
                ),
                Switch(
                  value: collection.isActive,
                  onChanged: (v) {},
                  activeTrackColor: AppColors.matteBlack,
                ),
                const SizedBox(width: 16),
                IconButton(
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: () {},
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
