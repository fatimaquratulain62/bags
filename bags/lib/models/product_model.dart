import 'package:cloud_firestore/cloud_firestore.dart';

class ProductModel {
  final String id;
  final String name;
  final String description;
  final double price;
  final double? salePrice;
  final String categoryId;
  final String categoryName;
  final List<String> imageUrls;
  final List<String> sizes;
  final List<Map<String, dynamic>> colors;
  final int stock;
  final double averageRating;
  final int reviewCount;
  final List<String> tags;
  final bool isFeatured;
  final List<String> searchKeywords;
  final Timestamp? createdAt;
  final Timestamp? updatedAt;

  const ProductModel({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    this.salePrice,
    required this.categoryId,
    required this.categoryName,
    required this.imageUrls,
    this.sizes = const [],
    this.colors = const [],
    this.stock = 0,
    this.averageRating = 0.0,
    this.reviewCount = 0,
    this.tags = const [],
    this.isFeatured = false,
    this.searchKeywords = const [],
    this.createdAt,
    this.updatedAt,
  });

  String get primaryImage => imageUrls.isNotEmpty ? imageUrls.first : '';
  bool get isOnSale => salePrice != null && salePrice! < price;
  double get effectivePrice => salePrice ?? price;
  bool get inStock => stock > 0;

  factory ProductModel.fromMap(Map<String, dynamic> map, String id) {
    return ProductModel(
      id: id,
      name: map['name'] ?? '',
      description: map['description'] ?? '',
      price: (map['price'] ?? 0).toDouble(),
      salePrice: map['salePrice']?.toDouble(),
      categoryId: map['categoryId'] ?? '',
      categoryName: map['categoryName'] ?? '',
      imageUrls: List<String>.from(map['imageUrls'] ?? []),
      sizes: List<String>.from(map['sizes'] ?? []),
      colors: List<Map<String, dynamic>>.from(map['colors'] ?? []),
      stock: map['stock'] ?? 0,
      averageRating: (map['averageRating'] ?? 0).toDouble(),
      reviewCount: map['reviewCount'] ?? 0,
      tags: List<String>.from(map['tags'] ?? []),
      isFeatured: map['isFeatured'] ?? false,
      searchKeywords: List<String>.from(map['searchKeywords'] ?? []),
      createdAt: map['createdAt'],
      updatedAt: map['updatedAt'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'description': description,
      'price': price,
      'salePrice': salePrice,
      'categoryId': categoryId,
      'categoryName': categoryName,
      'imageUrls': imageUrls,
      'sizes': sizes,
      'colors': colors,
      'stock': stock,
      'averageRating': averageRating,
      'reviewCount': reviewCount,
      'tags': tags,
      'isFeatured': isFeatured,
      'searchKeywords': searchKeywords,
      'createdAt': createdAt ?? FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }
}
