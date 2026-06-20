import 'package:flutter/material.dart';
import '../models/product_model.dart';
import '../models/review_model.dart';
import '../services/firestore_service.dart';

class ProductDetailViewModel extends ChangeNotifier {
  final FirestoreService _firestoreService;

  bool _isLoading = false;
  String? _errorMessage;
  ProductModel? _product;
  List<ReviewModel> _reviews = [];
  List<ProductModel> _relatedProducts = [];
  String? _selectedSize;
  String? _selectedColor;
  int _selectedColorIndex = 0;

  ProductDetailViewModel(this._firestoreService);

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  ProductModel? get product => _product;
  List<ReviewModel> get reviews => _reviews;
  List<ProductModel> get relatedProducts => _relatedProducts;
  String? get selectedSize => _selectedSize;
  String? get selectedColor => _selectedColor;
  int get selectedColorIndex => _selectedColorIndex;

  Future<void> loadProduct(String productId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final results = await Future.wait([
        _firestoreService.getProductById(productId),
        _firestoreService.getProductReviews(productId),
      ]);
      _product = results[0] as ProductModel?;
      _reviews = results[1] as List<ReviewModel>;

      if (_product != null) {
        _relatedProducts = await _firestoreService.getRelatedProducts(
          _product!.categoryId,
          _product!.id,
        );
        // Set defaults
        if (_product!.sizes.isNotEmpty) _selectedSize = _product!.sizes.first;
        if (_product!.colors.isNotEmpty) {
          _selectedColor = _product!.colors.first['name'] as String?;
        }
      }
    } catch (e) {
      _errorMessage = e.toString();
    }
    _isLoading = false;
    notifyListeners();
  }

  void selectSize(String size) {
    _selectedSize = size;
    notifyListeners();
  }

  void selectColor(String color) {
    _selectedColor = color;
    // Update color index for image carousel linking
    if (_product != null) {
      final idx = _product!.colors.indexWhere((c) => c['name'] == color);
      if (idx >= 0) {
        _selectedColorIndex = idx;
      }
    }
    notifyListeners();
  }
}
