import 'package:flutter/foundation.dart';
import '../../../core/repositories/order_repository.dart';
import '../../cart/cart_provider.dart';
import '../../orders/models/order_item_model.dart';
import '../../orders/models/order_model.dart';

class CheckoutProvider extends ChangeNotifier {
  final OrderRepository _repo = OrderRepository();
  final CartProvider _cart;

  bool _isProcessing = false;
  String? _errorMessage;

  bool get isProcessing => _isProcessing;
  String? get errorMessage => _errorMessage;

  CheckoutProvider(this._cart);

  Future<OrderModel?> placeOrder({
    required String addressId,
    required String paymentMethod,
  }) async {
    if (_cart.items.isEmpty) {
      _errorMessage = 'Your bag is empty.';
      notifyListeners();
      return null;
    }

    _isProcessing = true;
    _errorMessage = null;
    notifyListeners();

    // Map cart items to order items snapshot
    final orderItems = _cart.items.map((cartItem) {
      final prod = cartItem.product;
      return OrderItemModel(
        id: '', // Supabase assigns this
        orderId: '', // Repository assigns this
        productId: cartItem.productId,
        variantId: cartItem.variantId,
        quantity: cartItem.quantity,
        productNameSnapshot: prod?.name ?? 'Unknown Product',
        productPriceSnapshot: prod?.price ?? 0.0,
        productImageSnapshot: prod?.primaryImage,
      );
    }).toList();

    final order = await _repo.createOrder(
      subtotal: _cart.pricing.subtotal,
      deliveryFee: _cart.pricing.shipping,
      taxAmount: _cart.pricing.tax,
      totalAmount: _cart.pricing.total,
      paymentMethod: paymentMethod,
      addressId: addressId,
      items: orderItems,
    );

    if (order != null) {
      // Force cart provider to empty locally since DB is empty now
      await _cart.fetchCart();
    } else {
      _errorMessage = 'Unable to complete your order right now.';
    }

    _isProcessing = false;
    notifyListeners();
    return order;
  }
}
