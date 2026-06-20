import 'package:flutter/material.dart';
import '../../models/product_model.dart';
import '../product/product_card.dart';

class ProductHorizontalList extends StatelessWidget {
  final List<ProductModel> products;

  const ProductHorizontalList({super.key, required this.products});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 280,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: products.length,
        itemBuilder: (context, index) {
          return Padding(
            padding: const EdgeInsets.only(right: 12),
            child: SizedBox(
              width: 170,
              child: ProductCard(product: products[index]),
            ),
          );
        },
      ),
    );
  }
}
