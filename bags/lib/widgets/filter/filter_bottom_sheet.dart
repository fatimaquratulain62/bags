import 'package:flutter/material.dart';

class FilterBottomSheet extends StatefulWidget {
  final double? minPrice;
  final double? maxPrice;
  final String? selectedColor;
  final String? selectedSize;
  final void Function({
    double? minPrice,
    double? maxPrice,
    String? color,
    String? size,
  }) onApply;
  final VoidCallback onClear;

  const FilterBottomSheet({
    super.key,
    this.minPrice,
    this.maxPrice,
    this.selectedColor,
    this.selectedSize,
    required this.onApply,
    required this.onClear,
  });

  @override
  State<FilterBottomSheet> createState() => _FilterBottomSheetState();
}

class _FilterBottomSheetState extends State<FilterBottomSheet> {
  late RangeValues _priceRange;
  String? _selectedColor;
  String? _selectedSize;

  final List<String> _colors = ['Black', 'Brown', 'Tan', 'White', 'Navy', 'Burgundy'];
  final List<String> _sizes = ['S', 'M', 'L', 'XL'];

  @override
  void initState() {
    super.initState();
    _priceRange = RangeValues(
      widget.minPrice ?? 0,
      widget.maxPrice ?? 500,
    );
    _selectedColor = widget.selectedColor;
    _selectedSize = widget.selectedSize;
  }

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).viewPadding.bottom;
    return Container(
      padding: EdgeInsets.fromLTRB(20, 20, 20, 20 + bottomPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('FILTERS', style: Theme.of(context).textTheme.labelLarge),
              TextButton(
                onPressed: widget.onClear,
                child: const Text('CLEAR ALL',
                    style: TextStyle(fontSize: 12, letterSpacing: 1)),
              ),
            ],
          ),
          const Divider(),
          const SizedBox(height: 12),

          // Price range
          Text('PRICE RANGE', style: Theme.of(context).textTheme.labelMedium),
          RangeSlider(
            values: _priceRange,
            min: 0,
            max: 500,
            divisions: 50,
            activeColor: Theme.of(context).colorScheme.primary,
            labels: RangeLabels(
              '\$${_priceRange.start.round()}',
              '\$${_priceRange.end.round()}',
            ),
            onChanged: (values) => setState(() => _priceRange = values),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('\$${_priceRange.start.round()}',
                  style: Theme.of(context).textTheme.bodySmall),
              Text('\$${_priceRange.end.round()}',
                  style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
          const SizedBox(height: 20),

          // Colors
          Text('COLOR', style: Theme.of(context).textTheme.labelMedium),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: _colors.map((color) {
              final isSelected = _selectedColor == color;
              return ChoiceChip(
                label: Text(color),
                selected: isSelected,
                onSelected: (selected) {
                  setState(() => _selectedColor = selected ? color : null);
                },
              );
            }).toList(),
          ),
          const SizedBox(height: 20),

          // Sizes
          Text('SIZE', style: Theme.of(context).textTheme.labelMedium),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: _sizes.map((size) {
              final isSelected = _selectedSize == size;
              return ChoiceChip(
                label: Text(size),
                selected: isSelected,
                onSelected: (selected) {
                  setState(() => _selectedSize = selected ? size : null);
                },
              );
            }).toList(),
          ),
          const SizedBox(height: 24),

          // Apply button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                widget.onApply(
                  minPrice: _priceRange.start > 0 ? _priceRange.start : null,
                  maxPrice: _priceRange.end < 500 ? _priceRange.end : null,
                  color: _selectedColor,
                  size: _selectedSize,
                );
              },
              child: const Text('APPLY FILTERS'),
            ),
          ),
        ],
      ),
    );
  }
}
