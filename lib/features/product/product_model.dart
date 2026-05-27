import 'package:flutter/material.dart';

class ProductModel {
  final String id;
  final String name;
  final String price;
  final String category;
  final String description;
  final List<Color> imageColors;

  const ProductModel({
    required this.id,
    required this.name,
    required this.price,
    required this.category,
    this.description =
        'Crafted from premium wool blend. Relaxed tailored silhouette with a clean minimal finish. Dry clean only.',
    this.imageColors = const [
      Color(0xFFE8E0D0),
      Color(0xFF3A3530),
      Color(0xFFD4C9B8),
    ],
  });
}
