import 'package:flutter_riverpod/flutter_riverpod.dart';

class WishlistController extends StateNotifier<Set<String>> {
  WishlistController() : super(<String>{});

  bool isWishlisted(String productId) => state.contains(productId);

  void toggle(String productId) {
    final updated = {...state};
    if (updated.contains(productId)) {
      updated.remove(productId);
    } else {
      updated.add(productId);
    }
    state = updated;
  }
}

final wishlistControllerProvider = StateNotifierProvider<WishlistController, Set<String>>((ref) {
  return WishlistController();
});

