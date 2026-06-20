import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../viewmodels/deliverer_viewmodel.dart';
import '../../models/order_model.dart';
import '../../widgets/common/loading_indicator.dart';
import '../../widgets/common/error_widget.dart' as app_error;
import '../../widgets/common/empty_state_widget.dart';
import 'delivery_detail_screen.dart';

/// Screen displaying orders assigned to this deliverer or available for pickup
/// Filters by status: pending_pickup, in_transit, delivered (completed)
class DeliveryOrdersScreen extends StatefulWidget {
  final String filterStatus;

  const DeliveryOrdersScreen({
    super.key,
    required this.filterStatus,
  });

  @override
  State<DeliveryOrdersScreen> createState() => _DeliveryOrdersScreenState();
}

class _DeliveryOrdersScreenState extends State<DeliveryOrdersScreen> {
  String get _title {
    switch (widget.filterStatus) {
      case 'pending_pickup':
        return 'PENDING PICKUP';
      case 'in_transit':
        return 'IN TRANSIT';
      case 'completed':
        return 'COMPLETED';
      default:
        return 'ORDERS';
    }
  }

  IconData get _emptyIcon {
    switch (widget.filterStatus) {
      case 'pending_pickup':
        return Icons.inventory_2_outlined;
      case 'in_transit':
        return Icons.local_shipping_outlined;
      case 'completed':
        return Icons.check_circle_outline;
      default:
        return Icons.inbox_outlined;
    }
  }

  String get _emptyTitle {
    switch (widget.filterStatus) {
      case 'pending_pickup':
        return 'No Pending Pickups';
      case 'in_transit':
        return 'No Active Deliveries';
      case 'completed':
        return 'No Completed Deliveries';
      default:
        return 'No Orders';
    }
  }

  String get _emptySubtitle {
    switch (widget.filterStatus) {
      case 'pending_pickup':
        return 'Accept new orders from the dashboard';
      case 'in_transit':
        return 'Pick up pending orders to start delivering';
      case 'completed':
        return 'Completed deliveries will appear here';
      default:
        return 'No orders to display';
    }
  }

  List<OrderModel> _getFilteredOrders(DelivererViewModel delivererVM) {
    switch (widget.filterStatus) {
      case 'pending_pickup':
        return delivererVM.pendingPickupOrders;
      case 'in_transit':
        return delivererVM.inTransitOrders;
      case 'completed':
        return delivererVM.completedDeliveries;
      default:
        return delivererVM.assignedOrders;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_title),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              context.read<DelivererViewModel>().refresh();
            },
          ),
        ],
      ),
      body: Consumer<DelivererViewModel>(
        builder: (context, delivererVM, _) {
          if (delivererVM.isLoading && delivererVM.assignedOrders.isEmpty) {
            return const LoadingIndicator();
          }

          if (delivererVM.errorMessage != null) {
            return app_error.AppErrorWidget(
              message: delivererVM.errorMessage!,
              onRetry: () => delivererVM.refresh(),
            );
          }

          final orders = _getFilteredOrders(delivererVM);

          if (orders.isEmpty) {
            return EmptyStateWidget(
              icon: _emptyIcon,
              title: _emptyTitle,
              subtitle: _emptySubtitle,
            );
          }

          return RefreshIndicator(
            onRefresh: () => delivererVM.refresh(),
            color: Theme.of(context).colorScheme.primary,
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: orders.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final order = orders[index];
                return _OrderCard(
                  order: order,
                  onTap: () => _navigateToDetail(context, order.id),
                );
              },
            ),
          );
        },
      ),
    );
  }

  void _navigateToDetail(BuildContext context, String orderId) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DeliveryDetailScreen(orderId: orderId),
      ),
    );
  }
}

/// Order card widget showing customer info, address preview, and order summary
class _OrderCard extends StatelessWidget {
  final OrderModel order;
  final VoidCallback onTap;

  const _OrderCard({
    required this.order,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          border: Border.all(
            color: Theme.of(context).dividerColor,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with order ID and status
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Order #${order.id.substring(0, 8).toUpperCase()}',
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.5,
                  ),
                ),
                _buildStatusBadge(context, order.status),
              ],
            ),
            const SizedBox(height: 16),

            // Customer info
            _buildInfoRow(
              context,
              icon: Icons.person_outline,
              text: order.shippingAddress.name,
            ),
            const SizedBox(height: 8),

            // Phone
            _buildInfoRow(
              context,
              icon: Icons.phone_outlined,
              text: order.shippingAddress.phone,
            ),
            const SizedBox(height: 8),

            // Address preview
            _buildInfoRow(
              context,
              icon: Icons.location_on_outlined,
              text:
                  '${order.shippingAddress.street}, ${order.shippingAddress.city}, ${order.shippingAddress.state} ${order.shippingAddress.zipCode}',
              maxLines: 2,
            ),

            const SizedBox(height: 16),
            const Divider(height: 1),
            const SizedBox(height: 16),

            // Order summary
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${order.items.length} item${order.items.length > 1 ? 's' : ''}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _getItemsPreview(order),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Theme.of(context).colorScheme.secondary,
                          ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '\$${order.total.toStringAsFixed(2)}',
                      style: GoogleFonts.inter(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Total',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ],
            ),

            // Action buttons based on status
            if (order.status == 'pending_pickup' ||
                order.status == 'in_transit') ...[
              const SizedBox(height: 16),
              _buildActionButtons(context, order),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(
    BuildContext context, {
    required IconData icon,
    required String text,
    int maxLines = 1,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          size: 16,
          color: Theme.of(context).colorScheme.secondary,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: Theme.of(context).textTheme.bodyMedium,
            overflow: TextOverflow.ellipsis,
            maxLines: maxLines,
          ),
        ),
      ],
    );
  }

  Widget _buildStatusBadge(BuildContext context, String status) {
    Color backgroundColor;
    Color textColor;
    String label;

    switch (status) {
      case 'pending_pickup':
        backgroundColor = Colors.orange.withValues(alpha: 0.1);
        textColor = Colors.orange;
        label = 'PENDING PICKUP';
        break;
      case 'in_transit':
        backgroundColor = Colors.blue.withValues(alpha: 0.1);
        textColor = Colors.blue;
        label = 'IN TRANSIT';
        break;
      case 'delivered':
        backgroundColor = Colors.green.withValues(alpha: 0.1);
        textColor = Colors.green;
        label = 'DELIVERED';
        break;
      default:
        backgroundColor = Colors.grey.withValues(alpha: 0.1);
        textColor = Colors.grey;
        label = status.toUpperCase().replaceAll('_', ' ');
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor,
      ),
      child: Text(
        label,
        style: GoogleFonts.inter(
          fontSize: 9,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.5,
          color: textColor,
        ),
      ),
    );
  }

  String _getItemsPreview(OrderModel order) {
    if (order.items.isEmpty) return '';
    final firstItem = order.items.first;
    final name = firstItem['productName'] ?? 'Item';
    if (order.items.length == 1) return name;
    return '$name +${order.items.length - 1} more';
  }

  Widget _buildActionButtons(BuildContext context, OrderModel order) {
    return Consumer<DelivererViewModel>(
      builder: (context, delivererVM, _) {
        if (order.status == 'pending_pickup') {
          return SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: delivererVM.isLoading
                  ? null
                  : () async {
                      final success =
                          await delivererVM.markInTransit(order.id);
                      if (context.mounted && success) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Order marked as in transit'),
                          ),
                        );
                      }
                    },
              icon: const Icon(Icons.local_shipping_outlined, size: 18),
              label: const Text('START DELIVERY'),
            ),
          );
        } else if (order.status == 'in_transit') {
          return SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: delivererVM.isLoading
                  ? null
                  : () async {
                      final success =
                          await delivererVM.markDelivered(order.id);
                      if (context.mounted && success) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Order marked as delivered'),
                          ),
                        );
                      }
                    },
              icon: const Icon(Icons.check_circle_outline, size: 18),
              label: const Text('MARK DELIVERED'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.black,
              ),
            ),
          );
        }
        return const SizedBox.shrink();
      },
    );
  }
}
