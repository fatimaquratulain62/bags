import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'firebase_options.dart';
import 'app.dart';

// Services
import 'services/auth_service.dart';
import 'services/firestore_service.dart';
import 'services/admin_service.dart';
import 'services/cart_service.dart';
import 'services/order_service.dart';
import 'services/deliverer_service.dart';
import 'services/search_service.dart';
import 'services/wishlist_service.dart';

// ViewModels
import 'viewmodels/theme_viewmodel.dart';
import 'viewmodels/auth_viewmodel.dart';
import 'viewmodels/home_viewmodel.dart';
import 'viewmodels/admin_viewmodel.dart';
import 'viewmodels/cart_viewmodel.dart';
import 'viewmodels/wishlist_viewmodel.dart';
import 'viewmodels/product_detail_viewmodel.dart';
import 'viewmodels/product_list_viewmodel.dart';
import 'viewmodels/checkout_viewmodel.dart';
import 'viewmodels/profile_viewmodel.dart';
import 'viewmodels/deliverer_viewmodel.dart';
import 'viewmodels/search_viewmodel.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  final prefs = await SharedPreferences.getInstance();

  // Create service instances
  final authService = AuthService();
  final firestoreService = FirestoreService();
  final adminService = AdminService();
  final cartService = CartService();
  final orderService = OrderService();
  final delivererService = DelivererService();
  final searchService = SearchService();
  final wishlistService = WishlistService();

  runApp(
    MultiProvider(
      providers: [
        // Theme
        ChangeNotifierProvider(create: (_) => ThemeViewModel(prefs)),

        // Auth
        ChangeNotifierProvider(create: (_) => AuthViewModel(authService)),

        // Home / Browsing
        ChangeNotifierProvider(create: (_) => HomeViewModel(firestoreService)),
        ChangeNotifierProvider(
            create: (_) => ProductListViewModel(firestoreService)),
        ChangeNotifierProvider(
            create: (_) => ProductDetailViewModel(firestoreService)),
        ChangeNotifierProvider(create: (_) => SearchViewModel(searchService)),

        // Cart & Checkout
        ChangeNotifierProvider(create: (_) => CartViewModel(cartService)),
        ChangeNotifierProvider(
            create: (_) => CheckoutViewModel(orderService)),

        // Wishlist
        ChangeNotifierProvider(
            create: (_) => WishlistViewModel(wishlistService)),

        // Profile
        ChangeNotifierProvider(create: (_) => ProfileViewModel(orderService)),

        // Admin
        ChangeNotifierProvider(create: (_) => AdminViewModel(adminService)),

        // Deliverer
        ChangeNotifierProvider(
            create: (_) => DelivererViewModel(delivererService)),
      ],
      child: const BagsApp(),
    ),
  );
}
