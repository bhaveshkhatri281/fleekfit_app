import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../features/home/models/collection_model.dart';

/// Repository for collection-related Supabase queries.
class CollectionRepository {
  final SupabaseClient _client = Supabase.instance.client;

  static const _table = 'product_collections';

  /// Fetch all active collections sorted by sort_order.
  Future<List<CollectionModel>> getCollections() async {
    try {
      final data = await _client
          .from(_table)
          .select()
          .eq('is_active', true)
          .order('sort_order');

      return (data as List).map((e) => CollectionModel.fromJson(e)).toList();
    } catch (e) {
      debugPrint('CollectionRepository.getCollections error: $e');
      return [];
    }
  }

  /// Fetch a collection by slug.
  Future<CollectionModel?> getCollectionBySlug(String slug) async {
    try {
      final data = await _client
          .from(_table)
          .select()
          .eq('slug', slug)
          .single();

      return CollectionModel.fromJson(data);
    } catch (e) {
      debugPrint('CollectionRepository.getCollectionBySlug error: $e');
      return null;
    }
  }

  /// Fetch product IDs in a collection.
  Future<List<String>> getCollectionProductIds(String collectionId) async {
    try {
      final data = await _client
          .from('collection_products')
          .select('product_id')
          .eq('collection_id', collectionId)
          .order('sort_order');

      return (data as List)
          .map((e) => e['product_id'] as String)
          .toList();
    } catch (e) {
      debugPrint('CollectionRepository.getCollectionProductIds error: $e');
      return [];
    }
  }
}
