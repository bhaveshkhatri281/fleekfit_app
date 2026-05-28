import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_typography.dart';
import '../../../core/widgets/progressive_image.dart';
import '../models/collection_model.dart';
import '../providers/product_provider.dart';

class EditorialCollectionBanner extends StatelessWidget {
  final CollectionModel collection;

  const EditorialCollectionBanner({super.key, required this.collection});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width * 0.75;

    return GestureDetector(
      onTap: () {
        context.read<ProductProvider>().trackViewCollection(collection.id);
        // Potential navigation to a Collection Detail page in future
      },
      child: SizedBox(
        width: width,
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Background image
            if (collection.imageUrl != null)
              ProgressiveImage(
                imageUrl: collection.imageUrl!,
                fit: BoxFit.cover,
                color: Colors.black.withValues(alpha: 0.35),
                colorBlendMode: BlendMode.darken,
              )
            else
              Container(color: const Color(0xFF2A2A2A)),

            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    collection.seasonLabel,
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
      ),
    );
  }
}
