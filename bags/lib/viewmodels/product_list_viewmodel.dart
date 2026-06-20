import 'package:flutter/material.dart';
import '../models/product_model.dart';
import '../models/category_model.dart';
import '../services/firestore_service.dart';
import '../config/constants.dart';

enum SortOption { newest, priceAsc, priceDesc, popularity }

class ProductListViewModel extends ChangeNotifier {
  final FirestoreService _firestoreService;

  bool _isLoading = false;
  bool _hasMore = true;
  String? _errorMessage;
  List<ProductModel> _products = [];
  List<ProductModel> _filteredProducts = [];
  List<CategoryModel> _categories = [];
  SortOption _sortOption = SortOption.newest;

  // Filters
  double? _minPrice;
  double? _maxPrice;
  String? _selectedColor;
  String? _selectedSize;

  ProductListViewModel(this._firestoreService);

  bool get isLoading => _isLoading;
  bool get hasMore => _hasMore;
  String? get errorMessage => _errorMessage;
  List<ProductModel> get products => _filteredProducts;
  List<CategoryModel> get categories => _categories;
  SortOption get sortOption => _sortOption;
  double? get minPrice => _minPrice;
  double? get maxPrice => _maxPrice;
  String? get selectedColor => _selectedColor;
  String? get selectedSize => _selectedSize;

  Future<void> loadCategories() async {
    try {
      _categories = await _firestoreService.getCategories();
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<void> loadProducts(String categoryId) async {
    _isLoading = true;
    _errorMessage = null;
    _products = [];
    _filteredProducts = [];
    _hasMore = true;
    notifyListeners();
    try {
      _products = await _firestoreService.getProductsByCategory(
        categoryId,
        limit: AppConstants.productsPerPage,
      );
      _applyFiltersAndSort();
    } catch (e) {
      _errorMessage = e.toString();
    }
    _isLoading = false;
    notifyListeners();
  }

  void setSortOption(SortOption option) {
    _sortOption = option;
    _applyFiltersAndSort();
    notifyListeners();
  }

  void setFilters({
    double? minPrice,
    double? maxPrice,
    String? color,
    String? size,
  }) {
    _minPrice = minPrice;
    _maxPrice = maxPrice;
    _selectedColor = color;
    _selectedSize = size;
    _applyFiltersAndSort();
    notifyListeners();
  }

  void clearFilters() {
    _minPrice = null;
    _maxPrice = null;
    _selectedColor = null;
    _selectedSize = null;
    _applyFiltersAndSort();
    notifyListeners();
  }

  void _applyFiltersAndSort() {
    var filtered = List<ProductModel>.from(_products);

    // Apply filters
    if (_minPrice != null) {
      filtered = filtered.where((p) => p.effectivePrice >= _minPrice!).toList();
    }
    if (_maxPrice != null) {
      filtered = filtered.where((p) => p.effectivePrice <= _maxPrice!).toList();
    }
    if (_selectedColor != null) {
      filtered = filtered.where((p) =>
        p.colors.any((c) => c['name'] == _selectedColor)).toList();
    }
    if (_selectedSize != null) {
      filtered = filtered.where((p) => p.sizes.contains(_selectedSize)).toList();
    }

    // Apply sort
    switch (_sortOption) {
      case SortOption.newest:
        // Already sorted by createdAt from Firestore
        break;
      case SortOption.priceAsc:
        filtered.sort((a, b) => a.effectivePrice.compareTo(b.effectivePrice));
        break;
      case SortOption.priceDesc:
        filtered.sort((a, b) => b.effectivePrice.compareTo(a.effectivePrice));
        break;
      case SortOption.popularity:
        filtered.sort((a, b) => b.averageRating.compareTo(a.averageRating));
        break;
    }

    _filteredProducts = filtered;
  }
}
