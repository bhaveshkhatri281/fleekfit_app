import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../features/home/models/product_model.dart';

/// Repository for all product-related Supabase queries.
class ProductRepository {
  final SupabaseClient _client = Supabase.instance.client;

  static const _table = 'products';
  static const _selectWithCategory =
      '*, categories(name)';

  /// Fetch all products with optional filtering.
  Future<List<ProductModel>> getProducts({
    int limit = 20,
    int offset = 0,
    String? categoryId,
    String? orderBy,
    bool ascending = true,
  }) async {
    try {
      var query = _client
          .from(_table)
          .select(_selectWithCategory);

      if (categoryId != null) {
        query = query.eq('category_id', categoryId);
      }

      final data = await query
          .order(orderBy ?? 'created_at', ascending: ascending)
          .range(offset, offset + limit - 1);

      return (data as List).map((e) => ProductModel.fromJson(e)).toList();
    } catch (e) {
      debugPrint('ProductRepository.getProducts error: $e');
      return [];
    }
  }

  /// Fetch featured products.
  Future<List<ProductModel>> getFeaturedProducts({int limit = 10}) async {
    try {
      final data = await _client
          .from(_table)
          .select(_selectWithCategory)
          .eq('is_featured', true)
          .order('created_at', ascending: false)
          .limit(limit);

      return (data as List).map((e) => ProductModel.fromJson(e)).toList();
    } catch (e) {
      debugPrint('ProductRepository.getFeaturedProducts error: $e');
      return [];
    }
  }

  /// Fetch new arrival products.
  Future<List<ProductModel>> getNewArrivals({int limit = 10}) async {
    try {
      final data = await _client
          .from(_table)
          .select(_selectWithCategory)
          .eq('is_new_arrival', true)
          .order('created_at', ascending: false)
          .limit(limit);

      return (data as List).map((e) => ProductModel.fromJson(e)).toList();
    } catch (e) {
      debugPrint('ProductRepository.getNewArrivals error: $e');
      return [];
    }
  }

  /// Fetch trending products.
  Future<List<ProductModel>> getTrendingProducts({int limit = 10}) async {
    try {
      final data = await _client
          .from(_table)
          .select(_selectWithCategory)
          .eq('is_trending', true)
          .order('created_at', ascending: false)
          .limit(limit);

      return (data as List).map((e) => ProductModel.fromJson(e)).toList();
    } catch (e) {
      debugPrint('ProductRepository.getTrendingProducts error: $e');
      return [];
    }
  }

  /// Fetch a single product by ID.
  Future<ProductModel?> getProductById(String id) async {
    try {
      final data = await _client
          .from(_table)
          .select(_selectWithCategory)
          .eq('id', id)
          .single();

      return ProductModel.fromJson(data);
    } catch (e) {
      debugPrint('ProductRepository.getProductById error: $e');
      return null;
    }
  }

  /// Fetch products by category.
  Future<List<ProductModel>> getProductsByCategory(
    String categoryId, {
    int limit = 20,
    int offset = 0,
  }) async {
    return getProducts(
      categoryId: categoryId,
      limit: limit,
      offset: offset,
    );
  }

  /// Search products by name.
  Future<List<ProductModel>> searchProducts(String query,
      {int limit = 20}) async {
    try {
      final data = await _client
          .from(_table)
          .select(_selectWithCategory)
          .ilike('name', '%$query%')
          .order('name')
          .limit(limit);

      return (data as List).map((e) => ProductModel.fromJson(e)).toList();
    } catch (e) {
      debugPrint('ProductRepository.searchProducts error: $e');
      return [];
    }
  }

  /// Fetch related products (same category, excluding current).
  Future<List<ProductModel>> getRelatedProducts(
    String productId,
    String? categoryId, {
    int limit = 4,
  }) async {
    try {
      var query = _client
          .from(_table)
          .select(_selectWithCategory)
          .neq('id', productId);

      if (categoryId != null) {
        query = query.eq('category_id', categoryId);
      }

      final data = await query
          .order('created_at', ascending: false)
          .limit(limit);

      return (data as List).map((e) => ProductModel.fromJson(e)).toList();
    } catch (e) {
      debugPrint('ProductRepository.getRelatedProducts error: $e');
      return [];
    }
  }
}
