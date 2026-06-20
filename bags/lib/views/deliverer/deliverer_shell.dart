import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../viewmodels/deliverer_viewmodel.dart';
import 'deliverer_dashboard_screen.dart';
import 'delivery_orders_screen.dart';
import '../profile/profile_screen.dart';

/// Main navigation shell for the deliverer panel
/// Uses IndexedStack pattern for maintaining state across tabs
/// Zara-inspired minimal design with black/white theme
class DelivererShell extends StatefulWidget {
  const DelivererShell({super.key});

  @override
  State<DelivererShell> createState() => _DelivererShellState();
}

class _DelivererShellState extends State<DelivererShell> {
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    // Initialize deliverer viewmodel with current user ID
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authVM = context.read<AuthViewModel>();
      if (authVM.user != null) {
        context.read<DelivererViewModel>().initialize(authVM.user!.uid);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: const [
          DelivererDashboardScreen(),
          DeliveryOrdersScreen(filterStatus: 'pending_pickup'),
          DeliveryOrdersScreen(filterStatus: 'in_transit'),
          DeliveryOrdersScreen(filterStatus: 'completed'),
          ProfileScreen(),
        ],
      ),
      bottomNavigationBar: _buildBottomNavigationBar(context),
    );
  }

  Widget _buildBottomNavigationBar(BuildContext context) {
    return Consumer<DelivererViewModel>(
      builder: (context, delivererVM, _) {
        final stats = delivererVM.stats;

        return BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) => setState(() => _currentIndex = index),
          type: BottomNavigationBarType.fixed,
          items: [
            const BottomNavigationBarItem(
              icon: Icon(Icons.dashboard_outlined),
              activeIcon: Icon(Icons.dashboard),
              label: 'DASHBOARD',
            ),
            BottomNavigationBarItem(
              icon: Badge(
                isLabelVisible: stats.pendingPickup > 0,
                label: Text('${stats.pendingPickup}'),
                child: const Icon(Icons.inventory_2_outlined),
              ),
              activeIcon: Badge(
                isLabelVisible: stats.pendingPickup > 0,
                label: Text('${stats.pendingPickup}'),
                child: const Icon(Icons.inventory_2),
              ),
              label: 'PENDING',
            ),
            BottomNavigationBarItem(
              icon: Badge(
                isLabelVisible: stats.inTransit > 0,
                label: Text('${stats.inTransit}'),
                child: const Icon(Icons.local_shipping_outlined),
              ),
              activeIcon: Badge(
                isLabelVisible: stats.inTransit > 0,
                label: Text('${stats.inTransit}'),
                child: const Icon(Icons.local_shipping),
              ),
              label: 'ACTIVE',
            ),
            BottomNavigationBarItem(
              icon: Badge(
                isLabelVisible: stats.completedToday > 0,
                label: Text('${stats.completedToday}'),
                child: const Icon(Icons.check_circle_outline),
              ),
              activeIcon: Badge(
                isLabelVisible: stats.completedToday > 0,
                label: Text('${stats.completedToday}'),
                child: const Icon(Icons.check_circle),
              ),
              label: 'COMPLETED',
            ),
            const BottomNavigationBarItem(
              icon: Icon(Icons.person_outline),
              activeIcon: Icon(Icons.person),
              label: 'PROFILE',
            ),
          ],
        );
      },
    );
  }
}
