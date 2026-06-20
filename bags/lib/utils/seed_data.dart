import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/auth_service.dart';

/// One-time seed script to populate Firestore with sample data.
/// Call [SeedData.run()] from a temporary button or debug menu.
class SeedData {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  static Future<void> run() async {
    // Seed test users first (needed for orders)
    await _seedUsers();

    // Seed categories and products
    await _seedCategories();
    await _seedProducts();

    // Seed sample orders
    await _seedOrders();
  }

  static Future<void> _seedUsers() async {
    try {
      final authService = AuthService();
      await authService.seedTestUsers();
    } catch (e) {
      // Users may already exist, that's fine
      print('Users may already exist: $e');
    }
  }

  static Future<void> _seedCategories() async {
    final batch = _firestore.batch();
    final categories = [
      {
        'name': 'Tote Bags',
        'slug': 'tote-bags',
        'imageUrl':
            'https://images.unsplash.com/photo-1594223274512-ad4803739b7c?w=600',
        'description': 'Spacious and elegant tote bags for everyday use',
        'sortOrder': 1,
        'isActive': true,
        'createdAt': FieldValue.serverTimestamp(),
      },
      {
        'name': 'Crossbody Bags',
        'slug': 'crossbody-bags',
        'imageUrl':
            'https://images.unsplash.com/photo-1548036328-c9fa89d128fa?w=600',
        'description': 'Hands-free style with our crossbody collection',
        'sortOrder': 2,
        'isActive': true,
        'createdAt': FieldValue.serverTimestamp(),
      },
      {
        'name': 'Clutches',
        'slug': 'clutches',
        'imageUrl':
            'https://images.unsplash.com/photo-1566150905458-1bf1fc113f0d?w=600',
        'description': 'Elegant clutches for evening occasions',
        'sortOrder': 3,
        'isActive': true,
        'createdAt': FieldValue.serverTimestamp(),
      },
      {
        'name': 'Backpacks',
        'slug': 'backpacks',
        'imageUrl':
            'https://images.unsplash.com/photo-1553062407-98eeb64c6a62?w=600',
        'description': 'Stylish backpacks blending fashion with function',
        'sortOrder': 4,
        'isActive': true,
        'createdAt': FieldValue.serverTimestamp(),
      },
      {
        'name': 'Shoulder Bags',
        'slug': 'shoulder-bags',
        'imageUrl':
            'https://images.unsplash.com/photo-1590874103328-eac38a683ce7?w=600',
        'description': 'Classic shoulder bags for timeless style',
        'sortOrder': 5,
        'isActive': true,
        'createdAt': FieldValue.serverTimestamp(),
      },
    ];

    for (final cat in categories) {
      final ref = _firestore.collection('categories').doc();
      batch.set(ref, cat);
    }
    await batch.commit();
  }

  static Future<void> _seedProducts() async {
    // Get category IDs
    final catSnap = await _firestore
        .collection('categories')
        .orderBy('sortOrder')
        .get();
    if (catSnap.docs.isEmpty) return;

    final catIds = catSnap.docs.map((d) => d.id).toList();
    final catNames = catSnap.docs.map((d) => d['name'] as String).toList();

    final colors = [
      {'name': 'Black', 'hex': '#000000'},
      {'name': 'Brown', 'hex': '#8B4513'},
      {'name': 'Tan', 'hex': '#D2B48C'},
      {'name': 'Navy', 'hex': '#000080'},
      {'name': 'Burgundy', 'hex': '#800020'},
      {'name': 'White', 'hex': '#FFFFFF'},
    ];

    final sizes = ['S', 'M', 'L', 'XL'];

    final products = <Map<String, dynamic>>[
      // Tote Bags
      _product(
        'Classic Leather Tote',
        'Crafted from premium full-grain leather, this timeless tote features a spacious interior with multiple pockets. Perfect for work or weekend errands.',
        189.99, null, catIds[0], catNames[0],
        [
          'https://images.unsplash.com/photo-1594223274512-ad4803739b7c?w=800',
          'https://images.unsplash.com/photo-1584917865442-de89df76afd3?w=800',
        ],
        sizes, [colors[0], colors[1], colors[2]],
        25, 4.5, 23,
        ['new-arrival', 'best-seller'], true,
      ),
      _product(
        'Canvas Everyday Tote',
        'A durable canvas tote with leather handles. Lightweight yet sturdy, ideal for daily essentials.',
        79.99, 59.99, catIds[0], catNames[0],
        [
          'https://images.unsplash.com/photo-1591561954557-26941169b49e?w=800',
          'https://images.unsplash.com/photo-1612902456551-404b5b8e5c02?w=800',
        ],
        sizes, [colors[2], colors[5], colors[3]],
        40, 4.2, 18,
        ['trending'], false,
      ),
      _product(
        'Structured Work Tote',
        'A polished structured tote designed for the modern professional. Features laptop sleeve and secure zip top.',
        229.99, null, catIds[0], catNames[0],
        [
          'https://images.unsplash.com/photo-1590874103328-eac38a683ce7?w=800',
        ],
        sizes, [colors[0], colors[3]],
        15, 4.7, 31,
        ['best-seller'], true,
      ),
      _product(
        'Woven Straw Tote',
        'Handwoven straw tote perfect for beach days and summer outings. Lined interior keeps belongings secure.',
        65.99, null, catIds[0], catNames[0],
        [
          'https://images.unsplash.com/photo-1566150905458-1bf1fc113f0d?w=800',
        ],
        ['M', 'L'], [colors[2], colors[5]],
        30, 4.0, 12,
        ['new-arrival', 'trending'], false,
      ),

      // Crossbody Bags
      _product(
        'Mini Crossbody',
        'Compact yet surprisingly spacious. This mini crossbody features an adjustable strap and magnetic closure.',
        129.99, null, catIds[1], catNames[1],
        [
          'https://images.unsplash.com/photo-1548036328-c9fa89d128fa?w=800',
          'https://images.unsplash.com/photo-1575032617751-6ddec2089882?w=800',
        ],
        ['S', 'M'], [colors[0], colors[1], colors[4]],
        35, 4.6, 27,
        ['best-seller', 'trending'], true,
      ),
      _product(
        'Chain Strap Crossbody',
        'Elegant crossbody with a gold chain strap. Transforms from day to night effortlessly.',
        159.99, 119.99, catIds[1], catNames[1],
        [
          'https://images.unsplash.com/photo-1584917865442-de89df76afd3?w=800',
        ],
        ['S', 'M'], [colors[0], colors[4], colors[5]],
        20, 4.4, 19,
        ['new-arrival'], false,
      ),
      _product(
        'Saddle Crossbody',
        'Western-inspired saddle bag with artisan stitching. A statement piece for any outfit.',
        145.99, null, catIds[1], catNames[1],
        [
          'https://images.unsplash.com/photo-1590874103328-eac38a683ce7?w=800',
        ],
        ['M'], [colors[1], colors[2]],
        18, 4.3, 14,
        ['trending'], false,
      ),

      // Clutches
      _product(
        'Envelope Clutch',
        'Sleek envelope clutch in smooth leather. Features a hidden magnetic snap and interior card slots.',
        89.99, null, catIds[2], catNames[2],
        [
          'https://images.unsplash.com/photo-1566150905458-1bf1fc113f0d?w=800',
        ],
        ['S'], [colors[0], colors[4], colors[5]],
        45, 4.1, 16,
        ['new-arrival'], false,
      ),
      _product(
        'Beaded Evening Clutch',
        'Hand-embellished beaded clutch for special occasions. Comes with a detachable chain strap.',
        199.99, 149.99, catIds[2], catNames[2],
        [
          'https://images.unsplash.com/photo-1584917865442-de89df76afd3?w=800',
        ],
        ['S'], [colors[0], colors[5]],
        10, 4.8, 9,
        ['best-seller'], true,
      ),
      _product(
        'Foldover Clutch',
        'Versatile foldover clutch that can be carried as a flat pouch or folded for a compact look.',
        75.99, null, catIds[2], catNames[2],
        [
          'https://images.unsplash.com/photo-1575032617751-6ddec2089882?w=800',
        ],
        ['S', 'M'], [colors[1], colors[2], colors[3]],
        22, 4.0, 11,
        ['trending'], false,
      ),

      // Backpacks
      _product(
        'Leather City Backpack',
        'A refined leather backpack designed for urban commuters. Padded laptop compartment and an anti-theft back pocket.',
        249.99, null, catIds[3], catNames[3],
        [
          'https://images.unsplash.com/photo-1553062407-98eeb64c6a62?w=800',
          'https://images.unsplash.com/photo-1581605405669-fcdf81165b7e?w=800',
        ],
        ['M', 'L'], [colors[0], colors[1]],
        20, 4.7, 34,
        ['best-seller', 'new-arrival'], true,
      ),
      _product(
        'Nylon Travel Backpack',
        'Lightweight nylon backpack with water-resistant coating. Multiple compartments keep you organized on the go.',
        119.99, 89.99, catIds[3], catNames[3],
        [
          'https://images.unsplash.com/photo-1581605405669-fcdf81165b7e?w=800',
        ],
        sizes, [colors[0], colors[3]],
        50, 4.3, 22,
        ['trending'], false,
      ),
      _product(
        'Mini Fashion Backpack',
        'Compact fashion backpack with quilted design. Perfect for outings when you want style and convenience.',
        99.99, null, catIds[3], catNames[3],
        [
          'https://images.unsplash.com/photo-1553062407-98eeb64c6a62?w=800',
        ],
        ['S', 'M'], [colors[0], colors[4], colors[5]],
        28, 4.5, 17,
        ['new-arrival'], false,
      ),

      // Shoulder Bags
      _product(
        'Classic Shoulder Bag',
        'An iconic shoulder bag in buttery soft leather. The gold hardware and chain accent add a touch of luxury.',
        279.99, null, catIds[4], catNames[4],
        [
          'https://images.unsplash.com/photo-1590874103328-eac38a683ce7?w=800',
          'https://images.unsplash.com/photo-1594223274512-ad4803739b7c?w=800',
        ],
        ['M', 'L'], [colors[0], colors[1], colors[4]],
        12, 4.9, 41,
        ['best-seller'], true,
      ),
      _product(
        'Hobo Shoulder Bag',
        'Relaxed hobo silhouette in pebbled leather. Slouchy design with a secure zip top.',
        169.99, 129.99, catIds[4], catNames[4],
        [
          'https://images.unsplash.com/photo-1584917865442-de89df76afd3?w=800',
        ],
        ['M', 'L'], [colors[1], colors[2]],
        25, 4.2, 15,
        ['trending', 'new-arrival'], false,
      ),
      _product(
        'Bucket Shoulder Bag',
        'Trendy bucket bag with a drawstring closure. Spacious interior with a removable pouch.',
        139.99, null, catIds[4], catNames[4],
        [
          'https://images.unsplash.com/photo-1575032617751-6ddec2089882?w=800',
        ],
        ['S', 'M', 'L'], [colors[0], colors[2], colors[3]],
        32, 4.4, 20,
        ['new-arrival'], false,
      ),
    ];

    // Write in batches of 10 (Firestore limit is 500)
    final batch = _firestore.batch();
    for (final product in products) {
      final ref = _firestore.collection('products').doc();
      batch.set(ref, product);
    }
    await batch.commit();
  }

  static Future<void> _seedOrders() async {
    // Get customer user ID
    final usersSnap = await _firestore
        .collection('users')
        .where('email', isEqualTo: 'customer@bags.com')
        .limit(1)
        .get();

    if (usersSnap.docs.isEmpty) {
      print('Customer user not found, skipping order seeding');
      return;
    }

    final customerUserId = usersSnap.docs.first.id;
    final customerEmail = 'customer@bags.com';
    final customerName = 'Test Customer';

    // Get deliverer user ID
    final delivererSnap = await _firestore
        .collection('users')
        .where('email', isEqualTo: 'deliverer@bags.com')
        .limit(1)
        .get();

    final delivererUserId = delivererSnap.docs.isNotEmpty ? delivererSnap.docs.first.id : null;

    // Get some products
    final productsSnap = await _firestore
        .collection('products')
        .limit(5)
        .get();

    if (productsSnap.docs.isEmpty) {
      print('No products found, skipping order seeding');
      return;
    }

    final products = productsSnap.docs;
    final now = Timestamp.now();
    final yesterday = Timestamp.fromDate(
      DateTime.now().subtract(const Duration(days: 1))
    );
    final threeDaysAgo = Timestamp.fromDate(
      DateTime.now().subtract(const Duration(days: 3))
    );

    final sampleOrders = <Map<String, dynamic>?>[
      // Pending order (new order)
      _order(
        customerUserId,
        customerEmail,
        customerName,
        [
          {
            'productId': products[0].id,
            'productName': products[0]['name'],
            'productImageUrl': (products[0]['imageUrls'] as List).first,
            'price': products[0]['price'],
            'selectedSize': 'M',
            'selectedColor': 'Black',
            'quantity': 1,
          }
        ],
        'pending',
        now,
        null,
        null,
      ),

      // Processing order (ready to be assigned to deliverer)
      _order(
        customerUserId,
        customerEmail,
        customerName,
        [
          {
            'productId': products[1].id,
            'productName': products[1]['name'],
            'productImageUrl': (products[1]['imageUrls'] as List).first,
            'price': products[1]['price'],
            'selectedSize': 'L',
            'selectedColor': 'Brown',
            'quantity': 2,
          }
        ],
        'processing',
        yesterday,
        null,
        null,
      ),

      // Shipped order (available for deliverer to accept)
      _order(
        customerUserId,
        customerEmail,
        customerName,
        [
          {
            'productId': products[2].id,
            'productName': products[2]['name'],
            'productImageUrl': (products[2]['imageUrls'] as List).first,
            'price': products[2]['price'],
            'selectedSize': 'S',
            'selectedColor': 'Navy',
            'quantity': 1,
          },
          {
            'productId': products[3].id,
            'productName': products[3]['name'],
            'productImageUrl': (products[3]['imageUrls'] as List).first,
            'price': products[3]['price'],
            'selectedSize': 'M',
            'selectedColor': 'Black',
            'quantity': 1,
          }
        ],
        'shipped',
        yesterday,
        null,
        null,
      ),

      // Order assigned to deliverer (pending pickup)
      if (delivererUserId != null)
        _order(
          customerUserId,
          customerEmail,
          customerName,
          [
            {
              'productId': products[4].id,
              'productName': products[4]['name'],
              'productImageUrl': (products[4]['imageUrls'] as List).first,
              'price': products[4]['price'],
              'selectedSize': 'M',
              'selectedColor': 'Burgundy',
              'quantity': 1,
            }
          ],
          'pending_pickup',
          threeDaysAgo,
          delivererUserId,
          'Test Deliverer',
        ),

      // Order in transit
      if (delivererUserId != null)
        _order(
          customerUserId,
          customerEmail,
          customerName,
          [
            {
              'productId': products[0].id,
              'productName': products[0]['name'],
              'productImageUrl': (products[0]['imageUrls'] as List).first,
              'price': products[0]['price'],
              'selectedSize': 'L',
              'selectedColor': 'Black',
              'quantity': 3,
            }
          ],
          'in_transit',
          threeDaysAgo,
          delivererUserId,
          'Test Deliverer',
        ),

      // Delivered order
      if (delivererUserId != null)
        _order(
          customerUserId,
          customerEmail,
          customerName,
          [
            {
              'productId': products[1].id,
              'productName': products[1]['name'],
              'productImageUrl': (products[1]['imageUrls'] as List).first,
              'price': products[1]['price'],
              'selectedSize': 'M',
              'selectedColor': 'Tan',
              'quantity': 1,
            }
          ],
          'delivered',
          Timestamp.fromDate(
            DateTime.now().subtract(const Duration(days: 7))
          ),
          delivererUserId,
          'Test Deliverer',
        ),
    ];

    // Create orders
    final batch = _firestore.batch();
    for (final order in sampleOrders.whereType<Map<String, dynamic>>()) {
      final ref = _firestore.collection('orders').doc();
      batch.set(ref, order);
    }
    await batch.commit();

    print('Successfully seeded ${sampleOrders.whereType<Map<String, dynamic>>().length} sample orders');
  }

  static Map<String, dynamic> _order(
    String userId,
    String userEmail,
    String userName,
    List<Map<String, dynamic>> items,
    String status,
    Timestamp createdAt,
    String? delivererId,
    String? delivererName,
  ) {
    final subtotal = items.fold<double>(
      0.0,
      (sum, item) => sum + (item['price'] as double) * (item['quantity'] as int),
    );
    const shippingCost = 9.99;
    final total = subtotal + shippingCost;

    final order = {
      'userId': userId,
      'userEmail': userEmail,
      'userName': userName,
      'items': items,
      'subtotal': subtotal,
      'shippingCost': shippingCost,
      'total': total,
      'shippingAddress': {
        'name': userName,
        'street': '123 Main Street',
        'city': 'New York',
        'state': 'NY',
        'zipCode': '10001',
        'country': 'USA',
        'phone': '+1 (555) 123-4567',
      },
      'status': status,
      'createdAt': createdAt,
      'updatedAt': createdAt,
    };

    if (delivererId != null) {
      order['delivererId'] = delivererId;
      if (delivererName != null) {
        order['delivererName'] = delivererName;
      }
      order['assignedAt'] = createdAt;
    }

    if (status == 'in_transit') {
      order['pickedUpAt'] = createdAt;
    }

    if (status == 'delivered') {
      order['deliveredAt'] = Timestamp.now();
      order['deliveryNotes'] = 'Delivered successfully. Package left at front door.';
    }

    return order;
  }

  static Map<String, dynamic> _product(
    String name,
    String description,
    double price,
    double? salePrice,
    String categoryId,
    String categoryName,
    List<String> imageUrls,
    List<String> sizes,
    List<Map<String, String>> colors,
    int stock,
    double averageRating,
    int reviewCount,
    List<String> tags,
    bool isFeatured,
  ) {
    // Generate search keywords from name and category
    final keywords = <String>{};
    for (final word in name.toLowerCase().split(' ')) {
      if (word.length > 2) keywords.add(word);
    }
    for (final word in categoryName.toLowerCase().split(' ')) {
      if (word.length > 2) keywords.add(word);
    }
    for (final color in colors) {
      keywords.add(color['name']!.toLowerCase());
    }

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
      'searchKeywords': keywords.toList(),
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }
}
