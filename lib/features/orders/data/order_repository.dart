import 'package:cloud_firestore/cloud_firestore.dart' as firestore;

import '../../cart/domain/cart_item.dart';
import '../domain/order.dart' as order_model;
import 'local_order_storage.dart';

class OrderRepository {
  OrderRepository(this._firestore);

  final firestore.FirebaseFirestore _firestore;
  final List<order_model.Order> _localOrders = [];
  String? _currentUserId;

  /// Initialize by loading orders from local storage
  Future<void> initialize(String userId) async {
    if (_currentUserId == userId) {
      return; // Already initialized for this user
    }
    _currentUserId = userId;
    print('[OrderRepository] Initializing for user: $userId');
    final storedOrders = await LocalOrderStorage.loadOrders(userId);
    _localOrders.clear();
    _localOrders.addAll(storedOrders);
    print('[OrderRepository] Initialized with ${_localOrders.length} stored orders');
  }

  Future<List<order_model.Order>> fetchOrders({required bool useRemote, required String userId}) async {
    print('[OrderRepository] fetchOrders called - useRemote: $useRemote, userId: $userId');

    // Initialize local storage if not already done
    if (_currentUserId != userId) {
      await initialize(userId);
    }

    if (!useRemote) {
      print('[OrderRepository] Using local cache, found ${_localOrders.length} orders');
      return List.unmodifiable(_localOrders);
    }

    try {
      print('[OrderRepository] Fetching from Firestore...');
      final snapshot = await _firestore
          .collection('users')
          .doc(userId)
          .collection('orders')
          .orderBy('createdAt', descending: true)
          .get()
          .timeout(const Duration(seconds: 4)); // 4 second timeout for Firestore
      print('[OrderRepository] Firestore query returned ${snapshot.docs.length} documents');

      final orders = snapshot.docs
          .map((doc) {
            print('[OrderRepository] Mapping doc: ${doc.id}');
            return order_model.Order.fromJson(doc.data());
          })
          .toList();

      print('[OrderRepository] Successfully mapped ${orders.length} orders from Firestore');

      // Update local cache with Firestore data
      _localOrders.clear();
      _localOrders.addAll(orders);
      await LocalOrderStorage.saveOrders(userId, orders);

      return orders;
    } catch (e) {
      print('[OrderRepository] Error fetching from Firestore: $e');
      // Fallback to local cache when Firestore is not provisioned.
      print('[OrderRepository] Falling back to local cache, found ${_localOrders.length} orders');
      return List.unmodifiable(_localOrders);
    }
  }

  Future<order_model.Order> placeOrder({
    required bool useRemote,
    required String userId,
    required List<CartItem> items,
    required double totalAmount,
    order_model.PaymentStatus paymentStatus = order_model.PaymentStatus.pending,
    String? paymentId,
  }) async {
    // Initialize if needed
    if (_currentUserId != userId) {
      await initialize(userId);
    }

    final order = order_model.Order(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      items: items,
      totalAmount: totalAmount,
      createdAt: DateTime.now(),
      paymentStatus: paymentStatus,
      paymentId: paymentId,
    );

    if (useRemote) {
      try {
        await _firestore
            .collection('users')
            .doc(userId)
            .collection('orders')
            .doc(order.id)
            .set(order.toJson());
        print('[OrderRepository] Order saved to Firestore: ${order.id}');
      } catch (e) {
        print('[OrderRepository] Failed to save to Firestore: $e, using local only');
      }
    }

    // Always save to local storage
    _localOrders.insert(0, order);
    await LocalOrderStorage.addOrder(userId, order);

    return order;
  }

  Future<void> updatePaymentStatus({
    required bool useRemote,
    required String userId,
    required String orderId,
    required order_model.PaymentStatus status,
    String? paymentId,
  }) async {
    // Initialize if needed
    if (_currentUserId != userId) {
      await initialize(userId);
    }

    if (useRemote) {
      try {
        await _firestore
            .collection('users')
            .doc(userId)
            .collection('orders')
            .doc(orderId)
            .update({
              'paymentStatus': status.name,
              if (paymentId != null) 'paymentId': paymentId,
            });
        print('[OrderRepository] Payment status updated in Firestore: $orderId');
      } catch (e) {
        print('[OrderRepository] Failed to update Firestore: $e, updating local only');
      }
    }

    // Update local storage
    final index = _localOrders.indexWhere((order) => order.id == orderId);
    if (index != -1) {
      final current = _localOrders[index];
      final updated = order_model.Order(
        id: current.id,
        items: current.items,
        totalAmount: current.totalAmount,
        createdAt: current.createdAt,
        paymentStatus: status,
        paymentId: paymentId ?? current.paymentId,
      );
      _localOrders[index] = updated;
      await LocalOrderStorage.updateOrder(userId, updated);
    }
  }
}
