import 'package:flutter_riverpod/flutter_riverpod.dart';

class RecentlyViewedController extends StateNotifier<List<String>> {
  RecentlyViewedController() : super(const []);

  void push(String productId) {
    final updated = [productId, ...state.where((id) => id != productId)];
    state = updated.take(6).toList();
  }
}

final recentlyViewedProvider = StateNotifierProvider<RecentlyViewedController, List<String>>((ref) {
  return RecentlyViewedController();
});

