import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../shared/widgets/app_bar_actions.dart';
import '../../../shared/widgets/custom_button.dart';
import '../../cart/state/cart_controller.dart';
import '../../recent/state/recently_viewed_controller.dart';
import '../../wishlist/state/wishlist_controller.dart';
import '../state/catalog_controller.dart';

class ProductDetailScreen extends ConsumerWidget {
  const ProductDetailScreen({super.key, required this.productId});

  final String productId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final catalog = ref.watch(catalogControllerProvider);
    final product = ref.watch(catalogControllerProvider.notifier).findById(productId);
    final isWishlisted = ref.watch(wishlistControllerProvider).contains(productId);

    if (product == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Product unavailable.')),
      );
    }

    // Defer provider state change to after widget tree build completes
    // (Riverpod doesn't allow provider mutations during build)
    Future.microtask(() {
      ref.read(recentlyViewedProvider.notifier).push(productId);
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('Product detail'),
        actions: [
          WishlistCartActions(
            wishlistIcon: isWishlisted ? Icons.favorite : Icons.favorite_border,
            onWishlistPressed: () => ref.read(wishlistControllerProvider.notifier).toggle(productId),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: Image.network(product.imageUrl, height: 320, fit: BoxFit.cover),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(product.name, style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: AppSpacing.sm),
          Text(
            product.category.toUpperCase(),
            style: Theme.of(context)
                .textTheme
                .labelSmall
                ?.copyWith(color: AppColors.textMuted),
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Text('₹${product.price.toStringAsFixed(0)}',
                  style: Theme.of(context).textTheme.displaySmall),
              const SizedBox(width: AppSpacing.md),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.star, size: 14, color: AppColors.accent),
                    const SizedBox(width: 4),
                    Text(
                      product.rating.toStringAsFixed(1),
                      style: Theme.of(context).textTheme.labelLarge,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            'Cut from breathable blends and finished with subtle detailing, this piece anchors a modern wardrobe without effort.',
            style: Theme.of(context)
                .textTheme
                .bodyLarge
                ?.copyWith(color: AppColors.textMuted),
          ),
          const SizedBox(height: AppSpacing.xl),
          CustomButton(
            label: 'Add to cart',
            onPressed: () {
              ref.read(cartControllerProvider.notifier).add(product);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Added to cart.')),
              );
            },
          ),
          const SizedBox(height: AppSpacing.md),
          CustomButton(
            label: 'Buy now',
            isOutlined: true,
            onPressed: () {
              ref.read(cartControllerProvider.notifier).add(product);
              context.push('/checkout');
            },
          ),
          const SizedBox(height: AppSpacing.xl),
          if (catalog.recommended.isNotEmpty)
            Text('You might also like', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: AppSpacing.md),
          if (catalog.recommended.isNotEmpty)
            SizedBox(
              height: 160,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: catalog.recommended.length,
                separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.md),
                itemBuilder: (context, index) {
                  final related = catalog.recommended[index];
                  return InkWell(
                    onTap: () => context.push('/product/${related.id}'),
                    child: Container(
                      width: 140,
                      padding: const EdgeInsets.all(AppSpacing.sm),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Image.network(related.imageUrl, fit: BoxFit.cover, width: double.infinity),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Text(
                            related.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

