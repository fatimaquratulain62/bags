import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../models/product_model.dart';
import '../models/category_model.dart';
import '../models/review_model.dart';
import '../config/constants.dart';

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // -- Categories --
  Future<List<CategoryModel>> getCategories() async {
    try {
      final snapshot = await _firestore
          .collection(Collections.categories)
          .where('isActive', isEqualTo: true)
          .orderBy('sortOrder')
          .get();
      return snapshot.docs
          .map((doc) => CategoryModel.fromMap(doc.data(), doc.id))
          .toList();
    } catch (e) {
      // Fallback: get all categories without composite index
      try {
        final snapshot = await _firestore
            .collection(Collections.categories)
            .get();
        final categories = snapshot.docs
            .map((doc) => CategoryModel.fromMap(doc.data(), doc.id))
            .where((cat) => cat.isActive)
            .toList();
        categories.sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
        return categories;
      } catch (e2) {
        debugPrint('Failed to load categories: $e2');
        return [];
      }
    }
  }

  // -- Products --
  Future<List<ProductModel>> getProductsByCategory(
    String categoryId, {
    DocumentSnapshot? lastDoc,
    int limit = 10,
  }) async {
    try {
      Query query = _firestore
          .collection(Collections.products)
          .where('categoryId', isEqualTo: categoryId)
          .orderBy('createdAt', descending: true)
          .limit(limit);

      if (lastDoc != null) {
        query = query.startAfterDocument(lastDoc);
      }

      final snapshot = await query.get();
      return snapshot.docs
          .map((doc) =>
              ProductModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
          .toList();
    } catch (e) {
      // Fallback without orderBy (index may not exist)
      try {
        final snapshot = await _firestore
            .collection(Collections.products)
            .where('categoryId', isEqualTo: categoryId)
            .limit(limit)
            .get();
        return snapshot.docs
            .map((doc) =>
                ProductModel.fromMap(doc.data(), doc.id))
            .toList();
      } catch (e2) {
        debugPrint('Failed to load products by category: $e2');
        return [];
      }
    }
  }

  Future<List<ProductModel>> getProductsByTag(String tag, {int limit = 10}) async {
    try {
      final snapshot = await _firestore
          .collection(Collections.products)
          .where('tags', arrayContains: tag)
          .limit(limit)
          .get();
      return snapshot.docs
          .map((doc) => ProductModel.fromMap(doc.data(), doc.id))
          .toList();
    } catch (e) {
      debugPrint('Failed to load products by tag: $e');
      return [];
    }
  }

  Future<List<ProductModel>> getFeaturedProducts() async {
    try {
      final snapshot = await _firestore
          .collection(Collections.products)
          .where('isFeatured', isEqualTo: true)
          .limit(5)
          .get();
      return snapshot.docs
          .map((doc) => ProductModel.fromMap(doc.data(), doc.id))
          .toList();
    } catch (e) {
      debugPrint('Failed to load featured products: $e');
      return [];
    }
  }

  Future<ProductModel?> getProductById(String productId) async {
    final doc = await _firestore
        .collection(Collections.products)
        .doc(productId)
        .get();
    if (!doc.exists) return null;
    return ProductModel.fromMap(doc.data()!, doc.id);
  }

  Future<List<ProductModel>> getRelatedProducts(
    String categoryId,
    String excludeProductId, {
    int limit = 6,
  }) async {
    try {
      final snapshot = await _firestore
          .collection(Collections.products)
          .where('categoryId', isEqualTo: categoryId)
          .limit(limit + 1)
          .get();
      return snapshot.docs
          .where((doc) => doc.id != excludeProductId)
          .take(limit)
          .map((doc) => ProductModel.fromMap(doc.data(), doc.id))
          .toList();
    } catch (e) {
      debugPrint('Failed to load related products: $e');
      return [];
    }
  }

  // -- Reviews --
  Future<List<ReviewModel>> getProductReviews(
    String productId, {
    int limit = 10,
  }) async {
    try {
      final snapshot = await _firestore
          .collection(Collections.products)
          .doc(productId)
          .collection(Collections.reviews)
          .orderBy('createdAt', descending: true)
          .limit(limit)
          .get();
      return snapshot.docs
          .map((doc) => ReviewModel.fromMap(doc.data(), doc.id))
          .toList();
    } catch (e) {
      // Fallback without orderBy
      try {
        final snapshot = await _firestore
            .collection(Collections.products)
            .doc(productId)
            .collection(Collections.reviews)
            .limit(limit)
            .get();
        return snapshot.docs
            .map((doc) => ReviewModel.fromMap(doc.data(), doc.id))
            .toList();
      } catch (e2) {
        debugPrint('Failed to load reviews: $e2');
        return [];
      }
    }
  }

  Future<void> addReview(String productId, ReviewModel review) async {
    await _firestore
        .collection(Collections.products)
        .doc(productId)
        .collection(Collections.reviews)
        .add(review.toMap());

    // Update product's average rating and review count
    final reviews = await getProductReviews(productId, limit: 1000);
    final avgRating =
        reviews.fold<double>(0, (total, r) => total + r.rating) / reviews.length;
    await _firestore.collection(Collections.products).doc(productId).update({
      'averageRating': avgRating,
      'reviewCount': reviews.length,
    });
  }

  // -- Search (prefix-based) --
  Future<List<ProductModel>> searchProducts(String query, {int limit = 20}) async {
    final searchTerm = query.toLowerCase().trim();
    if (searchTerm.isEmpty) return [];

    // First try exact keyword match
    try {
      final snapshot = await _firestore
          .collection(Collections.products)
          .where('searchKeywords', arrayContains: searchTerm)
          .limit(limit)
          .get();
      if (snapshot.docs.isNotEmpty) {
        return snapshot.docs
            .map((doc) => ProductModel.fromMap(doc.data(), doc.id))
            .toList();
      }
    } catch (_) {}

    // Fallback: fetch all products and do client-side prefix search
    try {
      final snapshot = await _firestore
          .collection(Collections.products)
          .get();
      final allProducts = snapshot.docs
          .map((doc) => ProductModel.fromMap(doc.data(), doc.id))
          .toList();

      return allProducts.where((product) {
        final name = product.name.toLowerCase();
        final desc = product.description.toLowerCase();
        final category = product.categoryName.toLowerCase();
        final keywords = product.searchKeywords.join(' ').toLowerCase();
        return name.contains(searchTerm) ||
            desc.contains(searchTerm) ||
            category.contains(searchTerm) ||
            keywords.contains(searchTerm);
      }).take(limit).toList();
    } catch (e) {
      debugPrint('Search failed: $e');
      return [];
    }
  }
}
