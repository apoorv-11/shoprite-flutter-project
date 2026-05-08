import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/logic/product_ranking.dart';
import '../domain/product.dart';
import 'firestore_product_data_source.dart';
import 'local_product_data_source.dart';

class ProductRepository {
  ProductRepository({
    required this.firestoreSource,
    required this.localSource,
    required this.rankingService,
  });

  final FirestoreProductDataSource firestoreSource;
  final LocalProductDataSource localSource;
  final ProductRankingService rankingService;

  Future<List<Product>> fetchProducts({required bool useRemote}) async {
    if (!useRemote) {
      return localSource.fetchSeedProducts();
    }
    try {
      final remoteProducts = await firestoreSource.fetchProducts();
      if (remoteProducts.isEmpty) {
        return localSource.fetchSeedProducts();
      }
      return remoteProducts;
    } on FirebaseException {
      return localSource.fetchSeedProducts();
    } catch (_) {
      return localSource.fetchSeedProducts();
    }
  }

  List<Product> rankedProducts(List<Product> products) {
    return rankingService.rank(products);
  }
}
