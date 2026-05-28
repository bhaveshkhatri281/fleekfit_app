import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../../../core/realtime/realtime_service.dart';
import '../../../core/repositories/product_repository.dart';
import '../../../core/repositories/category_repository.dart';
import '../../../core/repositories/collection_repository.dart';
import '../models/product_model.dart';
import '../models/category_model.dart';
import '../models/collection_model.dart';

/// Manages all product-related state: Home feed, filtering, search, and pagination.
class ProductProvider extends ChangeNotifier {
  final ProductRepository _productRepo = ProductRepository();
  final CategoryRepository _categoryRepo = CategoryRepository();
  final CollectionRepository _collectionRepo = CollectionRepository();

  // ─── Home Feed State ───
  List<CategoryModel> _categories = [];
  List<CollectionModel> _collections = [];
  List<ProductModel> _featuredProducts = [];
  List<ProductModel> _trendingProducts = [];
  List<ProductModel> _newArrivals = [];

  bool _isLoadingHome = true;
  bool _hasError = false;
  String? _errorMessage;

  // ─── Filtering State ───
  String? _activeCategoryId;

  // ─── Search State ───
  List<ProductModel> _searchResults = [];
  bool _isSearching = false;

  // ─── Pagination State (Foundation) ───
  // Note: Implemented for future infinite scroll integration
  final int _pageSize = 20;
  int _currentPage = 0;
  bool _hasMore = true;

  bool get hasMore => _hasMore;
  int get currentPage => _currentPage;
  int get pageSize => _pageSize;

  Future<void> loadMore() async {
    if (!_hasMore) return;
    _currentPage++;
    // Future: implement _productRepo.getProducts(offset: _currentPage * _pageSize)
    // Placeholder assignment to make field non-final
    if (_currentPage > 10) {
      _hasMore = false;
    }
  }

  // ─── Getters ───
  List<CategoryModel> get categories => _categories;
  List<CollectionModel> get collections => _collections;
  List<ProductModel> get featuredProducts => _featuredProducts;
  List<ProductModel> get trendingProducts => _trendingProducts;
  List<ProductModel> get newArrivals => _newArrivals;
  
  bool get isLoadingHome => _isLoadingHome;
  bool get hasError => _hasError;
  String? get errorMessage => _errorMessage;
  String? get activeCategoryId => _activeCategoryId;

  List<ProductModel> get searchResults => _searchResults;
  bool get isSearching => _isSearching;

  StreamSubscription? _realtimeSub;

  ProductProvider() {
    loadHomeFeed();
    _initRealtimeListener();
  }

  void _initRealtimeListener() {
    _realtimeSub = RealtimeService().eventStream.listen((event) {
      if (event.table == 'products' || event.table == 'categories') {
        // Silently reload to keep UX elegant without flashing loading spinners
        loadHomeFeed(silent: true);
      }
    });
  }

  // ─── Analytics Tracking (Internal Foundation) ───
  void trackViewProduct(String id) {
    debugPrint('[Analytics] Viewed Product: $id');
  }

  void trackViewCollection(String id) {
    debugPrint('[Analytics] Viewed Collection: $id');
  }

  void trackSearch(String query) {
    debugPrint('[Analytics] Searched: "$query"');
  }

  void trackCategoryInteraction(String categoryName) {
    debugPrint('[Analytics] Category Selected: $categoryName');
  }

  // ─── Data Fetching ───

  /// Loads the entire home feed, respecting active category filters
  Future<void> loadHomeFeed({bool silent = false}) async {
    if (!silent) {
      _isLoadingHome = true;
      _hasError = false;
      _errorMessage = null;
      notifyListeners();
    }

    try {
      // If categories/collections aren't loaded yet, fetch them
      if (_categories.isEmpty) {
        final catResults = await Future.wait([
          _categoryRepo.getCategories(),
          _collectionRepo.getCollections(),
        ]);
        _categories = catResults[0] as List<CategoryModel>;
        _collections = catResults[1] as List<CollectionModel>;
      }

      // Fetch products (filtered by active category if any)
      final prodResults = await Future.wait([
        _productRepo.getFeaturedProducts(limit: 10),
        _productRepo.getTrendingProducts(limit: 10),
        _productRepo.getNewArrivals(limit: 10),
      ]);

      List<ProductModel> featured = prodResults[0];
      List<ProductModel> trending = prodResults[1];
      List<ProductModel> arrivals = prodResults[2];

      // Client-side filtering if category is selected 
      // (in a fully scaled app, this would be a backend query per filter)
      if (_activeCategoryId != null) {
        featured = featured.where((p) => p.categoryId == _activeCategoryId).toList();
        trending = trending.where((p) => p.categoryId == _activeCategoryId).toList();
        arrivals = arrivals.where((p) => p.categoryId == _activeCategoryId).toList();
      }

      _featuredProducts = featured;
      _trendingProducts = trending;
      _newArrivals = arrivals;

      _isLoadingHome = false;
      notifyListeners();
    } catch (e) {
      _isLoadingHome = false;
      _hasError = true;
      _errorMessage = 'Unable to load the latest collection right now.';
      debugPrint('ProductProvider.loadHomeFeed error: $e');
      notifyListeners();
    }
  }

  /// Sets the active category and reloads the feed
  void setCategoryFilter(String? categoryId, String? categoryName) {
    if (_activeCategoryId == categoryId) return;
    
    _activeCategoryId = categoryId;
    if (categoryName != null) {
      trackCategoryInteraction(categoryName);
    }
    
    // Optimistic loading state
    _isLoadingHome = true;
    notifyListeners();
    
    loadHomeFeed();
  }

  /// Refresh action
  Future<void> refresh() => loadHomeFeed();

  // ─── Search ───

  Future<void> search(String query) async {
    if (query.trim().isEmpty) {
      _searchResults = [];
      _isSearching = false;
      notifyListeners();
      return;
    }

    _isSearching = true;
    notifyListeners();

    try {
      _searchResults = await _productRepo.searchProducts(query);
      trackSearch(query);
      _isSearching = false;
      notifyListeners();
    } catch (e) {
      _searchResults = [];
      _isSearching = false;
      debugPrint('ProductProvider.search error: $e');
      notifyListeners();
    }
  }

  void clearSearch() {
    _searchResults = [];
    _isSearching = false;
    notifyListeners();
  }

  @override
  void dispose() {
    _realtimeSub?.cancel();
    super.dispose();
  }
}
