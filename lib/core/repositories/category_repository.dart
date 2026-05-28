import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../features/home/models/category_model.dart';

/// Repository for category-related Supabase queries.
class CategoryRepository {
  final SupabaseClient _client = Supabase.instance.client;

  static const _table = 'categories';

  /// Fetch all active categories sorted by sort_order.
  Future<List<CategoryModel>> getCategories() async {
    try {
      final data = await _client
          .from(_table)
          .select()
          .eq('is_active', true)
          .order('sort_order');

      return (data as List).map((e) => CategoryModel.fromJson(e)).toList();
    } catch (e) {
      debugPrint('CategoryRepository.getCategories error: $e');
      return [];
    }
  }

  /// Fetch a category by slug.
  Future<CategoryModel?> getCategoryBySlug(String slug) async {
    try {
      final data = await _client
          .from(_table)
          .select()
          .eq('slug', slug)
          .single();

      return CategoryModel.fromJson(data);
    } catch (e) {
      debugPrint('CategoryRepository.getCategoryBySlug error: $e');
      return null;
    }
  }
}
