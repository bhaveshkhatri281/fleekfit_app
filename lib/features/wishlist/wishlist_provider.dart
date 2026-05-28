import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/repositories/wishlist_repository.dart';
import '../../../core/realtime/realtime_service.dart';
import 'models/wishlist_item_model.dart';

enum WishlistSort { recentlyAdded, priceLowToHigh, priceHighToLow }

/// Provides global wishlist state, synced with Supabase Backend.
class WishlistProvider extends ChangeNotifier {
  final WishlistRepository _repo = WishlistRepository();

  List<WishlistItemModel> _items = [];
  final Set<String> _savedProductIds = {};
  
  bool _isLoading = false;
  String? _errorMessage;
  WishlistSort _currentSort = WishlistSort.recentlyAdded;

  List<WishlistItemModel> get items => _sortedItems;
  Set<String> get savedProductIds => _savedProductIds;
  bool get isLoading => _isLoading;
  bool get isEmpty => _items.isEmpty;
  int get itemCount => _items.length;
  WishlistSort get currentSort => _currentSort;
  String? get errorMessage => _errorMessage;

  StreamSubscription? _realtimeSub;

  WishlistProvider() {
    _initAuthListener();
    _initRealtimeListener();
  }

  void _initRealtimeListener() {
    _realtimeSub = RealtimeService().eventStream.listen((event) {
      if (event.table == 'wishlist_items') {
        fetchWishlist();
      }
    });
  }

  void _initAuthListener() {
    Supabase.instance.client.auth.onAuthStateChange.listen((data) {
      final session = data.session;
      if (session != null) {
        fetchWishlist();
      } else {
        _items = [];
        _savedProductIds.clear();
        notifyListeners();
      }
    });
  }

  @override
  void dispose() {
    _realtimeSub?.cancel();
    super.dispose();
  }

  bool isWishlisted(String productId) {
    return _savedProductIds.contains(productId);
  }

  Future<void> fetchWishlist() async {
    if (Supabase.instance.client.auth.currentUser == null) return;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    _items = await _repo.getWishlistItems();
    
    _savedProductIds.clear();
    for (var item in _items) {
      _savedProductIds.add(item.productId);
    }

    _isLoading = false;
    notifyListeners();
  }

  /// Toggles a product in the wishlist (Save / Unsave)
  Future<void> toggleItem(String productId) async {
    if (Supabase.instance.client.auth.currentUser == null) {
      _errorMessage = 'Please sign in to save pieces.';
      notifyListeners();
      return;
    }

    final isCurrentlySaved = _savedProductIds.contains(productId);

    // Optimistic Update
    if (isCurrentlySaved) {
      _savedProductIds.remove(productId);
      _items.removeWhere((i) => i.productId == productId);
    } else {
      _savedProductIds.add(productId);
      // We don't have the full product object yet to inject into _items optimistically without querying.
      // So we just add the ID to savedProductIds (which updates hearts globally),
      // and we trigger a silent fetch to get the joined product data for the wishlist screen.
    }
    notifyListeners();

    bool success;
    if (isCurrentlySaved) {
      success = await _repo.removeFromWishlist(productId);
    } else {
      success = await _repo.addToWishlist(productId);
    }

    if (success) {
      // Re-fetch to ensure complete data sync (e.g. joined product details if just added)
      await fetchWishlist();
    } else {
      // Rollback
      _errorMessage = 'Unable to update wishlist right now.';
      if (isCurrentlySaved) {
        _savedProductIds.add(productId);
      } else {
        _savedProductIds.remove(productId);
      }
      await fetchWishlist(); // force restore full state
    }
  }

  Future<void> removeItem(String productId) async {
    if (!_savedProductIds.contains(productId)) return;
    await toggleItem(productId);
  }

  void setSort(WishlistSort sort) {
    _currentSort = sort;
    notifyListeners();
  }

  List<WishlistItemModel> get _sortedItems {
    final list = List<WishlistItemModel>.from(_items);
    switch (_currentSort) {
      case WishlistSort.recentlyAdded:
        // Already sorted by API (created_at DESC)
        break;
      case WishlistSort.priceLowToHigh:
        list.sort((a, b) {
          final pA = a.product?.price ?? 0.0;
          final pB = b.product?.price ?? 0.0;
          return pA.compareTo(pB);
        });
        break;
      case WishlistSort.priceHighToLow:
        list.sort((a, b) {
          final pA = a.product?.price ?? 0.0;
          final pB = b.product?.price ?? 0.0;
          return pB.compareTo(pA);
        });
        break;
    }
    return list;
  }
}
