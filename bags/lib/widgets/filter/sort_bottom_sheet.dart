import 'package:flutter/material.dart';
import '../../viewmodels/product_list_viewmodel.dart';

class SortBottomSheet extends StatelessWidget {
  final SortOption currentSort;
  final ValueChanged<SortOption> onSelected;

  const SortBottomSheet({
    super.key,
    required this.currentSort,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).viewPadding.bottom;
    return Container(
      padding: EdgeInsets.only(top: 16, bottom: bottomPadding),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Text('SORT BY',
                style: Theme.of(context).textTheme.labelLarge),
          ),
          const Divider(),
          _buildOption(context, 'Newest', SortOption.newest),
          _buildOption(context, 'Price: Low to High', SortOption.priceAsc),
          _buildOption(context, 'Price: High to Low', SortOption.priceDesc),
          _buildOption(context, 'Popularity', SortOption.popularity),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  Widget _buildOption(BuildContext context, String label, SortOption option) {
    final isSelected = currentSort == option;
    return ListTile(
      title: Text(label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
          )),
      trailing: isSelected
          ? Icon(Icons.check, color: Theme.of(context).colorScheme.primary)
          : null,
      onTap: () => onSelected(option),
    );
  }
}
