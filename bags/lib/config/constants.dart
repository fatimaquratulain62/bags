// Firestore collection and document name constants
class Collections {
  static const String categories = 'categories';
  static const String products = 'products';
  static const String users = 'users';
  static const String orders = 'orders';
  static const String cart = 'cart';
  static const String wishlist = 'wishlist';
  static const String reviews = 'reviews';
}

// Product tags for filtering sections
class ProductTags {
  static const String newArrival = 'new-arrival';
  static const String bestSeller = 'best-seller';
  static const String trending = 'trending';
}

// Asset paths
class Assets {
  static const String imagesPath = 'assets/images';
  static const String placeholder = 'assets/images/placeholder.png';
}

// App-wide constants
class AppConstants {
  static const String appName = 'BAGS';
  static const int productsPerPage = 10;
  static const double shippingCost = 9.99;
  static const double freeShippingThreshold = 100.0;
  static const Duration searchDebounce = Duration(milliseconds: 300);
}
