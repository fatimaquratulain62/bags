import 'package:flutter/material.dart';
import '../../viewmodels/home_viewmodel.dart';
import '../../config/routes.dart';
import '../../widgets/home/hero_carousel.dart';
import '../../widgets/home/section_header.dart';
import '../../widgets/home/product_horizontal_list.dart';
import '../../widgets/common/loading_indicator.dart';
import '../../widgets/common/error_widget.dart';
import '../../services/firestore_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late HomeViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = HomeViewModel(FirestoreService());
    _viewModel.loadHomeData();
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('BAGS'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () => Navigator.pushNamed(context, AppRoutes.search),
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: _viewModel,
        builder: (context, _) {
          if (_viewModel.isLoading) {
            return const LoadingIndicator();
          }
          if (_viewModel.errorMessage != null) {
            return AppErrorWidget(
              message: _viewModel.errorMessage!,
              onRetry: _viewModel.loadHomeData,
            );
          }

          return RefreshIndicator(
            onRefresh: _viewModel.loadHomeData,
            color: Theme.of(context).colorScheme.primary,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Hero carousel
                  HeroCarousel(products: _viewModel.featured),

                  // New Arrivals
                  if (_viewModel.newArrivals.isNotEmpty) ...[
                    const SectionHeader(title: 'New Arrivals'),
                    ProductHorizontalList(products: _viewModel.newArrivals),
                  ],

                  // Best Sellers
                  if (_viewModel.bestSellers.isNotEmpty) ...[
                    const SectionHeader(title: 'Best Sellers'),
                    ProductHorizontalList(products: _viewModel.bestSellers),
                  ],

                  // Trending
                  if (_viewModel.trending.isNotEmpty) ...[
                    const SectionHeader(title: 'Trending Styles'),
                    ProductHorizontalList(products: _viewModel.trending),
                  ],

                  const SizedBox(height: 40),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
