import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../viewmodels/deliverer_viewmodel.dart';
import '../../models/order_model.dart';
import '../../widgets/common/loading_indicator.dart';
import '../../widgets/common/error_widget.dart' as app_error;
import '../../utils/formatters.dart';

/// Full order details screen for deliverers
/// Shows customer info, address, order items, and action buttons
class DeliveryDetailScreen extends StatefulWidget {
  final String orderId;

  const DeliveryDetailScreen({
    super.key,
    required this.orderId,
  });

  @override
  State<DeliveryDetailScreen> createState() => _DeliveryDetailScreenState();
}

class _DeliveryDetailScreenState extends State<DeliveryDetailScreen> {
  final TextEditingController _notesController = TextEditingController();
  bool _showNotesField = false;
  late final DelivererViewModel _delivererVM;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _delivererVM = context.read<DelivererViewModel>();
      _delivererVM.loadOrderDetails(widget.orderId);
    });
  }

  @override
  void dispose() {
    _notesController.dispose();
    _delivererVM.clearSelectedOrder();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('ORDER DETAILS'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              context
                  .read<DelivererViewModel>()
                  .loadOrderDetails(widget.orderId);
            },
          ),
        ],
      ),
      body: Consumer<DelivererViewModel>(
        builder: (context, delivererVM, _) {
          if (delivererVM.isLoading && delivererVM.selectedOrder == null) {
            return const LoadingIndicator();
          }

          if (delivererVM.errorMessage != null &&
              delivererVM.selectedOrder == null) {
            return app_error.AppErrorWidget(
              message: delivererVM.errorMessage!,
              onRetry: () =>
                  delivererVM.loadOrderDetails(widget.orderId),
            );
          }

          final order = delivererVM.selectedOrder;
          if (order == null) {
            return const Center(
              child: Text('Order not found'),
            );
          }

          return Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    _buildOrderHeader(context, order),
                    const SizedBox(height: 24),
                    _buildCustomerSection(context, order),
                    const SizedBox(height: 24),
                    _buildAddressSection(context, order),
                    const SizedBox(height: 24),
                    _buildOrderItemsSection(context, order),
                    const SizedBox(height: 24),
                    _buildOrderSummary(context, order),
                    if (_showNotesField) ...[
                      const SizedBox(height: 24),
                      _buildNotesSection(context),
                    ],
                    const SizedBox(height: 100), // Space for bottom buttons
                  ],
                ),
              ),
              _buildBottomActions(context, order, delivererVM),
            ],
          );
        },
      ),
    );
  }

  Widget _buildOrderHeader(BuildContext context, OrderModel order) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        border: Border.all(
          color: Theme.of(context).dividerColor,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'ORDER #${order.id.substring(0, 8).toUpperCase()}',
                style: GoogleFonts.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 4),
              if (order.createdAt != null)
                Text(
                  Formatters.formatDateTime(order.createdAt!.toDate()),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
            ],
          ),
          _buildStatusBadge(context, order.status),
        ],
      ),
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
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: backgroundColor,
      ),
      child: Text(
        label,
        style: GoogleFonts.inter(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.5,
          color: textColor,
        ),
      ),
    );
  }

  Widget _buildCustomerSection(BuildContext context, OrderModel order) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'CUSTOMER',
          style: GoogleFonts.inter(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            letterSpacing: 2,
            color: Theme.of(context).colorScheme.secondary,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            border: Border.all(
              color: Theme.of(context).dividerColor,
            ),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: Theme.of(context).colorScheme.primary,
                    child: Text(
                      order.shippingAddress.name.isNotEmpty
                          ? order.shippingAddress.name[0].toUpperCase()
                          : 'C',
                      style: GoogleFonts.cormorantGaramond(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        color: Theme.of(context).colorScheme.onPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          order.shippingAddress.name,
                          style: GoogleFonts.inter(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          order.shippingAddress.phone,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  // Call button
                  IconButton(
                    onPressed: () => _callCustomer(order.shippingAddress.phone),
                    icon: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.green.withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.phone,
                        color: Colors.green,
                        size: 20,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAddressSection(BuildContext context, OrderModel order) {
    final address = order.shippingAddress;
    final fullAddress =
        '${address.street}, ${address.city}, ${address.state} ${address.zipCode}, ${address.country}';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'DELIVERY ADDRESS',
          style: GoogleFonts.inter(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            letterSpacing: 2,
            color: Theme.of(context).colorScheme.secondary,
          ),
        ),
        const SizedBox(height: 12),
        Container(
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
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.location_on_outlined,
                    size: 20,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      fullAddress,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
                  IconButton(
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: fullAddress));
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Address copied to clipboard'),
                        ),
                      );
                    },
                    icon: const Icon(Icons.copy, size: 18),
                    tooltip: 'Copy address',
                  ),
                ],
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => _openMaps(fullAddress),
                  icon: const Icon(Icons.map_outlined, size: 18),
                  label: const Text('OPEN IN MAPS'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildOrderItemsSection(BuildContext context, OrderModel order) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'ORDER ITEMS (${order.items.length})',
          style: GoogleFonts.inter(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            letterSpacing: 2,
            color: Theme.of(context).colorScheme.secondary,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            border: Border.all(
              color: Theme.of(context).dividerColor,
            ),
          ),
          child: ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: order.items.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final item = order.items[index];
              return _buildOrderItem(context, item);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildOrderItem(BuildContext context, Map<String, dynamic> item) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Product image
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: Theme.of(context).dividerColor,
              border: Border.all(
                color: Theme.of(context).dividerColor,
              ),
            ),
            child: item['productImageUrl'] != null
                ? Image.network(
                    item['productImageUrl'],
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const Icon(
                      Icons.shopping_bag_outlined,
                      size: 24,
                    ),
                  )
                : const Icon(
                    Icons.shopping_bag_outlined,
                    size: 24,
                  ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item['productName'] ?? 'Product',
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    if (item['selectedSize'] != null) ...[
                      Text(
                        'Size: ${item['selectedSize']}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const SizedBox(width: 12),
                    ],
                    if (item['selectedColor'] != null)
                      Text(
                        'Color: ${item['selectedColor']}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Qty: ${item['quantity'] ?? 1}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    Text(
                      '\$${((item['price'] ?? 0) * (item['quantity'] ?? 1)).toStringAsFixed(2)}',
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderSummary(BuildContext context, OrderModel order) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'ORDER SUMMARY',
          style: GoogleFonts.inter(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            letterSpacing: 2,
            color: Theme.of(context).colorScheme.secondary,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            border: Border.all(
              color: Theme.of(context).dividerColor,
            ),
          ),
          child: Column(
            children: [
              _buildSummaryRow(
                  context, 'Subtotal', '\$${order.subtotal.toStringAsFixed(2)}'),
              const SizedBox(height: 8),
              _buildSummaryRow(context, 'Shipping',
                  '\$${order.shippingCost.toStringAsFixed(2)}'),
              const SizedBox(height: 12),
              const Divider(height: 1),
              const SizedBox(height: 12),
              _buildSummaryRow(
                context,
                'Total',
                '\$${order.total.toStringAsFixed(2)}',
                isTotal: true,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryRow(BuildContext context, String label, String value,
      {bool isTotal = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: isTotal
              ? GoogleFonts.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                )
              : Theme.of(context).textTheme.bodyMedium,
        ),
        Text(
          value,
          style: isTotal
              ? GoogleFonts.inter(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                )
              : Theme.of(context).textTheme.bodyMedium,
        ),
      ],
    );
  }

  Widget _buildNotesSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'DELIVERY NOTES',
          style: GoogleFonts.inter(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            letterSpacing: 2,
            color: Theme.of(context).colorScheme.secondary,
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _notesController,
          maxLines: 3,
          decoration: const InputDecoration(
            hintText: 'Add notes about the delivery...',
            border: OutlineInputBorder(),
          ),
        ),
      ],
    );
  }

  Widget _buildBottomActions(
      BuildContext context, OrderModel order, DelivererViewModel delivererVM) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        border: Border(
          top: BorderSide(
            color: Theme.of(context).dividerColor,
          ),
        ),
      ),
      child: SafeArea(
        child: _buildActionButtonsForStatus(context, order, delivererVM),
      ),
    );
  }

  Widget _buildActionButtonsForStatus(
      BuildContext context, OrderModel order, DelivererViewModel delivererVM) {
    switch (order.status) {
      case 'processing':
      case 'shipped':
        // Order available for pickup - show accept button
        return SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: delivererVM.isLoading
                ? null
                : () async {
                    final success =
                        await delivererVM.acceptDelivery(order.id);
                    if (context.mounted && success) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Order accepted successfully'),
                        ),
                      );
                      Navigator.pop(context);
                    }
                  },
            child: delivererVM.isLoading
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Text('ACCEPT PICKUP'),
          ),
        );

      case 'pending_pickup':
        // Order assigned - show mark in transit button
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
                      // Reload order details
                      delivererVM.loadOrderDetails(order.id);
                    }
                  },
            icon: const Icon(Icons.local_shipping_outlined, size: 18),
            label: delivererVM.isLoading
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Text('MARK IN TRANSIT'),
          ),
        );

      case 'in_transit':
        // Order in transit - show mark delivered button and notes option
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (!_showNotesField)
              TextButton.icon(
                onPressed: () {
                  setState(() {
                    _showNotesField = true;
                  });
                },
                icon: const Icon(Icons.note_add_outlined, size: 18),
                label: const Text('ADD DELIVERY NOTES'),
              ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: delivererVM.isLoading
                    ? null
                    : () async {
                        final notes = _notesController.text.trim();
                        final success = await delivererVM.markDelivered(
                          order.id,
                          deliveryNotes: notes.isNotEmpty ? notes : null,
                        );
                        if (context.mounted && success) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Order marked as delivered'),
                              backgroundColor: Colors.green,
                            ),
                          );
                          Navigator.pop(context);
                        }
                      },
                icon: const Icon(Icons.check_circle_outline, size: 18),
                label: delivererVM.isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text('MARK DELIVERED'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.black,
                ),
              ),
            ),
          ],
        );

      case 'delivered':
        // Order already delivered - show confirmation
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: Colors.green.withValues(alpha: 0.1),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.check_circle,
                color: Colors.green,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                'DELIVERY COMPLETED',
                style: GoogleFonts.inter(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1,
                  color: Colors.green,
                ),
              ),
            ],
          ),
        );

      default:
        return const SizedBox.shrink();
    }
  }

  Future<void> _callCustomer(String phone) async {
    final Uri phoneUri = Uri(scheme: 'tel', path: phone);
    try {
      if (await canLaunchUrl(phoneUri)) {
        await launchUrl(phoneUri);
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Could not launch phone app'),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  Future<void> _openMaps(String address) async {
    final encodedAddress = Uri.encodeComponent(address);
    final Uri mapsUri = Uri.parse(
        'https://www.google.com/maps/search/?api=1&query=$encodedAddress');
    try {
      if (await canLaunchUrl(mapsUri)) {
        await launchUrl(mapsUri, mode: LaunchMode.externalApplication);
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Could not open maps'),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }
}
