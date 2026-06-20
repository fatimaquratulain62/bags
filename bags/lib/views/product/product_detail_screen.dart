import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../viewmodels/product_detail_viewmodel.dart';
import '../../viewmodels/cart_viewmodel.dart';
import '../../viewmodels/wishlist_viewmodel.dart';
import '../../models/cart_item_model.dart';
import '../../models/wishlist_item_model.dart';
import '../../services/firestore_service.dart';
import '../../widgets/product/image_carousel.dart';
import '../../widgets/product/size_selector.dart';
import '../../widgets/product/color_selector.dart';
import '../../widgets/product/price_tag.dart';
import '../../widgets/product/review_tile.dart';
import '../../widgets/product/rating_summary.dart';
import '../../widgets/home/product_horizontal_list.dart';
import '../../widgets/home/section_header.dart';
import '../../widgets/common/loading_indicator.dart';
import '../../utils/snackbar_helper.dart';

class ProductDetailScreen extends StatefulWidget {
  final String productId;
  const ProductDetailScreen({super.key, required this.productId});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  late ProductDetailViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = ProductDetailViewModel(FirestoreService());
    _viewModel.loadProduct(widget.productId);
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  void _addToCart() {
    final product = _viewModel.product;
    if (product == null) return;

    final cartVM = context.read<CartViewModel>();
    cartVM.addToCart(CartItemModel(
      id: '',
      productId: product.id,
      productName: product.name,
      productImageUrl: product.primaryImage,
      price: product.effectivePrice,
      selectedSize: _viewModel.selectedSize ?? '',
      selectedColor: _viewModel.selectedColor ?? '',
    ));
    SnackBarHelper.showSuccess(context, 'Added to bag');
  }

  void _toggleWishlist() {
    final product = _viewModel.product;
    if (product == null) return;

    context.read<WishlistViewModel>().toggleWishlist(WishlistItemModel(
      productId: product.id,
      productName: product.name,
      productImageUrl: product.primaryImage,
      price: product.effectivePrice,
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ListenableBuilder(
        listenable: _viewModel,
        builder: (context, _) {
          if (_viewModel.isLoading) return const LoadingIndicator();
          final product = _viewModel.product;
          if (product == null) {
            return const Center(child: Text('Product not found'));
          }

          return CustomScrollView(
            slivers: [
              // App bar
              SliverAppBar(
                floating: true,
                backgroundColor: Theme.of(context).colorScheme.surface,
                foregroundColor: Theme.of(context).colorScheme.primary,
                actions: [
                  Consumer<WishlistViewModel>(
                    builder: (context, wishlistVM, _) {
                      final isWishlisted = wishlistVM.isWishlisted(product.id);
                      return IconButton(
                        icon: Icon(
                          isWishlisted ? Icons.favorite : Icons.favorite_border,
                          color: isWishlisted ? Colors.red : null,
                        ),
                        onPressed: _toggleWishlist,
                      );
                    },
                  ),
                ],
              ),

              SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Image carousel
                    ImageCarousel(
                      imageUrls: product.imageUrls,
                      currentPage: _viewModel.selectedColorIndex % product.imageUrls.length,
                    ),
                    const SizedBox(height: 20),

                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Category
                          Text(
                            product.categoryName.toUpperCase(),
                            style: Theme.of(context).textTheme.labelSmall,
                          ),
                          const SizedBox(height: 6),
                          // Name
                          Text(
                            product.name,
                            style: Theme.of(context).textTheme.displaySmall,
                          ),
                          const SizedBox(height: 8),
                          // Price
                          PriceTag(
                            price: product.price,
                            salePrice: product.salePrice,
                          ),
                          const SizedBox(height: 20),

                          // Description
                          Text(product.description,
                              style: Theme.of(context).textTheme.bodyMedium),
                          const SizedBox(height: 24),

                          // Sizes
                          if (product.sizes.isNotEmpty) ...[
                            Text('SIZE',
                                style: Theme.of(context).textTheme.labelLarge),
                            const SizedBox(height: 10),
                            SizeSelector(
                              sizes: product.sizes,
                              selectedSize: _viewModel.selectedSize,
                              onSelected: _viewModel.selectSize,
                            ),
                            const SizedBox(height: 24),
                          ],

                          // Colors
                          if (product.colors.isNotEmpty) ...[
                            Text('COLOR',
                                style: Theme.of(context).textTheme.labelLarge),
                            const SizedBox(height: 10),
                            ColorSelector(
                              colors: product.colors,
                              selectedColor: _viewModel.selectedColor,
                              onSelected: _viewModel.selectColor,
                            ),
                            const SizedBox(height: 24),
                          ],

                          // Stock status
                          if (!product.inStock)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 8),
                              color: Theme.of(context)
                                  .colorScheme
                                  .error
                                  .withValues(alpha: 0.1),
                              child: Text(
                                'OUT OF STOCK',
                                style: TextStyle(
                                  fontSize: 12,
                                  letterSpacing: 1,
                                  color: Theme.of(context).colorScheme.error,
                                ),
                              ),
                            ),
                          const SizedBox(height: 20),

                          // Add to cart button
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: product.inStock ? _addToCart : null,
                              child: const Text('ADD TO BAG'),
                            ),
                          ),
                          const SizedBox(height: 32),
                          const Divider(),

                          // Reviews section
                          if (_viewModel.reviews.isNotEmpty) ...[
                            const SizedBox(height: 20),
                            Text('REVIEWS',
                                style: Theme.of(context).textTheme.labelLarge),
                            const SizedBox(height: 12),
                            RatingSummary(
                              averageRating: product.averageRating,
                              reviewCount: product.reviewCount,
                            ),
                            const SizedBox(height: 16),
                            ..._viewModel.reviews
                                .map((r) => ReviewTile(review: r)),
                            const Divider(),
                          ],
                        ],
                      ),
                    ),

                    // Related products
                    if (_viewModel.relatedProducts.isNotEmpty) ...[
                      const SectionHeader(title: 'You May Also Like'),
                      ProductHorizontalList(
                          products: _viewModel.relatedProducts),
                      const SizedBox(height: 40),
                    ],
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
