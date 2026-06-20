import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/cart_item_model.dart';
import '../config/constants.dart';

class CartService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference _cartRef(String userId) {
    return _firestore
        .collection(Collections.users)
        .doc(userId)
        .collection(Collections.cart);
  }

  // Real-time stream of cart items
  Stream<List<CartItemModel>> cartStream(String userId) {
    return _cartRef(userId).snapshots().map((snapshot) {
      return snapshot.docs
          .map((doc) =>
              CartItemModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
          .toList();
    });
  }

  Future<void> addToCart(String userId, CartItemModel item) async {
    // Check if same product with same size and color already exists
    final existing = await _cartRef(userId)
        .where('productId', isEqualTo: item.productId)
        .where('selectedSize', isEqualTo: item.selectedSize)
        .where('selectedColor', isEqualTo: item.selectedColor)
        .get();

    if (existing.docs.isNotEmpty) {
      // Increment quantity
      final doc = existing.docs.first;
      final currentQty = (doc.data() as Map<String, dynamic>)['quantity'] ?? 1;
      await doc.reference.update({'quantity': currentQty + item.quantity});
    } else {
      await _cartRef(userId).add(item.toMap());
    }
  }

  Future<void> updateQuantity(String userId, String itemId, int quantity) async {
    if (quantity <= 0) {
      await removeFromCart(userId, itemId);
    } else {
      await _cartRef(userId).doc(itemId).update({'quantity': quantity});
    }
  }

  Future<void> removeFromCart(String userId, String itemId) async {
    await _cartRef(userId).doc(itemId).delete();
  }

  Future<void> clearCart(String userId) async {
    final snapshot = await _cartRef(userId).get();
    final batch = _firestore.batch();
    for (final doc in snapshot.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();
  }
}
