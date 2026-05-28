import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../features/orders/models/order_model.dart';
import '../../features/orders/models/order_item_model.dart';

class OrderRepository {
  final SupabaseClient _client = Supabase.instance.client;

  String? get _userId => _client.auth.currentUser?.id;

  /// Fetch user order history
  Future<List<OrderModel>> getOrders() async {
    final uid = _userId;
    if (uid == null) return [];

    try {
      final data = await _client
          .from('orders')
          .select('*, order_items(*)')
          .eq('user_id', uid)
          .order('created_at', ascending: false);

      return (data as List).map((e) => OrderModel.fromJson(e)).toList();
    } catch (e) {
      debugPrint('OrderRepository.getOrders error: $e');
      return [];
    }
  }

  /// Create a new order and order_items transactionally
  Future<OrderModel?> createOrder({
    required double subtotal,
    required double deliveryFee,
    required double taxAmount,
    required double totalAmount,
    required String paymentMethod,
    required String addressId,
    required List<OrderItemModel> items,
  }) async {
    final uid = _userId;
    if (uid == null) return null;

    final orderNumber = 'ORD-${DateTime.now().millisecondsSinceEpoch.toString().substring(5)}';

    try {
      // Create Order
      final orderResponse = await _client.from('orders').insert({
        'user_id': uid,
        'order_number': orderNumber,
        'status': 'processing',
        'subtotal': subtotal,
        'delivery_fee': deliveryFee,
        'tax_amount': taxAmount,
        'total_amount': totalAmount,
        'payment_method': paymentMethod,
        'address_id': addressId,
      }).select().single();

      final orderId = orderResponse['id'] as String;

      // Create Order Items mapping order_id
      final orderItemsData = items.map((item) {
        final json = item.toJson();
        json['order_id'] = orderId;
        return json;
      }).toList();

      await _client.from('order_items').insert(orderItemsData);

      // Clear the Cart for this user
      await _client.from('cart_items').delete().eq('user_id', uid);

      // Return the complete order object
      final completeOrder = await _client
          .from('orders')
          .select('*, order_items(*)')
          .eq('id', orderId)
          .single();

      return OrderModel.fromJson(completeOrder);
    } catch (e) {
      debugPrint('OrderRepository.createOrder error: $e');
      return null;
    }
  }
}
