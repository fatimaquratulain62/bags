import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../models/product_model.dart';
import '../../viewmodels/admin_viewmodel.dart';
import '../../utils/snackbar_helper.dart';

class AddEditProductScreen extends StatefulWidget {
  final ProductModel? product;

  const AddEditProductScreen({
    super.key,
    this.product,
  });

  bool get isEditMode => product != null;

  @override
  State<AddEditProductScreen> createState() => _AddEditProductScreenState();
}

class _AddEditProductScreenState extends State<AddEditProductScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _priceController = TextEditingController();
  final _salePriceController = TextEditingController();
  final _stockController = TextEditingController();
  final _imageUrlController = TextEditingController();
  final _tagsController = TextEditingController();

  String? _selectedCategoryId;
  String _selectedCategoryName = '';
  List<String> _imageUrls = [];
  List<String> _sizes = [];
  List<Map<String, dynamic>> _colors = [];
  bool _isFeatured = false;
  bool _isLoading = false;

  // Predefined sizes and colors for bags
  final List<String> _availableSizes = ['Small', 'Medium', 'Large', 'XL'];
  final List<Map<String, dynamic>> _availableColors = [
    {'name': 'Black', 'hex': '#000000'},
    {'name': 'White', 'hex': '#FFFFFF'},
    {'name': 'Brown', 'hex': '#8B4513'},
    {'name': 'Tan', 'hex': '#D2B48C'},
    {'name': 'Navy', 'hex': '#000080'},
    {'name': 'Burgundy', 'hex': '#800020'},
    {'name': 'Olive', 'hex': '#808000'},
    {'name': 'Gray', 'hex': '#808080'},
    {'name': 'Camel', 'hex': '#C19A6B'},
    {'name': 'Red', 'hex': '#FF0000'},
  ];

  @override
  void initState() {
    super.initState();
    if (widget.isEditMode) {
      _populateFields();
    }
    // Load categories
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AdminViewModel>().loadCategories();
    });
  }

  void _populateFields() {
    final product = widget.product!;
    _nameController.text = product.name;
    _descriptionController.text = product.description;
    _priceController.text = product.price.toString();
    _salePriceController.text = product.salePrice?.toString() ?? '';
    _stockController.text = product.stock.toString();
    _selectedCategoryId = product.categoryId;
    _selectedCategoryName = product.categoryName;
    _imageUrls = List.from(product.imageUrls);
    _sizes = List.from(product.sizes);
    _colors = List.from(product.colors);
    _isFeatured = product.isFeatured;
    _tagsController.text = product.tags.join(', ');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _salePriceController.dispose();
    _stockController.dispose();
    _imageUrlController.dispose();
    _tagsController.dispose();
    super.dispose();
  }

  void _addImageUrl() {
    final url = _imageUrlController.text.trim();
    if (url.isNotEmpty && Uri.tryParse(url)?.hasAbsolutePath == true) {
      setState(() {
        _imageUrls.add(url);
        _imageUrlController.clear();
      });
    } else {
      SnackBarHelper.showError(context, 'Please enter a valid URL');
    }
  }

  void _removeImageUrl(int index) {
    setState(() {
      _imageUrls.removeAt(index);
    });
  }

  void _toggleSize(String size) {
    setState(() {
      if (_sizes.contains(size)) {
        _sizes.remove(size);
      } else {
        _sizes.add(size);
      }
    });
  }

  void _toggleColor(Map<String, dynamic> color) {
    setState(() {
      final index = _colors.indexWhere((c) => c['name'] == color['name']);
      if (index >= 0) {
        _colors.removeAt(index);
      } else {
        _colors.add(color);
      }
    });
  }

  List<String> _generateSearchKeywords(String name, String description, String categoryName) {
    final keywords = <String>{};

    // Add name words
    for (final word in name.toLowerCase().split(' ')) {
      if (word.length > 2) {
        keywords.add(word);
        // Add prefixes for partial matching
        for (int i = 3; i <= word.length; i++) {
          keywords.add(word.substring(0, i));
        }
      }
    }

    // Add category name
    keywords.add(categoryName.toLowerCase());

    return keywords.toList();
  }

  Future<void> _saveProduct() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedCategoryId == null) {
      SnackBarHelper.showError(context, 'Please select a category');
      return;
    }

    if (_imageUrls.isEmpty) {
      SnackBarHelper.showError(context, 'Please add at least one image');
      return;
    }

    setState(() => _isLoading = true);

    try {
      final name = _nameController.text.trim();
      final description = _descriptionController.text.trim();
      final price = double.parse(_priceController.text.trim());
      final salePrice = _salePriceController.text.trim().isNotEmpty
          ? double.parse(_salePriceController.text.trim())
          : null;
      final stock = int.parse(_stockController.text.trim());
      final tags = _tagsController.text.trim().isNotEmpty
          ? _tagsController.text.split(',').map((e) => e.trim()).toList()
          : <String>[];

      final searchKeywords = _generateSearchKeywords(
        name,
        description,
        _selectedCategoryName,
      );

      final adminVM = context.read<AdminViewModel>();

      if (widget.isEditMode) {
        // Update existing product
        await adminVM.updateProduct(widget.product!.id, {
          'name': name,
          'description': description,
          'price': price,
          'salePrice': salePrice,
          'categoryId': _selectedCategoryId,
          'categoryName': _selectedCategoryName,
          'imageUrls': _imageUrls,
          'sizes': _sizes,
          'colors': _colors,
          'stock': stock,
          'tags': tags,
          'isFeatured': _isFeatured,
          'searchKeywords': searchKeywords,
        });
        if (mounted) {
          SnackBarHelper.showSuccess(context, 'Product updated successfully');
          Navigator.pop(context);
        }
      } else {
        // Create new product
        final product = ProductModel(
          id: '',
          name: name,
          description: description,
          price: price,
          salePrice: salePrice,
          categoryId: _selectedCategoryId!,
          categoryName: _selectedCategoryName,
          imageUrls: _imageUrls,
          sizes: _sizes,
          colors: _colors,
          stock: stock,
          tags: tags,
          isFeatured: _isFeatured,
          searchKeywords: searchKeywords,
        );
        await adminVM.addProduct(product);
        if (mounted) {
          SnackBarHelper.showSuccess(context, 'Product added successfully');
          Navigator.pop(context);
        }
      }
    } catch (e) {
      if (mounted) {
        SnackBarHelper.showError(context, 'Failed to save product: $e');
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isEditMode ? 'EDIT PRODUCT' : 'ADD PRODUCT'),
        centerTitle: true,
        actions: [
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.all(16),
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            )
          else
            IconButton(
              icon: const Icon(Icons.check),
              onPressed: _saveProduct,
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Basic Info Section
            _SectionHeader(title: 'BASIC INFORMATION'),
            const SizedBox(height: 16),

            // Name
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Product Name *',
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter product name';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Description
            TextFormField(
              controller: _descriptionController,
              decoration: const InputDecoration(
                labelText: 'Description *',
              ),
              maxLines: 4,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter description';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Category Dropdown
            Consumer<AdminViewModel>(
              builder: (context, adminVM, child) {
                // Ensure the selected value exists in the list
                final validCategoryId = adminVM.categories.any(
                  (c) => c.id == _selectedCategoryId,
                )
                    ? _selectedCategoryId
                    : null;

                if (adminVM.categories.isEmpty) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const InputDecorator(
                        decoration: InputDecoration(
                          labelText: 'Category *',
                        ),
                        child: Text('Loading categories...'),
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton(
                          onPressed: () => adminVM.loadCategories(),
                          child: const Text('RELOAD CATEGORIES'),
                        ),
                      ),
                    ],
                  );
                }

                return DropdownButtonFormField<String>(
                  value: validCategoryId,
                  decoration: const InputDecoration(
                    labelText: 'Category *',
                  ),
                  items: adminVM.categories.map((category) {
                    return DropdownMenuItem(
                      value: category.id,
                      child: Text(category.name),
                    );
                  }).toList(),
                  onChanged: (value) {
                    final category = adminVM.categories.firstWhere(
                      (c) => c.id == value,
                    );
                    setState(() {
                      _selectedCategoryId = value;
                      _selectedCategoryName = category.name;
                    });
                  },
                  validator: (value) {
                    if (value == null) {
                      return 'Please select a category';
                    }
                    return null;
                  },
                );
              },
            ),
            const SizedBox(height: 32),

            // Pricing Section
            _SectionHeader(title: 'PRICING'),
            const SizedBox(height: 16),

            Row(
              children: [
                // Price
                Expanded(
                  child: TextFormField(
                    controller: _priceController,
                    decoration: const InputDecoration(
                      labelText: 'Price *',
                      prefixText: '\$ ',
                    ),
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
                    ],
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Enter price';
                      }
                      final price = double.tryParse(value);
                      if (price == null || price <= 0) {
                        return 'Invalid price';
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 16),

                // Sale Price
                Expanded(
                  child: TextFormField(
                    controller: _salePriceController,
                    decoration: const InputDecoration(
                      labelText: 'Sale Price',
                      prefixText: '\$ ',
                    ),
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
                    ],
                    validator: (value) {
                      if (value != null && value.trim().isNotEmpty) {
                        final salePrice = double.tryParse(value);
                        final price = double.tryParse(_priceController.text);
                        if (salePrice == null || salePrice <= 0) {
                          return 'Invalid price';
                        }
                        if (price != null && salePrice >= price) {
                          return 'Must be less than price';
                        }
                      }
                      return null;
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Stock
            TextFormField(
              controller: _stockController,
              decoration: const InputDecoration(
                labelText: 'Stock Quantity *',
              ),
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
              ],
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter stock quantity';
                }
                return null;
              },
            ),
            const SizedBox(height: 32),

            // Images Section
            _SectionHeader(title: 'IMAGES'),
            const SizedBox(height: 16),

            // Add Image URL
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _imageUrlController,
                    decoration: const InputDecoration(
                      labelText: 'Image URL',
                      hintText: 'https://...',
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  onPressed: _addImageUrl,
                  icon: const Icon(Icons.add_photo_alternate),
                  style: IconButton.styleFrom(
                    backgroundColor: theme.colorScheme.primary,
                    foregroundColor: theme.colorScheme.onPrimary,
                    shape: const RoundedRectangleBorder(
                      borderRadius: BorderRadius.zero,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Image Preview Grid
            if (_imageUrls.isNotEmpty)
              SizedBox(
                height: 100,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _imageUrls.length,
                  separatorBuilder: (context, index) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    return Stack(
                      children: [
                        Container(
                          width: 100,
                          height: 100,
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: isDark ? Colors.grey[700]! : Colors.grey[300]!,
                            ),
                          ),
                          child: Image.network(
                            _imageUrls[index],
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) => Icon(
                              Icons.broken_image,
                              color: theme.colorScheme.secondary,
                            ),
                          ),
                        ),
                        Positioned(
                          top: 4,
                          right: 4,
                          child: GestureDetector(
                            onTap: () => _removeImageUrl(index),
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: const BoxDecoration(
                                color: Colors.red,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.close,
                                size: 14,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                        if (index == 0)
                          Positioned(
                            bottom: 4,
                            left: 4,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              color: theme.colorScheme.primary,
                              child: Text(
                                'PRIMARY',
                                style: TextStyle(
                                  color: theme.colorScheme.onPrimary,
                                  fontSize: 8,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ),
            const SizedBox(height: 32),

            // Sizes Section
            _SectionHeader(title: 'SIZES'),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _availableSizes.map((size) {
                final isSelected = _sizes.contains(size);
                return FilterChip(
                  label: Text(size),
                  selected: isSelected,
                  onSelected: (_) => _toggleSize(size),
                  selectedColor: theme.colorScheme.primary,
                  checkmarkColor: theme.colorScheme.onPrimary,
                  labelStyle: TextStyle(
                    color: isSelected
                        ? theme.colorScheme.onPrimary
                        : theme.colorScheme.primary,
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 32),

            // Colors Section
            _SectionHeader(title: 'COLORS'),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _availableColors.map((color) {
                final isSelected = _colors.any((c) => c['name'] == color['name']);
                final colorValue = Color(
                  int.parse(color['hex'].replaceFirst('#', '0xFF')),
                );
                return FilterChip(
                  label: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 16,
                        height: 16,
                        decoration: BoxDecoration(
                          color: colorValue,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isDark ? Colors.grey[600]! : Colors.grey[400]!,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(color['name']),
                    ],
                  ),
                  selected: isSelected,
                  onSelected: (_) => _toggleColor(color),
                  selectedColor: theme.colorScheme.primary,
                  checkmarkColor: theme.colorScheme.onPrimary,
                  labelStyle: TextStyle(
                    color: isSelected
                        ? theme.colorScheme.onPrimary
                        : theme.colorScheme.primary,
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 32),

            // Tags Section
            _SectionHeader(title: 'TAGS'),
            const SizedBox(height: 16),
            TextFormField(
              controller: _tagsController,
              decoration: const InputDecoration(
                labelText: 'Tags (comma separated)',
                hintText: 'new-arrival, best-seller, trending',
              ),
            ),
            const SizedBox(height: 16),

            // Featured Toggle
            SwitchListTile(
              title: Text(
                'Featured Product',
                style: theme.textTheme.titleMedium,
              ),
              subtitle: Text(
                'Show in featured section on homepage',
                style: theme.textTheme.bodySmall,
              ),
              value: _isFeatured,
              onChanged: (value) => setState(() => _isFeatured = value),
              contentPadding: EdgeInsets.zero,
            ),
            const SizedBox(height: 32),

            // Save Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _saveProduct,
                child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation(Colors.white),
                        ),
                      )
                    : Text(widget.isEditMode ? 'UPDATE PRODUCT' : 'ADD PRODUCT'),
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;

  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Text(
      title,
      style: theme.textTheme.labelLarge?.copyWith(
        letterSpacing: 1.5,
        color: theme.colorScheme.secondary,
      ),
    );
  }
}
