import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:provider/provider.dart';
import '../../models/product_model.dart';
import '../../models/wishlist_item_model.dart';
import '../../viewmodels/wishlist_viewmodel.dart';
import '../../config/routes.dart';
import '../../utils/image_helper.dart';
import 'price_tag.dart';

class ProductCard extends StatelessWidget {
  final ProductModel product;

  const ProductCard({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.pushNamed(
        context,
        AppRoutes.productDetail,
        arguments: product.id,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Image with wishlist icon
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                // Product image
                ClipRRect(
                  borderRadius: BorderRadius.circular(2),
                  child: CachedNetworkImage(
                    imageUrl: product.primaryImage,
                    width: double.infinity,
                    height: double.infinity,
                    fit: BoxFit.cover,
                    placeholder: (_, __) => ImageHelper.placeholder(),
                    errorWidget: (_, __, ___) => ImageHelper.errorWidget(),
                  ),
                ),
                // Sale badge
                if (product.isOnSale)
                  Positioned(
                    top: 8,
                    left: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      color: Theme.of(context).colorScheme.primary,
                      child: Text(
                        'SALE',
                        style: TextStyle(
                          fontSize: 9,
                          letterSpacing: 1,
                          color: Theme.of(context).colorScheme.onPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                // Wishlist button
                Positioned(
                  top: 6,
                  right: 6,
                  child: Consumer<WishlistViewModel>(
                    builder: (context, wishlistVM, _) {
                      final isWishlisted = wishlistVM.isWishlisted(product.id);
                      return GestureDetector(
                        onTap: () {
                          wishlistVM.toggleWishlist(WishlistItemModel(
                            productId: product.id,
                            productName: product.name,
                            productImageUrl: product.primaryImage,
                            price: product.effectivePrice,
                          ));
                        },
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: Theme.of(context)
                                .colorScheme
                                .surface
                                .withValues(alpha: 0.8),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            isWishlisted
                                ? Icons.favorite
                                : Icons.favorite_border,
                            size: 18,
                            color: isWishlisted
                                ? Colors.red
                                : Theme.of(context).colorScheme.primary,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          // Product name
          Text(
            product.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                ),
          ),
          const SizedBox(height: 2),
          // Category
          Text(
            product.categoryName.toUpperCase(),
            style: Theme.of(context).textTheme.labelSmall,
          ),
          const SizedBox(height: 4),
          // Price
          PriceTag(price: product.price, salePrice: product.salePrice),
        ],
      ),
    );
  }
}
