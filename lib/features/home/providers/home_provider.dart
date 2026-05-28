import 'package:flutter/foundation.dart';
import '../../../core/repositories/product_repository.dart';
import '../../../core/repositories/category_repository.dart';
import '../../../core/repositories/collection_repository.dart';
import '../models/product_model.dart';
import '../models/category_model.dart';
import '../models/collection_model.dart';

/// Provider that manages all home screen data from Supabase.
class HomeProvider extends ChangeNotifier {
  final ProductRepository _productRepo = ProductRepository();
  final CategoryRepository _categoryRepo = CategoryRepository();
  final CollectionRepository _collectionRepo = CollectionRepository();

  // ─── State ───

  List<ProductModel> _featuredProducts = [];
  List<ProductModel> _newArrivals = [];
  List<ProductModel> _trendingProducts = [];
  List<CategoryModel> _categories = [];
  List<CollectionModel> _collections = [];

  bool _isLoading = true;
  bool _hasError = false;
  String? _errorMessage;

  // ─── Getters ───

  List<ProductModel> get featuredProducts => _featuredProducts;
  List<ProductModel> get newArrivals => _newArrivals;
  List<ProductModel> get trendingProducts => _trendingProducts;
  List<CategoryModel> get categories => _categories;
  List<CollectionModel> get collections => _collections;

  bool get isLoading => _isLoading;
  bool get hasError => _hasError;
  String? get errorMessage => _errorMessage;

  HomeProvider() {
    loadAll();
  }

  /// Load all home screen data concurrently.
  Future<void> loadAll() async {
    _isLoading = true;
    _hasError = false;
    _errorMessage = null;
    notifyListeners();

    try {
      final results = await Future.wait([
        _productRepo.getFeaturedProducts(limit: 10),
        _productRepo.getNewArrivals(limit: 10),
        _productRepo.getTrendingProducts(limit: 10),
        _categoryRepo.getCategories(),
        _collectionRepo.getCollections(),
      ]);

      _featuredProducts = results[0] as List<ProductModel>;
      _newArrivals = results[1] as List<ProductModel>;
      _trendingProducts = results[2] as List<ProductModel>;
      _categories = results[3] as List<CategoryModel>;
      _collections = results[4] as List<CollectionModel>;

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _hasError = true;
      _errorMessage = 'Unable to load. Pull to refresh.';
      debugPrint('HomeProvider.loadAll error: $e');
      notifyListeners();
    }
  }

  /// Refresh all data (pull-to-refresh).
  Future<void> refresh() => loadAll();
}
