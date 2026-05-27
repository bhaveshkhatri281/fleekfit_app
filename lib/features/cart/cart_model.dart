import 'package:flutter/material.dart';

class CartItem {
  final String id;
  final String name;
  final String category;
  final String size;
  final double price;
  int quantity;
  final Color imageColor;

  CartItem({
    required this.id,
    required this.name,
    required this.category,
    required this.size,
    required this.price,
    this.quantity = 1,
    required this.imageColor,
  });

  double get totalPrice => price * quantity;
}
