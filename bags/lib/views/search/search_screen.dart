import 'package:flutter/material.dart';
import '../../viewmodels/search_viewmodel.dart';
import '../../services/search_service.dart';
import '../../widgets/product/product_card.dart';
import '../../widgets/common/empty_state_widget.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _searchController = TextEditingController();
  late SearchViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = SearchViewModel(SearchService());
  }

  @override
  void dispose() {
    _searchController.dispose();
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _searchController,
          autofocus: true,
          decoration: InputDecoration(
            hintText: 'Search bags...',
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
            hintStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.secondary,
                ),
          ),
          style: Theme.of(context).textTheme.bodyLarge,
          onChanged: _viewModel.onQueryChanged,
          onSubmitted: (query) => _viewModel.search(query),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.close),
            onPressed: () {
              _searchController.clear();
              _viewModel.clear();
            },
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: _viewModel,
        builder: (context, _) {
          // Show suggestions
          if (_viewModel.suggestions.isNotEmpty && _viewModel.results.isEmpty) {
            return ListView.builder(
              itemCount: _viewModel.suggestions.length,
              itemBuilder: (context, index) {
                final suggestion = _viewModel.suggestions[index];
                return ListTile(
                  leading: const Icon(Icons.search, size: 20),
                  title: Text(suggestion),
                  onTap: () {
                    _searchController.text = suggestion;
                    _viewModel.search(suggestion);
                  },
                );
              },
            );
          }

          // Loading
          if (_viewModel.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          // Results
          if (_viewModel.results.isNotEmpty) {
            return GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 20,
                childAspectRatio: 0.55,
              ),
              itemCount: _viewModel.results.length,
              itemBuilder: (context, index) {
                return ProductCard(product: _viewModel.results[index]);
              },
            );
          }

          // Searched but no results
          if (_viewModel.query.isNotEmpty) {
            return const EmptyStateWidget(
              icon: Icons.search_off,
              title: 'No results found',
              subtitle: 'Try searching with different keywords',
            );
          }

          // Initial state
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.search, size: 48,
                    color: Theme.of(context).colorScheme.secondary),
                const SizedBox(height: 16),
                Text('Search for bags',
                    style: Theme.of(context).textTheme.bodyMedium),
              ],
            ),
          );
        },
      ),
    );
  }
}
