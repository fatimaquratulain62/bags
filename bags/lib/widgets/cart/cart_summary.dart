import 'package:flutter/material.dart';
import '../../utils/formatters.dart';
import '../../config/constants.dart';

class CartSummary extends StatelessWidget {
  final double subtotal;
  final double shippingCost;
  final double total;

  const CartSummary({
    super.key,
    required this.subtotal,
    required this.shippingCost,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        border: Border(
          top: BorderSide(
            color: Theme.of(context).dividerTheme.color ?? Colors.grey,
          ),
        ),
      ),
      child: Column(
        children: [
          _row(context, 'Subtotal', Formatters.currency(subtotal)),
          const SizedBox(height: 6),
          _row(
            context,
            'Shipping',
            shippingCost == 0 ? 'FREE' : Formatters.currency(shippingCost),
          ),
          if (shippingCost > 0) ...[
            const SizedBox(height: 4),
            Text(
              'Free shipping on orders over ${Formatters.currency(AppConstants.freeShippingThreshold)}',
              style: Theme.of(context).textTheme.labelSmall,
            ),
          ],
          const SizedBox(height: 8),
          const Divider(),
          const SizedBox(height: 8),
          _row(context, 'Total', Formatters.currency(total), isBold: true),
        ],
      ),
    );
  }

  Widget _row(BuildContext context, String label, String value,
      {bool isBold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: Theme.of(context).textTheme.bodyMedium),
        Text(
          value,
          style: isBold
              ? Theme.of(context).textTheme.titleLarge
              : Theme.of(context).textTheme.bodyMedium,
        ),
      ],
    );
  }
}
