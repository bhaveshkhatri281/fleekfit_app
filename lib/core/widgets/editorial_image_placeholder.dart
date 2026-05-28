import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

class EditorialImagePlaceholder extends StatelessWidget {
  final double? width;
  final double? height;
  final bool isError;

  const EditorialImagePlaceholder({
    super.key,
    this.width,
    this.height,
    this.isError = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      color: AppColors.divider.withValues(alpha: 0.5),
      child: isError
          ? const Center(
              child: Icon(Icons.image_not_supported_outlined, color: AppColors.mutedNeutral, size: 24),
            )
          : null,
    );
  }
}
