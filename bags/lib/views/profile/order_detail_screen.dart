import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../models/order_model.dart';
import '../../services/order_service.dart';
import '../../utils/formatters.dart';
import '../../utils/image_helper.dart';

class OrderDetailScreen extends StatefulWidget {
  final String orderId;
  const OrderDetailScreen({super.key, required this.orderId});

  @override
  State<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen> {
  OrderModel? _order;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadOrder();
  }

  Future<void> _loadOrder() async {
    final order = await OrderService().getOrderById(widget.orderId);
    if (mounted) {
      setState(() {
        _order = order;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('ORDER DETAILS')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _order == null
              ? const Center(child: Text('Order not found'))
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Order ID and status
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Order #${_order!.id.substring(0, 8).toUpperCase()}',
                            style: Theme.of(context).textTheme.headlineMedium,
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: Theme.of(context).colorScheme.primary,
                            ),
                            child: Text(
                              Formatters.orderStatus(_order!.status),
                              style: TextStyle(
                                fontSize: 11,
                                letterSpacing: 0.5,
                                color: Theme.of(context).colorScheme.onPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(Formatters.dateTime(_order!.createdAt),
                          style: Theme.of(context).textTheme.bodySmall),
                      const SizedBox(height: 24),
                      const Divider(),
                      const SizedBox(height: 16),

                      // Order tracking timeline
                      Text('ORDER TRACKING',
                          style: Theme.of(context).textTheme.labelLarge),
                      const SizedBox(height: 16),
                      _buildTrackingTimeline(context, _order!.status),
                      const SizedBox(height: 24),
                      const Divider(),
                      const SizedBox(height: 16),

                      // Items
                      Text('ITEMS',
                          style: Theme.of(context).textTheme.labelLarge),
                      const SizedBox(height: 12),
                      ...(_order!.items).map((item) => Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Row(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(2),
                                  child: CachedNetworkImage(
                                    imageUrl: item['productImageUrl'] ?? '',
                                    width: 60,
                                    height: 60,
                                    fit: BoxFit.cover,
                                    placeholder: (_, __) =>
                                        ImageHelper.placeholder(
                                            width: 60, height: 60),
                                    errorWidget: (_, __, ___) =>
                                        ImageHelper.errorWidget(
                                            width: 60, height: 60),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(item['productName'] ?? '',
                                          style: Theme.of(context)
                                              .textTheme
                                              .titleMedium),
                                      Text(
                                        '${item['selectedSize']} / ${item['selectedColor']} x${item['quantity']}',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall,
                                      ),
                                    ],
                                  ),
                                ),
                                Text(
                                  Formatters.currency(
                                      (item['price'] ?? 0).toDouble() *
                                          (item['quantity'] ?? 1)),
                                  style:
                                      Theme.of(context).textTheme.titleMedium,
                                ),
                              ],
                            ),
                          )),
                      const Divider(),
                      const SizedBox(height: 16),

                      // Shipping address
                      Text('SHIPPING ADDRESS',
                          style: Theme.of(context).textTheme.labelLarge),
                      const SizedBox(height: 8),
                      Text(_order!.shippingAddress.name),
                      Text(_order!.shippingAddress.street),
                      Text(
                          '${_order!.shippingAddress.city}, ${_order!.shippingAddress.state} ${_order!.shippingAddress.zipCode}'),
                      Text(_order!.shippingAddress.phone),
                      const SizedBox(height: 24),
                      const Divider(),
                      const SizedBox(height: 16),

                      // Summary
                      Text('ORDER SUMMARY',
                          style: Theme.of(context).textTheme.labelLarge),
                      const SizedBox(height: 12),
                      _summaryRow('Subtotal', Formatters.currency(_order!.subtotal)),
                      _summaryRow('Shipping', Formatters.currency(_order!.shippingCost)),
                      const Divider(height: 24),
                      _summaryRow('Total', Formatters.currency(_order!.total),
                          isBold: true),
                    ],
                  ),
                ),
    );
  }

  Widget _summaryRow(String label, String value, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: Theme.of(context).textTheme.bodyMedium),
          Text(value,
              style: isBold
                  ? Theme.of(context).textTheme.titleMedium
                  : Theme.of(context).textTheme.bodyMedium),
        ],
      ),
    );
  }

  Widget _buildTrackingTimeline(BuildContext context, String currentStatus) {
    final steps = [
      {'key': 'pending', 'label': 'Order Placed', 'icon': Icons.receipt_long},
      {'key': 'processing', 'label': 'Processing', 'icon': Icons.inventory_2},
      {'key': 'shipped', 'label': 'Shipped', 'icon': Icons.local_shipping},
      {'key': 'out_for_delivery', 'label': 'Out for Delivery', 'icon': Icons.delivery_dining},
      {'key': 'delivered', 'label': 'Delivered', 'icon': Icons.check_circle},
    ];

    if (currentStatus == 'cancelled') {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.errorContainer,
          borderRadius: BorderRadius.circular(4),
        ),
        child: Row(
          children: [
            Icon(Icons.cancel, color: Theme.of(context).colorScheme.error),
            const SizedBox(width: 12),
            Text('Order Cancelled',
                style: TextStyle(
                    color: Theme.of(context).colorScheme.error,
                    fontWeight: FontWeight.w600)),
          ],
        ),
      );
    }

    final statusOrder = ['pending', 'processing', 'shipped', 'out_for_delivery', 'delivered'];
    // Map pending_pickup and in_transit to shipped for display
    String mappedStatus = currentStatus;
    if (currentStatus == 'pending_pickup' || currentStatus == 'in_transit') {
      mappedStatus = 'shipped';
    }
    final currentIndex = statusOrder.indexOf(mappedStatus);

    return Column(
      children: List.generate(steps.length, (index) {
        final step = steps[index];
        final isCompleted = index <= currentIndex;
        final isLast = index == steps.length - 1;
        final primaryColor = Theme.of(context).colorScheme.primary;
        final inactiveColor = Theme.of(context).colorScheme.outlineVariant;

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Column(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isCompleted ? primaryColor : Colors.transparent,
                    border: Border.all(
                      color: isCompleted ? primaryColor : inactiveColor,
                      width: 2,
                    ),
                  ),
                  child: Icon(
                    step['icon'] as IconData,
                    size: 16,
                    color: isCompleted
                        ? Theme.of(context).colorScheme.onPrimary
                        : inactiveColor,
                  ),
                ),
                if (!isLast)
                  Container(
                    width: 2,
                    height: 32,
                    color: index < currentIndex ? primaryColor : inactiveColor,
                  ),
              ],
            ),
            const SizedBox(width: 12),
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                step['label'] as String,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: isCompleted ? FontWeight.w600 : FontWeight.w400,
                  color: isCompleted ? null : inactiveColor,
                ),
              ),
            ),
          ],
        );
      }),
    );
  }
}
