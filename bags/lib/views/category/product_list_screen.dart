import 'package:flutter/material.dart';
import '../../services/firestore_service.dart';
import '../../viewmodels/product_list_viewmodel.dart';
import '../../widgets/product/product_card.dart';
import '../../widgets/common/loading_indicator.dart';
import '../../widgets/common/empty_state_widget.dart';
import '../../widgets/filter/filter_bottom_sheet.dart';
import '../../widgets/filter/sort_bottom_sheet.dart';

class ProductListScreen extends StatefulWidget {
  final String categoryId;
  final String categoryName;

  const ProductListScreen({
    super.key,
    required this.categoryId,
    required this.categoryName,
  });

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  late ProductListViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = ProductListViewModel(FirestoreService());
    _viewModel.loadProducts(widget.categoryId);
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  void _showSortSheet() {
    showModalBottomSheet(
      context: context,
      builder: (_) => SortBottomSheet(
        currentSort: _viewModel.sortOption,
        onSelected: (option) {
          _viewModel.setSortOption(option);
          Navigator.pop(context);
        },
      ),
    );
  }

  void _showFilterSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => FilterBottomSheet(
        minPrice: _viewModel.minPrice,
        maxPrice: _viewModel.maxPrice,
        selectedColor: _viewModel.selectedColor,
        selectedSize: _viewModel.selectedSize,
        onApply: ({double? minPrice, double? maxPrice, String? color, String? size}) {
          _viewModel.setFilters(
            minPrice: minPrice,
            maxPrice: maxPrice,
            color: color,
            size: size,
          );
          Navigator.pop(context);
        },
        onClear: () {
          _viewModel.clearFilters();
          Navigator.pop(context);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.categoryName.toUpperCase())),
      body: ListenableBuilder(
        listenable: _viewModel,
        builder: (context, _) {
          if (_viewModel.isLoading) {
            return const LoadingIndicator();
          }

          return Column(
            children: [
              // Sort + Filter bar
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _showSortSheet,
                        icon: const Icon(Icons.sort, size: 18),
                        label: const Text('SORT', style: TextStyle(fontSize: 12)),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _showFilterSheet,
                        icon: const Icon(Icons.filter_list, size: 18),
                        label: const Text('FILTER', style: TextStyle(fontSize: 12)),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              // Product count
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    '${_viewModel.products.length} products',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              ),
              // Products grid
              Expanded(
                child: _viewModel.products.isEmpty
                    ? const EmptyStateWidget(
                        icon: Icons.shopping_bag_outlined,
                        title: 'No products found',
                        subtitle: 'Try adjusting your filters',
                      )
                    : GridView.builder(
                        padding: const EdgeInsets.all(16),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 16,
                          mainAxisSpacing: 20,
                          childAspectRatio: 0.55,
                        ),
                        itemCount: _viewModel.products.length,
                        itemBuilder: (context, index) {
                          return ProductCard(
                              product: _viewModel.products[index]);
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}
