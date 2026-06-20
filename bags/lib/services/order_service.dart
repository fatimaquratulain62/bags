import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/order_model.dart';
import '../models/cart_item_model.dart';
import '../models/address_model.dart';
import '../config/constants.dart';
import 'cart_service.dart';

class OrderService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final CartService _cartService = CartService();

  Future<String> placeOrder({
    required String userId,
    required List<CartItemModel> cartItems,
    required AddressModel address,
    required double subtotal,
    required double shippingCost,
  }) async {
    final orderItems = cartItems.map((item) => {
      'productId': item.productId,
      'productName': item.productName,
      'productImageUrl': item.productImageUrl,
      'price': item.price,
      'selectedSize': item.selectedSize,
      'selectedColor': item.selectedColor,
      'quantity': item.quantity,
    }).toList();

    final orderRef = await _firestore.collection(Collections.orders).add({
      'userId': userId,
      'items': orderItems,
      'subtotal': subtotal,
      'shippingCost': shippingCost,
      'total': subtotal + shippingCost,
      'shippingAddress': address.toMap(),
      'status': 'pending',
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });

    // Clear cart after order
    await _cartService.clearCart(userId);

    return orderRef.id;
  }

  Future<List<OrderModel>> getUserOrders(String userId) async {
    final snapshot = await _firestore
        .collection(Collections.orders)
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .get();
    return snapshot.docs
        .map((doc) => OrderModel.fromMap(doc.data(), doc.id))
        .toList();
  }

  Future<OrderModel?> getOrderById(String orderId) async {
    final doc =
        await _firestore.collection(Collections.orders).doc(orderId).get();
    if (!doc.exists) return null;
    return OrderModel.fromMap(doc.data()!, doc.id);
  }
}
