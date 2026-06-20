import 'dart:async';
import 'package:flutter/material.dart';
import '../models/product_model.dart';
import '../services/search_service.dart';
import '../config/constants.dart';

class SearchViewModel extends ChangeNotifier {
  final SearchService _searchService;

  Timer? _debounceTimer;
  bool _isLoading = false;
  List<ProductModel> _results = [];
  List<String> _suggestions = [];
  String _query = '';

  SearchViewModel(this._searchService);

  bool get isLoading => _isLoading;
  List<ProductModel> get results => _results;
  List<String> get suggestions => _suggestions;
  String get query => _query;

  void onQueryChanged(String query) {
    _query = query;
    _debounceTimer?.cancel();

    if (query.trim().isEmpty) {
      _suggestions = [];
      _results = [];
      notifyListeners();
      return;
    }

    _debounceTimer = Timer(AppConstants.searchDebounce, () async {
      _isLoading = true;
      notifyListeners();
      try {
        _suggestions = await _searchService.getAutocompleteSuggestions(query);
      } catch (_) {}
      _isLoading = false;
      notifyListeners();
    });
  }

  Future<void> search(String query) async {
    _query = query;
    _isLoading = true;
    _suggestions = [];
    notifyListeners();
    try {
      _results = await _searchService.search(query);
    } catch (_) {
      _results = [];
    }
    _isLoading = false;
    notifyListeners();
  }

  void clear() {
    _query = '';
    _results = [];
    _suggestions = [];
    notifyListeners();
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    super.dispose();
  }
}
