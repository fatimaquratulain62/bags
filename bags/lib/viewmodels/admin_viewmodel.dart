import 'package:flutter/material.dart';
import '../models/product_model.dart';
import '../models/order_model.dart';
import '../models/category_model.dart';
import '../services/admin_service.dart';
import '../utils/seed_data.dart';

class AdminViewModel extends ChangeNotifier {
  final AdminService _adminService;

  bool _isLoading = false;
  String? _errorMessage;

  // Dashboard stats
  int _totalProducts = 0;
  int _totalOrders = 0;
  int _pendingOrders = 0;
  double _totalRevenue = 0.0;
  List<OrderModel> _recentOrders = [];

  // Products
  List<ProductModel> _products = [];
  List<ProductModel> _filteredProducts = [];

  // Orders
  List<OrderModel> _orders = [];
  List<OrderModel> _filteredOrders = [];
  String _orderStatusFilter = 'all';

  // Categories
  List<CategoryModel> _categories = [];

  AdminViewModel(this._adminService);

  // Getters
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  int get totalProducts => _totalProducts;
  int get totalOrders => _totalOrders;
  int get pendingOrders => _pendingOrders;
  double get totalRevenue => _totalRevenue;
  List<OrderModel> get recentOrders => _recentOrders;

  List<ProductModel> get products => _filteredProducts.isEmpty && _products.isNotEmpty
      ? _products
      : _filteredProducts;
  List<ProductModel> get allProducts => _products;

  List<OrderModel> get orders => _filteredOrders.isEmpty && _orders.isNotEmpty
      ? _orders
      : _filteredOrders;
  List<OrderModel> get allOrders => _orders;
  String get orderStatusFilter => _orderStatusFilter;

  List<CategoryModel> get categories => _categories;

  // -- Dashboard --
  Future<void> loadDashboardStats() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final stats = await _adminService.getDashboardStats();
      _totalProducts = stats['totalProducts'] ?? 0;
      _totalOrders = stats['totalOrders'] ?? 0;
      _pendingOrders = stats['pendingOrders'] ?? 0;
      _totalRevenue = stats['totalRevenue'] ?? 0.0;

      _recentOrders = await _adminService.getRecentOrders(limit: 5);
    } catch (e) {
      _errorMessage = e.toString();
    }

    _isLoading = false;
    notifyListeners();
  }

  // -- Products --
  Future<void> loadAllProducts() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _products = await _adminService.getAllProducts();
      _filteredProducts = _products;
    } catch (e) {
      _errorMessage = e.toString();
    }

    _isLoading = false;
    notifyListeners();
  }

  Stream<List<ProductModel>> getProductsStream() {
    return _adminService.getProductsStream();
  }

  void filterProducts(String query) {
    if (query.isEmpty) {
      _filteredProducts = _products;
    } else {
      final searchTerm = query.toLowerCase();
      _filteredProducts = _products.where((product) =>
          product.name.toLowerCase().contains(searchTerm) ||
          product.description.toLowerCase().contains(searchTerm) ||
          product.categoryName.toLowerCase().contains(searchTerm)).toList();
    }
    notifyListeners();
  }

  Future<String> addProduct(ProductModel product) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final productId = await _adminService.addProduct(product);
      await loadAllProducts();
      return productId;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  Future<void> updateProduct(String productId, Map<String, dynamic> data) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _adminService.updateProduct(productId, data);
      await loadAllProducts();
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  Future<void> deleteProduct(String productId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _adminService.deleteProduct(productId);
      await loadAllProducts();
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  Future<ProductModel?> getProductById(String productId) async {
    try {
      return await _adminService.getProductById(productId);
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return null;
    }
  }

  // -- Categories --
  Future<void> loadCategories() async {
    try {
      _categories = await _adminService.getCategories();
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Stream<List<CategoryModel>> getCategoriesStream() {
    return _adminService.getCategoriesStream();
  }

  // -- Orders --
  Future<void> loadAllOrders() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _orders = await _adminService.getAllOrders();
      _applyOrderStatusFilter();
    } catch (e) {
      _errorMessage = e.toString();
    }

    _isLoading = false;
    notifyListeners();
  }

  Stream<List<OrderModel>> getAllOrdersStream() {
    return _adminService.getAllOrdersStream();
  }

  void setOrderStatusFilter(String status) {
    _orderStatusFilter = status;
    _applyOrderStatusFilter();
    notifyListeners();
  }

  void _applyOrderStatusFilter() {
    if (_orderStatusFilter == 'all') {
      _filteredOrders = _orders;
    } else {
      _filteredOrders = _orders
          .where((order) => order.status == _orderStatusFilter)
          .toList();
    }
  }

  void searchOrders(String query) {
    if (query.isEmpty) {
      _applyOrderStatusFilter();
    } else {
      final searchTerm = query.toLowerCase();
      _filteredOrders = _orders.where((order) =>
          order.id.toLowerCase().contains(searchTerm) ||
          (order.userEmail ?? '').toLowerCase().contains(searchTerm) ||
          order.shippingAddress.name.toLowerCase().contains(searchTerm)).toList();

      // Apply status filter on top of search
      if (_orderStatusFilter != 'all') {
        _filteredOrders = _filteredOrders
            .where((order) => order.status == _orderStatusFilter)
            .toList();
      }
    }
    notifyListeners();
  }

  Future<void> updateOrderStatus(String orderId, String status) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _adminService.updateOrderStatus(orderId, status);
      await loadAllOrders();
      // Refresh dashboard stats too
      await loadDashboardStats();
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  Future<OrderModel?> getOrderById(String orderId) async {
    try {
      return await _adminService.getOrderById(orderId);
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return null;
    }
  }

  // -- Clear error --
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  // -- Seed Sample Data --
  Future<bool> seedSampleData() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await SeedData.run();
      await loadCategories();
      await loadAllProducts();
      await loadDashboardStats();
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }
}
