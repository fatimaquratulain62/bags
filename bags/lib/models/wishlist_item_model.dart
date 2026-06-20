import 'package:cloud_firestore/cloud_firestore.dart';

class WishlistItemModel {
  final String productId;
  final String productName;
  final String productImageUrl;
  final double price;
  final Timestamp? addedAt;

  const WishlistItemModel({
    required this.productId,
    required this.productName,
    required this.productImageUrl,
    required this.price,
    this.addedAt,
  });

  factory WishlistItemModel.fromMap(Map<String, dynamic> map) {
    return WishlistItemModel(
      productId: map['productId'] ?? '',
      productName: map['productName'] ?? '',
      productImageUrl: map['productImageUrl'] ?? '',
      price: (map['price'] ?? 0).toDouble(),
      addedAt: map['addedAt'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'productId': productId,
      'productName': productName,
      'productImageUrl': productImageUrl,
      'price': price,
      'addedAt': addedAt ?? FieldValue.serverTimestamp(),
    };
  }
}
