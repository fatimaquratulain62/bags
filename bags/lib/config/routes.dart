import 'package:flutter/material.dart';
import '../views/splash_screen.dart';
import '../views/auth/login_screen.dart';
import '../views/auth/register_screen.dart';
import '../views/auth/forgot_password_screen.dart';
import '../views/shell/main_shell.dart';
import '../views/product/product_detail_screen.dart';
import '../views/checkout/checkout_screen.dart';
import '../views/checkout/order_confirmation_screen.dart';
import '../views/profile/order_history_screen.dart';
import '../views/profile/order_detail_screen.dart';
import '../views/profile/edit_profile_screen.dart';
import '../views/profile/settings_screen.dart';
import '../views/search/search_screen.dart';
import '../views/category/product_list_screen.dart';
// Admin imports
import '../views/admin/admin_shell.dart';
import '../views/admin/admin_add_product_screen.dart';
import '../views/admin/admin_edit_product_screen.dart';
import '../views/admin/admin_order_detail_screen.dart';
// Deliverer imports
import '../views/deliverer/deliverer_shell.dart';
import '../views/deliverer/delivery_detail_screen.dart';

class AppRoutes {
  static const String splash = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String forgotPassword = '/forgot-password';
  static const String main = '/main';
  static const String productDetail = '/product';
  static const String productList = '/product-list';
  static const String checkout = '/checkout';
  static const String orderConfirmation = '/order-confirmation';
  static const String orderHistory = '/orders';
  static const String orderDetail = '/order-detail';
  static const String editProfile = '/edit-profile';
  static const String settings = '/settings';
  static const String search = '/search';
  // Admin routes
  static const String adminMain = '/admin';
  static const String adminAddProduct = '/admin/product/add';
  static const String adminEditProduct = '/admin/product/edit';
  static const String adminOrderDetail = '/admin/order-detail';
  // Deliverer routes
  static const String delivererMain = '/deliverer';
  static const String delivererOrderDetail = '/deliverer/order-detail';

  static Route<dynamic> onGenerateRoute(RouteSettings routeSettings) {
    switch (routeSettings.name) {
      case splash:
        return _buildRoute(const SplashScreen(), routeSettings);
      case login:
        return _buildRoute(const LoginScreen(), routeSettings);
      case register:
        return _buildRoute(const RegisterScreen(), routeSettings);
      case forgotPassword:
        return _buildRoute(const ForgotPasswordScreen(), routeSettings);
      case main:
        return _buildRoute(const MainShell(), routeSettings);
      case productDetail:
        final productId = routeSettings.arguments as String;
        return _buildRoute(ProductDetailScreen(productId: productId), routeSettings);
      case productList:
        final args = routeSettings.arguments as Map<String, dynamic>;
        return _buildRoute(
          ProductListScreen(
            categoryId: args['categoryId'] as String,
            categoryName: args['categoryName'] as String,
          ),
          routeSettings,
        );
      case checkout:
        return _buildRoute(const CheckoutScreen(), routeSettings);
      case orderConfirmation:
        final orderId = routeSettings.arguments as String;
        return _buildRoute(OrderConfirmationScreen(orderId: orderId), routeSettings);
      case orderHistory:
        return _buildRoute(const OrderHistoryScreen(), routeSettings);
      case orderDetail:
        final orderId = routeSettings.arguments as String;
        return _buildRoute(OrderDetailScreen(orderId: orderId), routeSettings);
      case editProfile:
        return _buildRoute(const EditProfileScreen(), routeSettings);
      case settings:
        return _buildRoute(const SettingsScreen(), routeSettings);
      case search:
        return _buildRoute(const SearchScreen(), routeSettings);
      // Admin routes
      case adminMain:
        return _buildRoute(const AdminShell(), routeSettings);
      case adminAddProduct:
        return _buildRoute(const AdminAddProductScreen(), routeSettings);
      case adminEditProduct:
        final productId = routeSettings.arguments as String;
        return _buildRoute(AdminEditProductScreen(productId: productId), routeSettings);
      case adminOrderDetail:
        final orderId = routeSettings.arguments as String;
        return _buildRoute(AdminOrderDetailScreen(orderId: orderId), routeSettings);
      // Deliverer routes
      case delivererMain:
        return _buildRoute(const DelivererShell(), routeSettings);
      case delivererOrderDetail:
        final orderId = routeSettings.arguments as String;
        return _buildRoute(DeliveryDetailScreen(orderId: orderId), routeSettings);
      default:
        return _buildRoute(const SplashScreen(), routeSettings);
    }
  }

  static PageRouteBuilder _buildRoute(Widget page, RouteSettings settings) {
    return PageRouteBuilder(
      settings: settings,
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        return FadeTransition(opacity: animation, child: child);
      },
      transitionDuration: const Duration(milliseconds: 200),
    );
  }
}
