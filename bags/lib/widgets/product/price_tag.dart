import 'package:flutter/material.dart';
import '../../utils/formatters.dart';

class PriceTag extends StatelessWidget {
  final double price;
  final double? salePrice;

  const PriceTag({super.key, required this.price, this.salePrice});

  @override
  Widget build(BuildContext context) {
    final isOnSale = salePrice != null && salePrice! < price;

    if (isOnSale) {
      return Row(
        children: [
          Text(
            Formatters.currency(salePrice!),
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Theme.of(context).colorScheme.error,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            Formatters.currency(price),
            style: TextStyle(
              fontSize: 12,
              color: Theme.of(context).colorScheme.secondary,
              decoration: TextDecoration.lineThrough,
            ),
          ),
        ],
      );
    }

    return Text(
      Formatters.currency(price),
      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
    );
  }
}
