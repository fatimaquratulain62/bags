import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:provider/provider.dart';
import '../../viewmodels/wishlist_viewmodel.dart';
import '../../viewmodels/cart_viewmodel.dart';
import '../../models/cart_item_model.dart';
import '../../config/routes.dart';
import '../../utils/formatters.dart';
import '../../utils/image_helper.dart';
import '../../utils/snackbar_helper.dart';
import '../../widgets/common/empty_state_widget.dart';

class WishlistScreen extends StatelessWidget {
  const WishlistScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('WISHLIST')),
      body: Consumer<WishlistViewModel>(
        builder: (context, wishlistVM, _) {
          if (wishlistVM.items.isEmpty) {
            return const EmptyStateWidget(
              icon: Icons.favorite_border,
              title: 'Your wishlist is empty',
              subtitle: 'Save items you love for later',
            );
          }

          return GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: 0.6,
            ),
            itemCount: wishlistVM.items.length,
            itemBuilder: (context, index) {
              final item = wishlistVM.items[index];
              return GestureDetector(
                onTap: () => Navigator.pushNamed(
                  context,
                  AppRoutes.productDetail,
                  arguments: item.productId,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(2),
                            child: CachedNetworkImage(
                              imageUrl: item.productImageUrl,
                              fit: BoxFit.cover,
                              placeholder: (_, __) => ImageHelper.placeholder(),
                              errorWidget: (_, __, ___) =>
                                  ImageHelper.errorWidget(),
                            ),
                          ),
                          Positioned(
                            top: 6,
                            right: 6,
                            child: GestureDetector(
                              onTap: () =>
                                  wishlistVM.removeFromWishlist(item.productId),
                              child: Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: Theme.of(context)
                                      .colorScheme
                                      .surface
                                      .withValues(alpha: 0.8),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.close, size: 16),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(item.productName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            color: Theme.of(context).colorScheme.primary)),
                    const SizedBox(height: 4),
                    Text(Formatters.currency(item.price),
                        style: const TextStyle(
                            fontSize: 13, fontWeight: FontWeight.w500)),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton(
                        onPressed: () {
                          context.read<CartViewModel>().addToCart(CartItemModel(
                            id: '',
                            productId: item.productId,
                            productName: item.productName,
                            productImageUrl: item.productImageUrl,
                            price: item.price,
                            selectedSize: 'M',
                            selectedColor: 'Default',
                          ));
                          wishlistVM.removeFromWishlist(item.productId);
                          SnackBarHelper.showSuccess(context, 'Moved to bag');
                        },
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                        ),
                        child: const Text('ADD TO BAG',
                            style: TextStyle(fontSize: 11, letterSpacing: 1)),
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
