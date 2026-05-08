import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../shared/widgets/app_bar_actions.dart';
import '../../../shared/widgets/empty_state_widget.dart';
import '../../../shared/widgets/product_card.dart';
import '../../cart/state/cart_controller.dart';
import '../../recent/state/recently_viewed_controller.dart';
import '../../wishlist/state/wishlist_controller.dart';
import '../../catalog/state/catalog_controller.dart';

class WishlistScreen extends ConsumerWidget {
  const WishlistScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wishlistIds = ref.watch(wishlistControllerProvider);
    final catalog = ref.watch(catalogControllerProvider);
    final products = catalog.products.where((product) => wishlistIds.contains(product.id)).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Wishlist'),
        actions: const [WishlistCartActions()],
      ),
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: products.isEmpty
            ? const EmptyStateWidget(
                title: 'No favorites yet',
                message: 'Save products you want to revisit later.',
              )
            : GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: AppSpacing.md,
                  crossAxisSpacing: AppSpacing.md,
                  childAspectRatio: 0.7,
                ),
                itemCount: products.length,
                itemBuilder: (context, index) {
                  final product = products[index];
                  return ProductCard(
                    product: product,
                    isWishlisted: wishlistIds.contains(product.id),
                    onTap: () {
                      ref.read(recentlyViewedProvider.notifier).push(product.id);
                      context.push('/product/${product.id}');
                    },
                    onAddToCart: () => ref.read(cartControllerProvider.notifier).add(product),
                    onToggleWishlist: () => ref.read(wishlistControllerProvider.notifier).toggle(product.id),
                  );
                },
              ),
      ),
    );
  }
}
