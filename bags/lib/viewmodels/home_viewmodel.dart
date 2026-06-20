import 'package:flutter/material.dart';
import '../models/product_model.dart';
import '../services/firestore_service.dart';
import '../config/constants.dart';

class HomeViewModel extends ChangeNotifier {
  final FirestoreService _firestoreService;

  bool _isLoading = false;
  String? _errorMessage;
  List<ProductModel> _featured = [];
  List<ProductModel> _newArrivals = [];
  List<ProductModel> _bestSellers = [];
  List<ProductModel> _trending = [];

  HomeViewModel(this._firestoreService);

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<ProductModel> get featured => _featured;
  List<ProductModel> get newArrivals => _newArrivals;
  List<ProductModel> get bestSellers => _bestSellers;
  List<ProductModel> get trending => _trending;

  Future<void> loadHomeData() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final results = await Future.wait([
        _firestoreService.getFeaturedProducts(),
        _firestoreService.getProductsByTag(ProductTags.newArrival, limit: 8),
        _firestoreService.getProductsByTag(ProductTags.bestSeller, limit: 8),
        _firestoreService.getProductsByTag(ProductTags.trending, limit: 8),
      ]);
      _featured = results[0];
      _newArrivals = results[1];
      _bestSellers = results[2];
      _trending = results[3];
    } catch (e) {
      _errorMessage = e.toString();
    }
    _isLoading = false;
    notifyListeners();
  }
}
