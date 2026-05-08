import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/firebase/firebase_providers.dart';
import '../../../core/logic/product_ranking.dart';
import '../../../core/network/network_status.dart';
import '../data/firestore_product_data_source.dart';
import '../data/local_product_data_source.dart';
import '../data/product_repository.dart';
import '../domain/product.dart';

class CatalogState {
  const CatalogState({
    required this.products,
    required this.filtered,
    required this.recommended,
    required this.categories,
    required this.activeCategory,
    required this.isLoading,
    required this.errorMessage,
  });

  final List<Product> products;
  final List<Product> filtered;
  final List<Product> recommended;
  final List<String> categories;
  final String activeCategory;
  final bool isLoading;
  final String? errorMessage;

  CatalogState copyWith({
    List<Product>? products,
    List<Product>? filtered,
    List<Product>? recommended,
    List<String>? categories,
    String? activeCategory,
    bool? isLoading,
    String? errorMessage,
  }) {
    return CatalogState(
      products: products ?? this.products,
      filtered: filtered ?? this.filtered,
      recommended: recommended ?? this.recommended,
      categories: categories ?? this.categories,
      activeCategory: activeCategory ?? this.activeCategory,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
    );
  }
}

final productRepositoryProvider = Provider<ProductRepository>((ref) {
  final firestore = FirebaseFirestore.instance;
  return ProductRepository(
    firestoreSource: FirestoreProductDataSource(firestore),
    localSource: LocalProductDataSource(),
    rankingService: ProductRankingService(),
  );
});

final catalogControllerProvider = StateNotifierProvider<CatalogController, CatalogState>((ref) {
  return CatalogController(
    repository: ref.read(productRepositoryProvider),
    firebaseReady: ref.read(firebaseReadyProvider),
    networkStatus: ref.read(networkStatusProvider).value ?? NetworkStatus.online,
  );
});

class CatalogController extends StateNotifier<CatalogState> {
  CatalogController({
    required this.repository,
    required this.firebaseReady,
    required this.networkStatus,
  }) : super(const CatalogState(
          products: [],
          filtered: [],
          recommended: [],
          categories: [],
          activeCategory: 'All',
          isLoading: false,
          errorMessage: null,
        )) {
    loadProducts();
  }

  final ProductRepository repository;
  final bool firebaseReady;
  final NetworkStatus networkStatus;

  Future<void> loadProducts() async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final useRemote = firebaseReady && networkStatus == NetworkStatus.online;
      final products = await repository.fetchProducts(useRemote: useRemote);
      final categories = ['All', ...{for (final product in products) product.category}];
      final recommended = repository.rankedProducts(products).take(4).toList();
      state = state.copyWith(
        products: products,
        filtered: products,
        recommended: recommended,
        categories: categories,
        activeCategory: 'All',
        isLoading: false,
      );
    } catch (error) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Could not load the latest catalog.',
      );
    }
  }

  void filterByCategory(String category) {
    if (category == 'All') {
      state = state.copyWith(activeCategory: category, filtered: state.products);
      return;
    }
    final filtered = state.products
        .where((product) => product.category == category)
        .toList();
    state = state.copyWith(activeCategory: category, filtered: filtered);
  }

  Product? findById(String id) {
    try {
      return state.products.firstWhere((product) => product.id == id);
    } catch (_) {
      return null;
    }
  }
}

