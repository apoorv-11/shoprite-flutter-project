import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/search_repository.dart';
import '../domain/product.dart';
import 'catalog_controller.dart';

/// Search query state provider
final searchQueryProvider = StateProvider<String>((ref) => '');

/// Debounce timer for search input
final searchDebounceProvider = StateProvider<Timer?>((ref) => null);

/// Search results provider with debouncing
final searchResultsProvider = FutureProvider.autoDispose<List<Product>>((ref) async {
  final query = ref.watch(searchQueryProvider);

  if (query.trim().isEmpty) {
    return [];
  }

  // Get products from catalog
  final catalogState = ref.watch(catalogControllerProvider);
  final allProducts = catalogState.filtered;

  // Create search repository and perform search
  final searchRepo = SearchRepository(products: allProducts);
  final results = searchRepo.searchProducts(query);

  return results;
});

/// Search state notifier for managing search operations
class SearchController extends StateNotifier<AsyncValue<List<Product>>> {
  SearchController(this._ref) : super(const AsyncValue.loading());

  final Ref _ref;
  Timer? _debounceTimer;

  /// Update search query with debouncing
  void updateQuery(String query) {
    // Cancel previous timer
    _debounceTimer?.cancel();

    // Update search query state
    _ref.read(searchQueryProvider.notifier).state = query;

    // Only trigger search if query is not empty
    if (query.trim().isEmpty) {
      state = const AsyncValue.data([]);
      return;
    }

    // Set debounce timer (300-500ms delay)
    _debounceTimer = Timer(const Duration(milliseconds: 400), () {
      // Fetch results
      _performSearch();
    });
  }

  /// Perform actual search operation
  Future<void> _performSearch() async {
    try {
      state = const AsyncValue.loading();
      final results = await _ref.read(searchResultsProvider.future);
      state = AsyncValue.data(results);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  /// Clear search
  void clearSearch() {
    _debounceTimer?.cancel();
    _ref.read(searchQueryProvider.notifier).state = '';
    state = const AsyncValue.data([]);
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    super.dispose();
  }
}

/// Search provider
final searchProvider =
    StateNotifierProvider.autoDispose<SearchController, AsyncValue<List<Product>>>((ref) {
  return SearchController(ref);
});

/// Search suggestions provider (top-rated products)
final searchSuggestionsProvider = FutureProvider.autoDispose<List<Product>>((ref) async {
  final catalogState = ref.watch(catalogControllerProvider);
  final allProducts = catalogState.filtered;

  final searchRepo = SearchRepository(products: allProducts);
  return searchRepo.getTopRatedProducts(limit: 5);
});

/// Recent products provider for search history
final recentSearchProductsProvider = FutureProvider.autoDispose<List<Product>>((ref) async {
  final catalogState = ref.watch(catalogControllerProvider);
  final allProducts = catalogState.filtered;

  final searchRepo = SearchRepository(products: allProducts);
  return searchRepo.getRecentProducts(limit: 5);
});
