import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'editorial_image_placeholder.dart';

class ProgressiveImage extends StatelessWidget {
  final String imageUrl;
  final double? width;
  final double? height;
  final BoxFit fit;
  final Color? color;
  final BlendMode? colorBlendMode;

  const ProgressiveImage({
    super.key,
    required this.imageUrl,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.color,
    this.colorBlendMode,
  });

  @override
  Widget build(BuildContext context) {
    if (imageUrl.isEmpty) {
      return EditorialImagePlaceholder(width: width, height: height);
    }

    return CachedNetworkImage(
      imageUrl: imageUrl,
      width: width,
      height: height,
      fit: fit,
      color: color,
      colorBlendMode: colorBlendMode,
      fadeInDuration: const Duration(milliseconds: 400),
      fadeOutDuration: const Duration(milliseconds: 400),
      placeholder: (context, url) => EditorialImagePlaceholder(width: width, height: height),
      errorWidget: (context, url, error) => EditorialImagePlaceholder(
        width: width, 
        height: height,
        isError: true,
      ),
    );
  }
}
