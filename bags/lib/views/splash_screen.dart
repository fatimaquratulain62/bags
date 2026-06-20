import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../config/routes.dart';
import '../config/constants.dart';
import '../models/user_model.dart';
import '../viewmodels/cart_viewmodel.dart';
import '../viewmodels/wishlist_viewmodel.dart';
import '../viewmodels/deliverer_viewmodel.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeIn),
    );
    _controller.forward();
    _navigate();
  }

  Future<void> _navigate() async {
    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;

    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      // Initialize cart and wishlist with user ID
      if (mounted) {
        context.read<CartViewModel>().updateUserId(user.uid);
        context.read<WishlistViewModel>().updateUserId(user.uid);
      }
      // Check user role from Firestore
      final route = await _getRouteBasedOnRole(user.uid);
      if (!mounted) return;
      // Initialize deliverer VM if deliverer role
      if (route == AppRoutes.delivererMain) {
        context.read<DelivererViewModel>().initialize(user.uid);
      }
      Navigator.of(context).pushReplacementNamed(route);
    } else {
      Navigator.of(context).pushReplacementNamed(AppRoutes.login);
    }
  }

  Future<String> _getRouteBasedOnRole(String userId) async {
    try {
      final doc = await FirebaseFirestore.instance
          .collection(Collections.users)
          .doc(userId)
          .get();

      if (!doc.exists) {
        // User document doesn't exist, create with customer role
        await _createUserDocument(userId);
        return AppRoutes.main;
      }

      final userData = doc.data()!;
      final role = UserModel.parseRole(userData['role']);

      switch (role) {
        case UserRole.admin:
          return AppRoutes.adminMain;
        case UserRole.deliverer:
          return AppRoutes.delivererMain;
        case UserRole.customer:
          return AppRoutes.main;
      }
    } catch (e) {
      // If there's an error, default to customer route
      debugPrint('Error checking user role: $e');
      return AppRoutes.main;
    }
  }

  Future<void> _createUserDocument(String userId) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    await FirebaseFirestore.instance
        .collection(Collections.users)
        .doc(userId)
        .set({
      'email': user.email ?? '',
      'displayName': user.displayName ?? '',
      'photoUrl': user.photoURL,
      'role': 'customer',
      'addresses': [],
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.shopping_bag_outlined,
                size: 80,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(height: 24),
              Text(
                'BAGS',
                style: GoogleFonts.cormorantGaramond(
                  fontSize: 42,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 8,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'LUXURY REDEFINED',
                style: GoogleFonts.inter(
                  fontSize: 11,
                  fontWeight: FontWeight.w400,
                  letterSpacing: 4,
                  color: Theme.of(context).colorScheme.secondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
