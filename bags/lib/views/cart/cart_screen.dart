import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../viewmodels/cart_viewmodel.dart';
import '../../config/routes.dart';
import '../../widgets/cart/cart_item_tile.dart';
import '../../widgets/cart/cart_summary.dart';
import '../../widgets/common/empty_state_widget.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('YOUR BAG')),
      body: Consumer<CartViewModel>(
        builder: (context, cartVM, _) {
          if (cartVM.cartItems.isEmpty) {
            return const EmptyStateWidget(
              icon: Icons.shopping_bag_outlined,
              title: 'Your bag is empty',
              subtitle: 'Looks like you haven\'t added anything yet',
            );
          }

          return Column(
            children: [
              Expanded(
                child: ListView.separated(
                  itemCount: cartVM.cartItems.length,
                  separatorBuilder: (_, __) => const Divider(indent: 16, endIndent: 16),
                  itemBuilder: (context, index) {
                    final item = cartVM.cartItems[index];
                    return CartItemTile(
                      item: item,
                      onQuantityChanged: (qty) =>
                          cartVM.updateQuantity(item.id, qty),
                      onRemove: () => cartVM.removeFromCart(item.id),
                    );
                  },
                ),
              ),
              CartSummary(
                subtotal: cartVM.subtotal,
                shippingCost: cartVM.shippingCost,
                total: cartVM.total,
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () =>
                        Navigator.pushNamed(context, AppRoutes.checkout),
                    child: const Text('CHECKOUT'),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
