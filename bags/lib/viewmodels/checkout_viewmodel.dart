import 'package:flutter/material.dart';
import '../models/address_model.dart';
import '../models/cart_item_model.dart';
import '../services/order_service.dart';

class CheckoutViewModel extends ChangeNotifier {
  final OrderService _orderService;

  bool _isLoading = false;
  String? _errorMessage;
  String? _orderId;

  CheckoutViewModel(this._orderService);

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get orderId => _orderId;

  Future<bool> placeOrder({
    required String userId,
    required List<CartItemModel> cartItems,
    required AddressModel address,
    required double subtotal,
    required double shippingCost,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _orderId = await _orderService.placeOrder(
        userId: userId,
        cartItems: cartItems,
        address: address,
        subtotal: subtotal,
        shippingCost: shippingCost,
      );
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
