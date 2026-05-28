import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_typography.dart';
import 'package:google_fonts/google_fonts.dart';

class AdminMediaScreen extends StatelessWidget {
  const AdminMediaScreen({super.key});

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
              Text('Media Assets', style: AppTypography.heading.copyWith(fontSize: 28)),
              ElevatedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.upload_file, size: 16),
                label: const Text('Upload Asset'),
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
          // Mocking out the buckets view
          Expanded(
            child: GridView.count(
              crossAxisCount: 3,
              crossAxisSpacing: 24,
              mainAxisSpacing: 24,
              children: [
                _buildBucketFolder('product-images', 124),
                _buildBucketFolder('editorial-banners', 12),
                _buildBucketFolder('profile-avatars', 45),
                _buildBucketFolder('collection-assets', 8),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBucketFolder(String name, int fileCount) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.softWhite,
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.folder_outlined, size: 48, color: AppColors.mutedNeutral),
          const SizedBox(height: 16),
          Text(
            name,
            style: GoogleFonts.manrope(fontWeight: FontWeight.w600, fontSize: 14),
          ),
          const SizedBox(height: 8),
          Text(
            '$fileCount files',
            style: AppTypography.body.copyWith(fontSize: 12, color: AppColors.mutedNeutral),
          ),
        ],
      ),
    );
  }
}
