import 'dart:async';
import 'package:flutter/material.dart';
import '../models/cart_item_model.dart';
import '../services/cart_service.dart';
import '../config/constants.dart';

class CartViewModel extends ChangeNotifier {
  final CartService _cartService;
  String? _userId;
  StreamSubscription? _cartSubscription;

  List<CartItemModel> _cartItems = [];
  bool _isLoading = false;
  String? _errorMessage;

  CartViewModel(this._cartService);

  List<CartItemModel> get cartItems => _cartItems;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  int get itemCount => _cartItems.fold(0, (sum, item) => sum + item.quantity);

  double get subtotal =>
      _cartItems.fold(0, (sum, item) => sum + item.totalPrice);

  double get shippingCost =>
      subtotal >= AppConstants.freeShippingThreshold ? 0 : AppConstants.shippingCost;

  double get total => subtotal + shippingCost;

  void updateUserId(String? userId) {
    if (_userId == userId) return;
    _userId = userId;
    _cartSubscription?.cancel();
    if (userId != null) {
      _listenToCart();
    } else {
      _cartItems = [];
      notifyListeners();
    }
  }

  void _listenToCart() {
    if (_userId == null) return;
    _isLoading = true;
    notifyListeners();

    _cartSubscription = _cartService.cartStream(_userId!).listen(
      (items) {
        _cartItems = items;
        _isLoading = false;
        _errorMessage = null;
        notifyListeners();
      },
      onError: (e) {
        _errorMessage = e.toString();
        _isLoading = false;
        notifyListeners();
      },
    );
  }

  Future<void> addToCart(CartItemModel item) async {
    if (_userId == null) return;
    try {
      await _cartService.addToCart(_userId!, item);
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<void> updateQuantity(String itemId, int quantity) async {
    if (_userId == null) return;
    try {
      await _cartService.updateQuantity(_userId!, itemId, quantity);
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<void> removeFromCart(String itemId) async {
    if (_userId == null) return;
    try {
      await _cartService.removeFromCart(_userId!, itemId);
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _cartSubscription?.cancel();
    super.dispose();
  }
}
