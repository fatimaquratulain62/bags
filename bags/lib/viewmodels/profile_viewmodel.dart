import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';
import '../models/order_model.dart';
import '../services/order_service.dart';
import '../config/constants.dart';

class ProfileViewModel extends ChangeNotifier {
  final OrderService _orderService;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  bool _isLoading = false;
  String? _errorMessage;
  UserModel? _userModel;
  List<OrderModel> _orders = [];

  ProfileViewModel(this._orderService);

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  UserModel? get userModel => _userModel;
  List<OrderModel> get orders => _orders;

  Future<void> loadUserProfile(String userId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final doc = await _firestore
          .collection(Collections.users)
          .doc(userId)
          .get();
      if (doc.exists) {
        _userModel = UserModel.fromMap(doc.data()!, userId);
      }
    } catch (e) {
      _errorMessage = e.toString();
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> loadOrders(String userId) async {
    try {
      _orders = await _orderService.getUserOrders(userId);
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<void> updateProfile(String userId, {String? displayName, String? phone}) async {
    _isLoading = true;
    notifyListeners();
    try {
      final updates = <String, dynamic>{
        'updatedAt': FieldValue.serverTimestamp(),
      };
      if (displayName != null) updates['displayName'] = displayName;
      if (phone != null) updates['phone'] = phone;

      await _firestore.collection(Collections.users).doc(userId).update(updates);
      await loadUserProfile(userId);
    } catch (e) {
      _errorMessage = e.toString();
    }
    _isLoading = false;
    notifyListeners();
  }
}
