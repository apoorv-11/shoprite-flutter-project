import '../../features/catalog/domain/product.dart';

class ProductRankingService {
  List<Product> rank(List<Product> products) {
    // Scores blend quality signals and freshness to surface balanced recommendations.
    final now = DateTime.now();
    final scored = products
        .map((product) => _ScoredProduct(
              product: product,
              score: _scoreFor(product, now),
            ))
        .toList();
    scored.sort((a, b) => b.score.compareTo(a.score));
    return scored.map((e) => e.product).toList();
  }

  double _scoreFor(Product product, DateTime now) {
    final daysOld = now.difference(product.createdAt).inDays.clamp(0, 120);
    final recencyBoost = 1 - (daysOld / 140);
    return (product.rating * 2.2) + (product.popularity / 12) + (recencyBoost * 3);
  }
}

class _ScoredProduct {
  _ScoredProduct({required this.product, required this.score});

  final Product product;
  final double score;
}
