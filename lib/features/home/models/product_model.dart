import 'package:flutter/material.dart';

/// Production-ready product model connected to Supabase `products` table.
class ProductModel {
  final String id;
  final String name;
  final String description;
  final double price;
  final double? compareAtPrice;
  final String? categoryId;
  final String? categoryName;
  final List<String> images;
  final List<String> sizes;
  final List<String> colors;
  final int stockQuantity;
  final bool isFeatured;
  final bool isNewArrival;
  final bool isTrending;
  final String? material;
  final String? careInstructions;
  final DateTime? createdAt;

  const ProductModel({
    required this.id,
    required this.name,
    this.description = '',
    required this.price,
    this.compareAtPrice,
    this.categoryId,
    this.categoryName,
    this.images = const [],
    this.sizes = const [],
    this.colors = const [],
    this.stockQuantity = 0,
    this.isFeatured = false,
    this.isNewArrival = false,
    this.isTrending = false,
    this.material,
    this.careInstructions,
    this.createdAt,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    // Handle nested category from joined query
    String? catName;
    if (json['categories'] is Map) {
      catName = json['categories']['name'] as String?;
    }

    return ProductModel(
      id: json['id'] as String,
      name: json['name'] as String? ?? '',
      description: json['description'] as String? ?? '',
      price: _toDouble(json['price']),
      compareAtPrice: json['compare_at_price'] != null
          ? _toDouble(json['compare_at_price'])
          : null,
      categoryId: json['category_id'] as String?,
      categoryName: catName ?? json['category_name'] as String?,
      images: _toStringList(json['images']),
      sizes: _toStringList(json['sizes']),
      colors: _toStringList(json['colors']),
      stockQuantity: json['stock_quantity'] as int? ?? 0,
      isFeatured: json['is_featured'] as bool? ?? false,
      isNewArrival: json['is_new_arrival'] as bool? ?? false,
      isTrending: json['is_trending'] as bool? ?? false,
      material: json['material'] as String?,
      careInstructions: json['care_instructions'] as String?,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'description': description,
        'price': price,
        'compare_at_price': compareAtPrice,
        'category_id': categoryId,
        'images': images,
        'sizes': sizes,
        'colors': colors,
        'stock_quantity': stockQuantity,
        'is_featured': isFeatured,
        'is_new_arrival': isNewArrival,
        'is_trending': isTrending,
        'material': material,
        'care_instructions': careInstructions,
      };

  ProductModel copyWith({
    String? id,
    String? name,
    String? description,
    double? price,
    double? compareAtPrice,
    String? categoryId,
    String? categoryName,
    List<String>? images,
    List<String>? sizes,
    List<String>? colors,
    int? stockQuantity,
    bool? isFeatured,
    bool? isNewArrival,
    bool? isTrending,
    String? material,
    String? careInstructions,
  }) {
    return ProductModel(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      price: price ?? this.price,
      compareAtPrice: compareAtPrice ?? this.compareAtPrice,
      categoryId: categoryId ?? this.categoryId,
      categoryName: categoryName ?? this.categoryName,
      images: images ?? this.images,
      sizes: sizes ?? this.sizes,
      colors: colors ?? this.colors,
      stockQuantity: stockQuantity ?? this.stockQuantity,
      isFeatured: isFeatured ?? this.isFeatured,
      isNewArrival: isNewArrival ?? this.isNewArrival,
      isTrending: isTrending ?? this.isTrending,
      material: material ?? this.material,
      careInstructions: careInstructions ?? this.careInstructions,
    );
  }

  /// Formatted price string for display.
  String get formattedPrice => '₹${_formatNumber(price)}';

  /// Formatted compare-at price, if available.
  String? get formattedCompareAtPrice =>
      compareAtPrice != null ? '₹${_formatNumber(compareAtPrice!)}' : null;

  /// Whether the product is on sale.
  bool get isOnSale =>
      compareAtPrice != null && compareAtPrice! > price;

  /// Primary image URL.
  String? get primaryImage => images.isNotEmpty ? images.first : null;

  /// Placeholder color derived from the product name hash.
  Color get placeholderColor {
    final colors = [
      const Color(0xFFE8E0D0),
      const Color(0xFFD5CFC5),
      const Color(0xFFE0D8CC),
      const Color(0xFFD8D2C8),
      const Color(0xFFE5DDD1),
      const Color(0xFFD2CCC2),
      const Color(0xFF3A3530),
    ];
    return colors[name.hashCode.abs() % colors.length];
  }

  /// Category label for display (uppercase).
  String get categoryLabel =>
      (categoryName ?? 'FASHION').toUpperCase();

  /// Whether the product is in stock.
  bool get inStock => stockQuantity > 0;

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is ProductModel && id == other.id;

  @override
  int get hashCode => id.hashCode;

  // ─── Helpers ───

  static double _toDouble(dynamic value) {
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0;
    return 0;
  }

  static List<String> _toStringList(dynamic value) {
    if (value is List) return value.map((e) => e.toString()).toList();
    return [];
  }

  static String _formatNumber(double value) {
    if (value == value.truncateToDouble()) {
      final intVal = value.toInt();
      final str = intVal.toString();
      final result = StringBuffer();
      int count = 0;
      for (int i = str.length - 1; i >= 0; i--) {
        result.write(str[i]);
        count++;
        if (count == 3 && i > 0) {
          result.write(',');
        } else if (count > 3 && (count - 3) % 2 == 0 && i > 0) {
          result.write(',');
        }
      }
      return result.toString().split('').reversed.join('');
    }
    return value.toStringAsFixed(2);
  }
}
