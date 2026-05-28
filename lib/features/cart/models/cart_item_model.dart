import '../../home/models/product_model.dart';

class CartItemModel {
  final String id;
  final String userId;
  final String productId;
  final String variantId;
  final int quantity;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final ProductModel? product;

  const CartItemModel({
    required this.id,
    required this.userId,
    required this.productId,
    required this.variantId,
    required this.quantity,
    this.createdAt,
    this.updatedAt,
    this.product,
  });

  factory CartItemModel.fromJson(Map<String, dynamic> json) {
    return CartItemModel(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      productId: json['product_id'] as String,
      variantId: json['variant_id'] as String,
      quantity: json['quantity'] as int,
      createdAt: json['created_at'] != null ? DateTime.tryParse(json['created_at']) : null,
      updatedAt: json['updated_at'] != null ? DateTime.tryParse(json['updated_at']) : null,
      product: json['products'] != null ? ProductModel.fromJson(json['products']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'product_id': productId,
      'variant_id': variantId,
      'quantity': quantity,
    };
  }
}
