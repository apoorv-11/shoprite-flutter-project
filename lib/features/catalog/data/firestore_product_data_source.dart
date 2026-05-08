import 'package:cloud_firestore/cloud_firestore.dart';

import '../domain/product.dart';

class FirestoreProductDataSource {
  FirestoreProductDataSource(this._firestore);

  final FirebaseFirestore _firestore;

  Future<List<Product>> fetchProducts() async {
    // Firestore collection: products
    final snapshot = await _firestore.collection('products').get();
    return snapshot.docs
        .map((doc) => Product.fromJson(doc.data()))
        .toList();
  }
}

