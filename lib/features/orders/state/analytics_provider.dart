import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../domain/analytics_summary.dart';
import '../data/order_repository.dart';
import '../presentation/logic/analytics_aggregator.dart';
import 'order_controller.dart';

final analyticsProvider =
FutureProvider<AnalyticsSummary>((ref) async {

  final repository = ref.watch(orderRepositoryProvider);

  final user = FirebaseAuth.instance.currentUser;

  if (user == null) {
    throw Exception('User not authenticated');
  }

  final orders = await repository.fetchOrders(
    useRemote: true,
    userId: user.uid,
  );

  return AnalyticsAggregator.generate(orders);
});