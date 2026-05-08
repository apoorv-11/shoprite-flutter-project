import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/cart_item.dart';
import '../../catalog/domain/product.dart';
import '../domain/coupon.dart';

class CartState {
  const CartState({
    required this.items,
    required this.activeCoupon,
  });

  final List<CartItem> items;
  final Coupon? activeCoupon;

  double get subtotal => items.fold(0, (sum, item) => sum + item.totalPrice);

  double get discount {
    if (activeCoupon == null) return 0;
    if (subtotal < activeCoupon!.minCartValue) return 0;
    return subtotal * (activeCoupon!.discountPercent / 100);
  }

  double get total => subtotal - discount;

  CartState copyWith({List<CartItem>? items, Coupon? activeCoupon}) {
    return CartState(
      items: items ?? this.items,
      activeCoupon: activeCoupon,
    );
  }
}

final cartControllerProvider = StateNotifierProvider<CartController, CartState>((ref) {
  return CartController();
});

class CartController extends StateNotifier<CartState> {
  CartController() : super(const CartState(items: [], activeCoupon: null));

  void add(Product product) {
    final updated = [...state.items];
    final index = updated.indexWhere((item) => item.product.id == product.id);
    if (index == -1) {
      updated.add(CartItem(product: product, quantity: 1));
    } else {
      updated[index] = updated[index].copyWith(
        quantity: updated[index].quantity + 1,
      );
    }
    state = state.copyWith(items: updated);
  }

  void remove(Product product) {
    final updated = state.items.where((item) => item.product.id != product.id).toList();
    state = state.copyWith(items: updated);
  }

  void updateQuantity(Product product, int quantity) {
    if (quantity <= 0) {
      remove(product);
      return;
    }
    final updated = [...state.items];
    final index = updated.indexWhere((item) => item.product.id == product.id);
    if (index != -1) {
      updated[index] = updated[index].copyWith(quantity: quantity);
    }
    state = state.copyWith(items: updated);
  }

  void applyCoupon(Coupon coupon) {
    state = state.copyWith(activeCoupon: coupon);
  }

  void clear() {
    state = const CartState(items: [], activeCoupon: null);
  }
}

