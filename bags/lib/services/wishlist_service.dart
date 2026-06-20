import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/wishlist_item_model.dart';
import '../config/constants.dart';

class WishlistService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference _wishlistRef(String userId) {
    return _firestore
        .collection(Collections.users)
        .doc(userId)
        .collection(Collections.wishlist);
  }

  Stream<List<WishlistItemModel>> wishlistStream(String userId) {
    return _wishlistRef(userId).snapshots().map((snapshot) {
      return snapshot.docs
          .map((doc) =>
              WishlistItemModel.fromMap(doc.data() as Map<String, dynamic>))
          .toList();
    });
  }

  Future<bool> isWishlisted(String userId, String productId) async {
    final doc = await _wishlistRef(userId).doc(productId).get();
    return doc.exists;
  }

  Future<void> toggleWishlist(String userId, WishlistItemModel item) async {
    final ref = _wishlistRef(userId).doc(item.productId);
    final doc = await ref.get();
    if (doc.exists) {
      await ref.delete();
    } else {
      await ref.set(item.toMap());
    }
  }

  Future<void> removeFromWishlist(String userId, String productId) async {
    await _wishlistRef(userId).doc(productId).delete();
  }
}
