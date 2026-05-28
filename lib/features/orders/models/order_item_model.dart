class OrderItemModel {
  final String id;
  final String orderId;
  final String productId;
  final String variantId;
  final int quantity;
  final String productNameSnapshot;
  final double productPriceSnapshot;
  final String? productImageSnapshot;
  final DateTime? createdAt;

  const OrderItemModel({
    required this.id,
    required this.orderId,
    required this.productId,
    required this.variantId,
    required this.quantity,
    required this.productNameSnapshot,
    required this.productPriceSnapshot,
    this.productImageSnapshot,
    this.createdAt,
  });

  factory OrderItemModel.fromJson(Map<String, dynamic> json) {
    return OrderItemModel(
      id: json['id'] as String,
      orderId: json['order_id'] as String,
      productId: json['product_id'] as String,
      variantId: json['variant_id'] as String,
      quantity: json['quantity'] as int,
      productNameSnapshot: json['product_name_snapshot'] as String,
      productPriceSnapshot: (json['product_price_snapshot'] as num).toDouble(),
      productImageSnapshot: json['product_image_snapshot'] as String?,
      createdAt: json['created_at'] != null ? DateTime.tryParse(json['created_at']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'order_id': orderId,
      'product_id': productId,
      'variant_id': variantId,
      'quantity': quantity,
      'product_name_snapshot': productNameSnapshot,
      'product_price_snapshot': productPriceSnapshot,
      'product_image_snapshot': productImageSnapshot,
    };
  }
}
