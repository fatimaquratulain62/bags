import 'dart:async';
import 'package:flutter/material.dart';
import '../models/wishlist_item_model.dart';
import '../services/wishlist_service.dart';

class WishlistViewModel extends ChangeNotifier {
  final WishlistService _wishlistService;
  String? _userId;
  StreamSubscription? _wishlistSubscription;

  List<WishlistItemModel> _items = [];
  bool _isLoading = false;

  WishlistViewModel(this._wishlistService);

  List<WishlistItemModel> get items => _items;
  bool get isLoading => _isLoading;

  void updateUserId(String? userId) {
    if (_userId == userId) return;
    _userId = userId;
    _wishlistSubscription?.cancel();
    if (userId != null) {
      _listenToWishlist();
    } else {
      _items = [];
      notifyListeners();
    }
  }

  void _listenToWishlist() {
    if (_userId == null) return;
    _isLoading = true;
    notifyListeners();

    _wishlistSubscription = _wishlistService.wishlistStream(_userId!).listen(
      (items) {
        _items = items;
        _isLoading = false;
        notifyListeners();
      },
      onError: (_) {
        _isLoading = false;
        notifyListeners();
      },
    );
  }

  bool isWishlisted(String productId) {
    return _items.any((item) => item.productId == productId);
  }

  Future<void> toggleWishlist(WishlistItemModel item) async {
    if (_userId == null) return;
    await _wishlistService.toggleWishlist(_userId!, item);
  }

  Future<void> removeFromWishlist(String productId) async {
    if (_userId == null) return;
    await _wishlistService.removeFromWishlist(_userId!, productId);
  }

  @override
  void dispose() {
    _wishlistSubscription?.cancel();
    super.dispose();
  }
}
