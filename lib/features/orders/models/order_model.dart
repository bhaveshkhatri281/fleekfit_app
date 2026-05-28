import 'order_item_model.dart';
import 'package:intl/intl.dart';

class OrderModel {
  final String id;
  final String userId;
  final String orderNumber;
  final String status;
  final double subtotal;
  final double deliveryFee;
  final double taxAmount;
  final double totalAmount;
  final String? paymentMethod;
  final String? addressId;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final List<OrderItemModel> items;

  const OrderModel({
    required this.id,
    required this.userId,
    required this.orderNumber,
    required this.status,
    required this.subtotal,
    required this.deliveryFee,
    required this.taxAmount,
    required this.totalAmount,
    this.paymentMethod,
    this.addressId,
    this.createdAt,
    this.updatedAt,
    this.items = const [],
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    return OrderModel(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      orderNumber: json['order_number'] as String,
      status: json['status'] as String,
      subtotal: (json['subtotal'] as num).toDouble(),
      deliveryFee: (json['delivery_fee'] as num).toDouble(),
      taxAmount: (json['tax_amount'] as num).toDouble(),
      totalAmount: (json['total_amount'] as num).toDouble(),
      paymentMethod: json['payment_method'] as String?,
      addressId: json['address_id'] as String?,
      createdAt: json['created_at'] != null ? DateTime.tryParse(json['created_at']) : null,
      updatedAt: json['updated_at'] != null ? DateTime.tryParse(json['updated_at']) : null,
      items: json['order_items'] != null
          ? (json['order_items'] as List).map((i) => OrderItemModel.fromJson(i)).toList()
          : [],
    );
  }

  String get formattedTotal {
    final formatter = NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0);
    return formatter.format(totalAmount);
  }

  String get formattedDate {
    if (createdAt == null) return '';
    return DateFormat('MMM dd, yyyy').format(createdAt!);
  }
}
