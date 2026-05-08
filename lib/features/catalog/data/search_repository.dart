import '../domain/product.dart';

class SearchRepository {
  SearchRepository({required this.products});

  final List<Product> products;

  /// Search products by name, category, or keywords
  /// Case-insensitive, partial matching with efficient filtering
  List<Product> searchProducts(String query) {
    if (query.trim().isEmpty) {
      return [];
    }

    final normalizedQuery = query.trim().toLowerCase();

    return products.where((product) {
      final matchesName = product.name.toLowerCase().contains(normalizedQuery);
      final matchesCategory = product.category.toLowerCase().contains(normalizedQuery);

      return matchesName || matchesCategory;
    }).toList();
  }

  /// Get unique categories from products
  List<String> getCategories() {
    return products.map((p) => p.category).toSet().toList()..sort();
  }

  /// Get products by specific category
  List<Product> getProductsByCategory(String category) {
    return products.where((p) => p.category.toLowerCase() == category.toLowerCase()).toList();
  }

  /// Get top-rated products (for suggestions)
  List<Product> getTopRatedProducts({int limit = 5}) {
    final sorted = List<Product>.from(products)..sort((a, b) => b.rating.compareTo(a.rating));
    return sorted.take(limit).toList();
  }

  /// Get recently added products
  List<Product> getRecentProducts({int limit = 5}) {
    final sorted = List<Product>.from(products)..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return sorted.take(limit).toList();
  }
}
