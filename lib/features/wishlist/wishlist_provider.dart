import 'package:flutter/material.dart';

// ─── Wishlist item model ───

class WishlistItem {
  final String id;
  final String name;
  final String category;
  final double price;
  final Color imageColor;
  final DateTime addedAt;

  WishlistItem({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    required this.imageColor,
    DateTime? addedAt,
  }) : addedAt = addedAt ?? DateTime.now();
}

// ─── Wishlist sort options ───

enum WishlistSort { recentlyAdded, priceLowToHigh, priceHighToLow }

// ─── Wishlist provider ───

class WishlistProvider extends ChangeNotifier {
  final List<WishlistItem> _items = [
    WishlistItem(
      id: 'wl_1',
      name: 'Structured Wool Overcoat',
      category: 'Outerwear',
      price: 4999,
      imageColor: const Color(0xFFE8E0D0),
      addedAt: DateTime.now().subtract(const Duration(hours: 2)),
    ),
    WishlistItem(
      id: 'wl_2',
      name: 'Slim Tapered Trousers',
      category: 'Bottoms',
      price: 2499,
      imageColor: const Color(0xFF3A3530),
      addedAt: DateTime.now().subtract(const Duration(hours: 5)),
    ),
    WishlistItem(
      id: 'wl_3',
      name: 'Relaxed Linen Shirt',
      category: 'Tops',
      price: 1899,
      imageColor: const Color(0xFFD4C9B8),
      addedAt: DateTime.now().subtract(const Duration(days: 1)),
    ),
    WishlistItem(
      id: 'wl_4',
      name: 'Minimal Leather Belt',
      category: 'Accessories',
      price: 999,
      imageColor: const Color(0xFFE8E0D0),
      addedAt: DateTime.now().subtract(const Duration(days: 2)),
    ),
  ];

  WishlistSort _currentSort = WishlistSort.recentlyAdded;

  List<WishlistItem> get items {
    final sorted = List<WishlistItem>.from(_items);
    switch (_currentSort) {
      case WishlistSort.recentlyAdded:
        sorted.sort((a, b) => b.addedAt.compareTo(a.addedAt));
      case WishlistSort.priceLowToHigh:
        sorted.sort((a, b) => a.price.compareTo(b.price));
      case WishlistSort.priceHighToLow:
        sorted.sort((a, b) => b.price.compareTo(a.price));
    }
    return sorted;
  }

  int get itemCount => _items.length;
  bool get isEmpty => _items.isEmpty;
  WishlistSort get currentSort => _currentSort;

  bool isWishlisted(String id) => _items.any((item) => item.id == id);

  void addItem(WishlistItem item) {
    if (!isWishlisted(item.id)) {
      _items.add(item);
      notifyListeners();
    }
  }

  void removeItem(String id) {
    _items.removeWhere((item) => item.id == id);
    notifyListeners();
  }

  void toggleItem(WishlistItem item) {
    if (isWishlisted(item.id)) {
      removeItem(item.id);
    } else {
      addItem(item);
    }
  }

  void setSort(WishlistSort sort) {
    _currentSort = sort;
    notifyListeners();
  }
}
