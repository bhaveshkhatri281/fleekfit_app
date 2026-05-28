import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../features/wishlist/models/wishlist_item_model.dart';

/// Repository for all wishlist-related Supabase operations.
class WishlistRepository {
  final SupabaseClient _client = Supabase.instance.client;
  static const _table = 'wishlist_items';

  String? get _userId => _client.auth.currentUser?.id;

  /// Fetch all wishlist items for the authenticated user, joined with products
  Future<List<WishlistItemModel>> getWishlistItems() async {
    final uid = _userId;
    if (uid == null) return [];

    try {
      final data = await _client
          .from(_table)
          .select('*, products(*, categories(name))')
          .eq('user_id', uid)
          .order('created_at', ascending: false);

      return (data as List).map((e) => WishlistItemModel.fromJson(e)).toList();
    } catch (e) {
      debugPrint('WishlistRepository.getWishlistItems error: $e');
      return [];
    }
  }

  /// Add a product to the wishlist
  Future<bool> addToWishlist(String productId) async {
    final uid = _userId;
    if (uid == null) return false;

    try {
      // Upsert to handle unique constraint seamlessly
      await _client.from(_table).upsert({
        'user_id': uid,
        'product_id': productId,
      }, onConflict: 'user_id, product_id');
      
      return true;
    } catch (e) {
      debugPrint('WishlistRepository.addToWishlist error: $e');
      return false;
    }
  }

  /// Remove a product from the wishlist
  Future<bool> removeFromWishlist(String productId) async {
    final uid = _userId;
    if (uid == null) return false;

    try {
      await _client
          .from(_table)
          .delete()
          .eq('product_id', productId)
          .eq('user_id', uid);
      return true;
    } catch (e) {
      debugPrint('WishlistRepository.removeFromWishlist error: $e');
      return false;
    }
  }

  /// Clear the entire wishlist for the authenticated user
  Future<bool> clearWishlist() async {
    final uid = _userId;
    if (uid == null) return false;

    try {
      await _client
          .from(_table)
          .delete()
          .eq('user_id', uid);
      return true;
    } catch (e) {
      debugPrint('WishlistRepository.clearWishlist error: $e');
      return false;
    }
  }
}
