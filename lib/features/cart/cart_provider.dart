import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/repositories/cart_repository.dart';
import '../../../core/realtime/realtime_service.dart';
import 'models/cart_item_model.dart';
import 'utils/cart_pricing.dart';

/// Provides global cart state, synced with Supabase Backend.
class CartProvider extends ChangeNotifier {
  final CartRepository _repo = CartRepository();

  List<CartItemModel> _items = [];
  bool _isLoading = false;
  bool _isSyncing = false;
  String? _errorMessage;

  List<CartItemModel> get items => _items;
  bool get isLoading => _isLoading;
  bool get isSyncing => _isSyncing;
  String? get errorMessage => _errorMessage;

  CartPricing get pricing => CartPricing.calculate(_items);
  int get itemCount => _items.fold<int>(0, (sum, item) => sum + item.quantity);

  StreamSubscription? _realtimeSub;

  CartProvider() {
    _initAuthListener();
    _initRealtimeListener();
  }

  void _initRealtimeListener() {
    _realtimeSub = RealtimeService().eventStream.listen((event) {
      if (event.table == 'cart_items') {
        fetchCart();
      }
    });
  }

  void _initAuthListener() {
    Supabase.instance.client.auth.onAuthStateChange.listen((data) {
      final session = data.session;
      if (session != null) {
        fetchCart(); // User logged in -> load their persistent cart
      } else {
        _items = []; // User logged out -> clear local state
        notifyListeners();
      }
    });
  }

  @override
  void dispose() {
    _realtimeSub?.cancel();
    super.dispose();
  }

  Future<void> fetchCart() async {
    if (Supabase.instance.client.auth.currentUser == null) return;
    
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    _items = await _repo.getCartItems();
    
    _isLoading = false;
    notifyListeners();
  }

  Future<void> addItem(String productId, String variantId, int quantity) async {
    if (Supabase.instance.client.auth.currentUser == null) {
      _errorMessage = 'Please sign in to add items to your bag.';
      notifyListeners();
      return;
    }

    _isSyncing = true;
    _errorMessage = null;
    notifyListeners();

    final success = await _repo.addToCart(productId, variantId, quantity);
    if (success) {
      await fetchCart();
    } else {
      _errorMessage = 'Unable to update your bag right now.';
    }
    
    _isSyncing = false;
    notifyListeners();
  }

  Future<void> updateQuantity(String cartItemId, int quantity) async {
    // Optimistic UI Update
    final index = _items.indexWhere((i) => i.id == cartItemId);
    if (index == -1) return;

    final oldItem = _items[index];
    if (quantity <= 0) {
      _items.removeAt(index);
    } else {
      _items[index] = CartItemModel(
        id: oldItem.id,
        userId: oldItem.userId,
        productId: oldItem.productId,
        variantId: oldItem.variantId,
        quantity: quantity,
        createdAt: oldItem.createdAt,
        updatedAt: oldItem.updatedAt,
        product: oldItem.product,
      );
    }
    notifyListeners();

    final success = await _repo.updateQuantity(cartItemId, quantity);
    if (!success) {
      _errorMessage = 'Unable to update your bag right now.';
      await fetchCart(); // rollback
    }
  }

  Future<void> removeItem(String cartItemId) async {
    // Optimistic UI Update
    final index = _items.indexWhere((i) => i.id == cartItemId);
    if (index == -1) return;
    
    _items.removeAt(index);
    notifyListeners();

    final success = await _repo.removeFromCart(cartItemId);
    if (!success) {
      _errorMessage = 'Unable to update your bag right now.';
      await fetchCart(); // rollback
    }
  }

  Future<void> clearCart() async {
    _items.clear();
    notifyListeners();

    await _repo.clearCart();
  }
}
