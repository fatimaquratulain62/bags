import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../viewmodels/profile_viewmodel.dart';
import '../../config/routes.dart';
import '../../utils/formatters.dart';

class OrderHistoryScreen extends StatefulWidget {
  const OrderHistoryScreen({super.key});

  @override
  State<OrderHistoryScreen> createState() => _OrderHistoryScreenState();
}

class _OrderHistoryScreenState extends State<OrderHistoryScreen> {
  @override
  void initState() {
    super.initState();
    final uid = context.read<AuthViewModel>().user?.uid;
    if (uid != null) {
      context.read<ProfileViewModel>().loadOrders(uid);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('MY ORDERS')),
      body: Consumer<ProfileViewModel>(
        builder: (context, profileVM, _) {
          if (profileVM.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (profileVM.orders.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.receipt_long_outlined,
                      size: 64, color: Theme.of(context).colorScheme.secondary),
                  const SizedBox(height: 16),
                  Text('No orders yet',
                      style: Theme.of(context).textTheme.titleMedium),
                ],
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: profileVM.orders.length,
            separatorBuilder: (_, __) => const Divider(height: 32),
            itemBuilder: (context, index) {
              final order = profileVM.orders[index];
              return InkWell(
                onTap: () => Navigator.pushNamed(
                  context,
                  AppRoutes.orderDetail,
                  arguments: order.id,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Order #${order.id.substring(0, 8).toUpperCase()}',
                              style: Theme.of(context).textTheme.titleMedium),
                          const SizedBox(height: 4),
                          Text(Formatters.date(order.createdAt),
                              style: Theme.of(context).textTheme.bodySmall),
                          const SizedBox(height: 4),
                          Text('${order.items.length} items • ${Formatters.currency(order.total)}',
                              style: Theme.of(context).textTheme.bodyMedium),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        border: Border.all(
                            color: Theme.of(context).dividerTheme.color ??
                                Colors.grey),
                      ),
                      child: Text(
                        Formatters.orderStatus(order.status),
                        style: const TextStyle(
                            fontSize: 11, letterSpacing: 0.5),
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
