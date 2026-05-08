import 'package:cloud_firestore/cloud_firestore.dart' as firestore;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/firebase/firebase_providers.dart';
import '../../../core/network/network_status.dart';
import '../../auth/state/auth_controller.dart';
import '../../cart/domain/cart_item.dart';
import '../data/order_repository.dart';
import '../domain/order.dart' as order_model;
import '../state/analytics_provider.dart';

class OrderState {
  const OrderState({
    required this.orders,
    required this.isLoading,
    required this.isPlacing,
    required this.errorMessage,
  });

  final List<order_model.Order> orders;
  final bool isLoading;
  final bool isPlacing;
  final String? errorMessage;

  OrderState copyWith({
    List<order_model.Order>? orders,
    bool? isLoading,
    bool? isPlacing,
    String? errorMessage,
  }) {
    return OrderState(
      orders: orders ?? this.orders,
      isLoading: isLoading ?? this.isLoading,
      isPlacing: isPlacing ?? this.isPlacing,
      errorMessage: errorMessage,
    );
  }
}

final orderRepositoryProvider = Provider<OrderRepository>((ref) {
  return OrderRepository(firestore.FirebaseFirestore.instance);
});

final orderControllerProvider = StateNotifierProvider<OrderController, OrderState>((ref) {
  return OrderController(
    ref: ref,
    repository: ref.read(orderRepositoryProvider),
    firebaseReady: ref.read(firebaseReadyProvider),
    networkStatus: ref.read(networkStatusProvider).value ?? NetworkStatus.online,
    authState: ref.read(authControllerProvider),
  );
});

final orderProvider = orderControllerProvider;

class OrderController extends StateNotifier<OrderState> {
  OrderController({
    required this.ref,
    required this.repository,
    required this.firebaseReady,
    required this.networkStatus,
    required this.authState,
  }) : super(const OrderState(orders: [], isLoading: false, isPlacing: false, errorMessage: null));

  final Ref ref;
  final OrderRepository repository;
  final bool firebaseReady;
  final NetworkStatus networkStatus;
  final AuthState authState;

  Future<void> loadOrders({String? userId}) async {
    final finalUserId = userId ?? authState.user?.id ?? 'local';
    print('[OrderController] loadOrders() called - userId: $finalUserId, firebaseReady: $firebaseReady, networkStatus: $networkStatus');
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      print('[OrderController] Initializing repository for userId: $finalUserId');
      // Initialize repository with user ID (loads from local storage)
      await repository.initialize(finalUserId);

      print('[OrderController] Fetching orders for userId: $finalUserId');
      final useRemote = firebaseReady && networkStatus == NetworkStatus.online;
      print('[OrderController] useRemote: $useRemote');

      final Future<List<order_model.Order>> fetchFuture =
          repository.fetchOrders(useRemote: useRemote, userId: finalUserId);

      // Add a timeout of 5 seconds for Firestore queries
      final orders = await fetchFuture.timeout(
        const Duration(seconds: 5),
        onTimeout: () {
          print('[OrderController] Firestore query timed out, using what we have');
          return state.orders; // Return the existing orders if timeout
        },
      );

      print('[OrderController] Fetched ${orders.length} orders');
      final nextOrders = orders.isEmpty && state.orders.isNotEmpty ? state.orders : orders;
      state = state.copyWith(orders: nextOrders, isLoading: false);
      print('[OrderController] Orders loaded successfully. Total orders: ${state.orders.length}');
    } catch (e) {
      print('[OrderController] Error loading orders: $e');
      // If there's an error, show the cached orders instead of an error message
      if (state.orders.isNotEmpty) {
        state = state.copyWith(isLoading: false, errorMessage: null);
      } else {
        state = state.copyWith(isLoading: false, errorMessage: 'Unable to load orders.');
      }
    }
  }

  Future<order_model.Order?> placeOrder({
    required List<CartItem> items,
    required double totalAmount,
    order_model.PaymentStatus paymentStatus = order_model.PaymentStatus.pending,
    String? paymentId,
  }) async {
    state = state.copyWith(isPlacing: true, errorMessage: null);
    try {
      final userId = authState.user?.id ?? 'local';
      final useRemote = firebaseReady && networkStatus == NetworkStatus.online;
      final order = await repository.placeOrder(
        useRemote: useRemote,
        userId: userId,
        items: items,
        totalAmount: totalAmount,
        paymentStatus: paymentStatus,
        paymentId: paymentId,
      );
      state = state.copyWith(
        orders: [order, ...state.orders],
        isPlacing: false,
      );
      ref.invalidate(analyticsProvider);
      return order;
    } catch (_) {
      state = state.copyWith(isPlacing: false, errorMessage: 'Order placement failed.');
      return null;
    }
  }

  Future<void> markOrderPaid(order_model.Order order, {String? paymentId}) async {
    state = state.copyWith(isPlacing: true, errorMessage: null);
    try {
      final userId = authState.user?.id ?? 'local';
      final useRemote = firebaseReady && networkStatus == NetworkStatus.online;
      await repository.updatePaymentStatus(
        useRemote: useRemote,
        userId: userId,
        orderId: order.id,
        status: order_model.PaymentStatus.paid,
        paymentId: paymentId,
      );
      final updated = order_model.Order(
        id: order.id,
        items: order.items,
        totalAmount: order.totalAmount,
        createdAt: order.createdAt,
        paymentStatus: order_model.PaymentStatus.paid,
        paymentId: paymentId ?? order.paymentId,
      );
      state = state.copyWith(
        orders: [updated, ...state.orders.where((item) => item.id != order.id)],
        isPlacing: false,
      );
      ref.invalidate(analyticsProvider);
    } catch (_) {
      state = state.copyWith(isPlacing: false, errorMessage: 'Payment update failed.');
    }
  }
}
