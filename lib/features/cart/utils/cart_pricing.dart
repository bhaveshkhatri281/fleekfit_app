import '../models/cart_item_model.dart';
import 'package:intl/intl.dart';

class CartPricing {
  final double subtotal;
  final double shipping;
  final double tax;
  final double total;

  const CartPricing({
    required this.subtotal,
    required this.shipping,
    required this.tax,
    required this.total,
  });

  factory CartPricing.calculate(List<CartItemModel> items) {
    double sub = 0.0;
    for (var item in items) {
      if (item.product != null) {
        sub += item.product!.price * item.quantity;
      }
    }

    // Shipping rules (e.g. Free shipping over ₹10,000)
    double ship = (sub > 10000 || sub == 0) ? 0.0 : 499.0;
    
    // Tax is included in the item prices usually, but we could compute a placeholder here.
    double t = 0.0;

    double tot = sub + ship + t;

    return CartPricing(
      subtotal: sub,
      shipping: ship,
      tax: t,
      total: tot,
    );
  }

  String get formattedSubtotal => _format(subtotal);
  String get formattedShipping => shipping == 0.0 ? 'Free' : _format(shipping);
  String get formattedTotal => _format(total);

  String _format(double amount) {
    final formatter = NumberFormat.currency(
      locale: 'en_IN',
      symbol: '₹',
      decimalDigits: 0,
    );
    return formatter.format(amount);
  }
}
