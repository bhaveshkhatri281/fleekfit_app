import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../features/cart/models/cart_item_model.dart';

/// Repository for all cart-related Supabase operations.
class CartRepository {
  final SupabaseClient _client = Supabase.instance.client;
  static const _table = 'cart_items';

  String? get _userId => _client.auth.currentUser?.id;

  /// Fetch all cart items for the authenticated user
  Future<List<CartItemModel>> getCartItems() async {
    final uid = _userId;
    if (uid == null) return [];

    try {
      final data = await _client
          .from(_table)
          .select('*, products(*, categories(name))')
          .eq('user_id', uid)
          .order('created_at', ascending: true);

      return (data as List).map((e) => CartItemModel.fromJson(e)).toList();
    } catch (e) {
      debugPrint('CartRepository.getCartItems error: $e');
      return [];
    }
  }

  /// Add an item to the cart or increment quantity if it already exists
  Future<bool> addToCart(String productId, String variantId, int quantity) async {
    final uid = _userId;
    if (uid == null) return false;

    try {
      // Check if item exists
      final existing = await _client
          .from(_table)
          .select()
          .eq('user_id', uid)
          .eq('product_id', productId)
          .eq('variant_id', variantId)
          .maybeSingle();

      if (existing != null) {
        // Update quantity
        final currentQty = existing['quantity'] as int;
        await _client
            .from(_table)
            .update({'quantity': currentQty + quantity})
            .eq('id', existing['id']);
      } else {
        // Insert new
        await _client.from(_table).insert({
          'user_id': uid,
          'product_id': productId,
          'variant_id': variantId,
          'quantity': quantity,
        });
      }
      return true;
    } catch (e) {
      debugPrint('CartRepository.addToCart error: $e');
      return false;
    }
  }

  /// Update the quantity of a specific cart item
  Future<bool> updateQuantity(String cartItemId, int quantity) async {
    final uid = _userId;
    if (uid == null) return false;

    if (quantity <= 0) {
      return removeFromCart(cartItemId);
    }

    try {
      await _client
          .from(_table)
          .update({'quantity': quantity})
          .eq('id', cartItemId)
          .eq('user_id', uid);
      return true;
    } catch (e) {
      debugPrint('CartRepository.updateQuantity error: $e');
      return false;
    }
  }

  /// Remove a specific item from the cart
  Future<bool> removeFromCart(String cartItemId) async {
    final uid = _userId;
    if (uid == null) return false;

    try {
      await _client
          .from(_table)
          .delete()
          .eq('id', cartItemId)
          .eq('user_id', uid);
      return true;
    } catch (e) {
      debugPrint('CartRepository.removeFromCart error: $e');
      return false;
    }
  }

  /// Clear the entire cart for the authenticated user
  Future<bool> clearCart() async {
    final uid = _userId;
    if (uid == null) return false;

    try {
      await _client
          .from(_table)
          .delete()
          .eq('user_id', uid);
      return true;
    } catch (e) {
      debugPrint('CartRepository.clearCart error: $e');
      return false;
    }
  }
}
