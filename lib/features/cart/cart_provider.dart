import 'package:flutter/material.dart';
import 'cart_model.dart';

class CartProvider extends ChangeNotifier {
  final List<CartItem> _items = [
    // Pre-populated test items
    CartItem(
      id: 'test_1',
      name: 'Structured Wool Overcoat',
      category: 'Outerwear',
      size: 'M',
      price: 4999,
      quantity: 1,
      imageColor: const Color(0xFFE8E0D0),
    ),
    CartItem(
      id: 'test_2',
      name: 'Slim Tapered Trousers',
      category: 'Bottoms',
      size: 'L',
      price: 2499,
      quantity: 2,
      imageColor: const Color(0xFF3A3530),
    ),
  ];

  List<CartItem> get items => List.unmodifiable(_items);

  int get itemCount => _items.length;

  bool get isEmpty => _items.isEmpty;

  double get subtotal =>
      _items.fold(0, (sum, item) => sum + item.totalPrice);

  double get shipping => 0; // Free shipping

  double get tax => (subtotal * 0.05); // 5% estimated tax

  double get total => subtotal + shipping + tax;

  void addItem(CartItem item) {
    // Check if item with same id and size already exists
    final existingIndex = _items.indexWhere(
      (i) => i.id == item.id && i.size == item.size,
    );
    if (existingIndex != -1) {
      _items[existingIndex].quantity += item.quantity;
    } else {
      _items.add(item);
    }
    notifyListeners();
  }

  void removeItem(String id) {
    _items.removeWhere((item) => item.id == id);
    notifyListeners();
  }

  void incrementQuantity(String id) {
    final index = _items.indexWhere((item) => item.id == id);
    if (index != -1) {
      _items[index].quantity++;
      notifyListeners();
    }
  }

  void decrementQuantity(String id) {
    final index = _items.indexWhere((item) => item.id == id);
    if (index != -1) {
      if (_items[index].quantity > 1) {
        _items[index].quantity--;
      } else {
        _items.removeAt(index);
      }
      notifyListeners();
    }
  }

  void clearCart() {
    _items.clear();
    notifyListeners();
  }
}
