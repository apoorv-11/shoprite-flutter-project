import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/auth_screen.dart';
import '../../features/auth/state/auth_controller.dart';
import '../../features/account/presentation/account_screen.dart';
import '../../features/account/presentation/address_selection_screen.dart';
import '../../features/cart/presentation/cart_screen.dart';
import '../../features/cart/presentation/checkout_screen.dart';
import '../../features/catalog/presentation/browse_screen.dart';
import '../../features/catalog/presentation/product_detail_screen.dart';
import '../../features/catalog/presentation/search_screen.dart';
import '../../features/wishlist/presentation/wishlist_screen.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authControllerProvider);
  return GoRouter(
    initialLocation: '/browse',
    refreshListenable: _RouterRefreshStream(
      ref.watch(authControllerProvider.notifier).refreshStream,
    ),
    errorPageBuilder: (context, state) => _fadePage(state, const AuthScreen()),
    redirect: (context, state) {
      final isSignedIn = authState.isAuthenticated;
      if (!isSignedIn && state.matchedLocation != '/auth') {
        return '/auth';
      }
      return null;
    },
    routes: [
      GoRoute(
        path: '/auth',
        pageBuilder: (context, state) => _fadePage(state, const AuthScreen()),
      ),
      GoRoute(
        path: '/browse',
        pageBuilder: (context, state) => _fadePage(state, const BrowseScreen()),
      ),
      GoRoute(
        path: '/search',
        pageBuilder: (context, state) {
          final query = state.uri.queryParameters['q'] ?? '';
          return _slidePage(state, SearchScreen(initialQuery: query));
        },
      ),
      GoRoute(
        path: '/product/:id',
        pageBuilder: (context, state) => _slidePage(
          state,
          ProductDetailScreen(productId: state.pathParameters['id'] ?? ''),
        ),
      ),
      GoRoute(
        path: '/cart',
        pageBuilder: (context, state) => _slidePage(state, const CartScreen()),
      ),
      GoRoute(
        path: '/checkout',
        pageBuilder: (context, state) => _slidePage(state, const CheckoutScreen()),
      ),
      GoRoute(
        path: '/account',
        pageBuilder: (context, state) => _fadePage(state, const AccountScreen()),
      ),
      GoRoute(
        path: '/address',
        pageBuilder: (context, state) => _slidePage(state, const AddressSelectionScreen()),
      ),
      GoRoute(
        path: '/wishlist',
        pageBuilder: (context, state) => _slidePage(state, const WishlistScreen()),
      ),
    ],
  );
});

class _RouterRefreshStream extends ChangeNotifier {
  _RouterRefreshStream(this._stream) {
    _subscription = _stream.listen((_) => notifyListeners());
  }

  final Stream<void> _stream;
  late final StreamSubscription<void> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}

CustomTransitionPage<void> _fadePage(GoRouterState state, Widget child) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: child,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      return FadeTransition(
        opacity: CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
        child: child,
      );
    },
  );
}

CustomTransitionPage<void> _slidePage(GoRouterState state, Widget child) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: child,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final offsetAnimation = Tween<Offset>(
        begin: const Offset(0.08, 0),
        end: Offset.zero,
      ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOutCubic));
      return SlideTransition(
        position: offsetAnimation,
        child: FadeTransition(opacity: animation, child: child),
      );
    },
  );
}
