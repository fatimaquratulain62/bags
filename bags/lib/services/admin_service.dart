import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/product_model.dart';
import '../models/order_model.dart';
import '../models/category_model.dart';
import '../config/constants.dart';

class AdminService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // -- Dashboard Stats --
  Future<Map<String, dynamic>> getDashboardStats() async {
    try {
      // Get total products count
      final productsSnapshot = await _firestore
          .collection(Collections.products)
          .count()
          .get();
      final totalProducts = productsSnapshot.count ?? 0;

      // Get all orders for calculations
      final ordersSnapshot = await _firestore
          .collection(Collections.orders)
          .get();

      final totalOrders = ordersSnapshot.docs.length;

      int pendingOrders = 0;
      double totalRevenue = 0.0;

      for (final doc in ordersSnapshot.docs) {
        final data = doc.data();
        final status = data['status'] as String? ?? 'pending';
        if (status == 'pending') {
          pendingOrders++;
        }
        // Only count revenue from non-cancelled orders
        if (status != 'cancelled') {
          totalRevenue += (data['total'] ?? 0).toDouble();
        }
      }

      return {
        'totalProducts': totalProducts,
        'totalOrders': totalOrders,
        'pendingOrders': pendingOrders,
        'totalRevenue': totalRevenue,
      };
    } catch (e) {
      rethrow;
    }
  }

  // -- Products CRUD --
  Stream<List<ProductModel>> getProductsStream() {
    return _firestore
        .collection(Collections.products)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ProductModel.fromMap(doc.data(), doc.id))
            .toList());
  }

  Future<List<ProductModel>> getAllProducts() async {
    final snapshot = await _firestore
        .collection(Collections.products)
        .orderBy('createdAt', descending: true)
        .get();
    return snapshot.docs
        .map((doc) => ProductModel.fromMap(doc.data(), doc.id))
        .toList();
  }

  Future<ProductModel?> getProductById(String productId) async {
    final doc = await _firestore
        .collection(Collections.products)
        .doc(productId)
        .get();
    if (!doc.exists) return null;
    return ProductModel.fromMap(doc.data()!, doc.id);
  }

  Future<String> addProduct(ProductModel product) async {
    final docRef = await _firestore
        .collection(Collections.products)
        .add(product.toMap());
    return docRef.id;
  }

  Future<void> updateProduct(String productId, Map<String, dynamic> data) async {
    data['updatedAt'] = FieldValue.serverTimestamp();
    await _firestore
        .collection(Collections.products)
        .doc(productId)
        .update(data);
  }

  Future<void> deleteProduct(String productId) async {
    await _firestore
        .collection(Collections.products)
        .doc(productId)
        .delete();
  }

  // -- Categories --
  Future<List<CategoryModel>> getCategories() async {
    try {
      // Try the indexed query first
      final snapshot = await _firestore
          .collection(Collections.categories)
          .where('isActive', isEqualTo: true)
          .orderBy('sortOrder')
          .get();
      final categories = snapshot.docs
          .map((doc) => CategoryModel.fromMap(doc.data(), doc.id))
          .toList();
      if (categories.isEmpty) {
        return await _seedDefaultCategories();
      }
      return categories;
    } catch (e) {
      // Fallback: get all categories without filter/order if index doesn't exist
      try {
        final snapshot = await _firestore
            .collection(Collections.categories)
            .get();
        final categories = snapshot.docs
            .map((doc) => CategoryModel.fromMap(doc.data(), doc.id))
            .where((cat) => cat.isActive)
            .toList();
        // Sort by sortOrder manually
        categories.sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
        if (categories.isEmpty) {
          return await _seedDefaultCategories();
        }
        return categories;
      } catch (e2) {
        return await _seedDefaultCategories();
      }
    }
  }

  /// Seeds default bag categories if Firestore has none
  Future<List<CategoryModel>> _seedDefaultCategories() async {
    final defaultCategories = [
      {
        'name': 'Hand Bag',
        'slug': 'hand-bag',
        'imageUrl': '',
        'description': 'Elegant hand bags for every occasion',
        'sortOrder': 0,
        'isActive': true,
        'createdAt': FieldValue.serverTimestamp(),
      },
      {
        'name': 'Shoulder Bag',
        'slug': 'shoulder-bag',
        'imageUrl': '',
        'description': 'Comfortable shoulder bags for daily use',
        'sortOrder': 1,
        'isActive': true,
        'createdAt': FieldValue.serverTimestamp(),
      },
      {
        'name': 'Tote Bag',
        'slug': 'tote-bag',
        'imageUrl': '',
        'description': 'Spacious tote bags for work and travel',
        'sortOrder': 2,
        'isActive': true,
        'createdAt': FieldValue.serverTimestamp(),
      },
      {
        'name': 'Crossbody Bag',
        'slug': 'crossbody-bag',
        'imageUrl': '',
        'description': 'Hands-free crossbody bags for on the go',
        'sortOrder': 3,
        'isActive': true,
        'createdAt': FieldValue.serverTimestamp(),
      },
      {
        'name': 'Clutch',
        'slug': 'clutch',
        'imageUrl': '',
        'description': 'Stylish clutches for evening events',
        'sortOrder': 4,
        'isActive': true,
        'createdAt': FieldValue.serverTimestamp(),
      },
      {
        'name': 'Backpack',
        'slug': 'backpack',
        'imageUrl': '',
        'description': 'Fashionable backpacks for everyday carry',
        'sortOrder': 5,
        'isActive': true,
        'createdAt': FieldValue.serverTimestamp(),
      },
      {
        'name': 'Satchel',
        'slug': 'satchel',
        'imageUrl': '',
        'description': 'Classic satchels with timeless design',
        'sortOrder': 6,
        'isActive': true,
        'createdAt': FieldValue.serverTimestamp(),
      },
      {
        'name': 'Bucket Bag',
        'slug': 'bucket-bag',
        'imageUrl': '',
        'description': 'Trendy bucket bags with modern appeal',
        'sortOrder': 7,
        'isActive': true,
        'createdAt': FieldValue.serverTimestamp(),
      },
    ];

    final seededCategories = <CategoryModel>[];

    for (final catData in defaultCategories) {
      final docRef = await _firestore
          .collection(Collections.categories)
          .add(catData);
      seededCategories.add(CategoryModel(
        id: docRef.id,
        name: catData['name'] as String,
        slug: catData['slug'] as String,
        imageUrl: '',
        description: catData['description'] as String,
        sortOrder: catData['sortOrder'] as int,
        isActive: true,
      ));
    }

    return seededCategories;
  }

  Stream<List<CategoryModel>> getCategoriesStream() {
    return _firestore
        .collection(Collections.categories)
        .where('isActive', isEqualTo: true)
        .orderBy('sortOrder')
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => CategoryModel.fromMap(doc.data(), doc.id))
            .toList());
  }

  // -- Orders --
  Stream<List<OrderModel>> getAllOrdersStream() {
    return _firestore
        .collection(Collections.orders)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => OrderModel.fromMap(doc.data(), doc.id))
            .toList());
  }

  Future<List<OrderModel>> getAllOrders() async {
    final snapshot = await _firestore
        .collection(Collections.orders)
        .orderBy('createdAt', descending: true)
        .get();
    return snapshot.docs
        .map((doc) => OrderModel.fromMap(doc.data(), doc.id))
        .toList();
  }

  Future<List<OrderModel>> getOrdersByStatus(String status) async {
    final snapshot = await _firestore
        .collection(Collections.orders)
        .where('status', isEqualTo: status)
        .orderBy('createdAt', descending: true)
        .get();
    return snapshot.docs
        .map((doc) => OrderModel.fromMap(doc.data(), doc.id))
        .toList();
  }

  Future<List<OrderModel>> getRecentOrders({int limit = 5}) async {
    final snapshot = await _firestore
        .collection(Collections.orders)
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .get();
    return snapshot.docs
        .map((doc) => OrderModel.fromMap(doc.data(), doc.id))
        .toList();
  }

  Future<void> updateOrderStatus(String orderId, String status) async {
    await _firestore
        .collection(Collections.orders)
        .doc(orderId)
        .update({
      'status': status,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<OrderModel?> getOrderById(String orderId) async {
    final doc = await _firestore
        .collection(Collections.orders)
        .doc(orderId)
        .get();
    if (!doc.exists) return null;
    return OrderModel.fromMap(doc.data()!, doc.id);
  }

  // -- Search --
  Future<List<ProductModel>> searchProducts(String query) async {
    final searchTerm = query.toLowerCase().trim();
    if (searchTerm.isEmpty) return getAllProducts();

    final snapshot = await _firestore
        .collection(Collections.products)
        .get();

    return snapshot.docs
        .map((doc) => ProductModel.fromMap(doc.data(), doc.id))
        .where((product) =>
            product.name.toLowerCase().contains(searchTerm) ||
            product.description.toLowerCase().contains(searchTerm) ||
            product.categoryName.toLowerCase().contains(searchTerm))
        .toList();
  }

  Future<List<OrderModel>> searchOrders(String query) async {
    final searchTerm = query.toLowerCase().trim();
    if (searchTerm.isEmpty) return getAllOrders();

    final snapshot = await _firestore
        .collection(Collections.orders)
        .orderBy('createdAt', descending: true)
        .get();

    return snapshot.docs
        .map((doc) => OrderModel.fromMap(doc.data(), doc.id))
        .where((order) =>
            order.id.toLowerCase().contains(searchTerm) ||
            (order.userEmail ?? '').toLowerCase().contains(searchTerm) ||
            order.shippingAddress.name.toLowerCase().contains(searchTerm))
        .toList();
  }
}
