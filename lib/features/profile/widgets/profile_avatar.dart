import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../../../core/constants/app_colors.dart';
import '../providers/profile_provider.dart';
import '../../../core/widgets/progressive_image.dart';

class ProfileAvatar extends StatelessWidget {
  final double radius;

  const ProfileAvatar({super.key, this.radius = 48.0});

  @override
  Widget build(BuildContext context) {
    return Consumer<ProfileProvider>(
      builder: (context, provider, _) {
        final avatarUrl = provider.profile?.avatarUrl;

        return GestureDetector(
          onTap: () async {
            final picker = ImagePicker();
            final xFile = await picker.pickImage(source: ImageSource.gallery, imageQuality: 70);
            if (xFile != null) {
              await provider.uploadAvatar(File(xFile.path));
            }
          },
          child: Stack(
            alignment: Alignment.center,
            children: [
              if (avatarUrl != null)
                ClipOval(
                  child: ProgressiveImage(
                    imageUrl: avatarUrl,
                    width: radius * 2,
                    height: radius * 2,
                    fit: BoxFit.cover,
                  ),
                )
              else
                Container(
                  width: radius * 2,
                  height: radius * 2,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.divider,
                  ),
                  child: Icon(
                    Icons.person_outline,
                    size: radius,
                    color: AppColors.mutedNeutral,
                  ),
                ),
              if (provider.isLoading)
                Container(
                  width: radius * 2,
                  height: radius * 2,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.black.withValues(alpha: 0.3),
                  ),
                  child: const Center(
                    child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(AppColors.softWhite),
                      strokeWidth: 2,
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
