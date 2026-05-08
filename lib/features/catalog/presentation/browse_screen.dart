import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/network_status.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../shared/widgets/app_bar_actions.dart';
import '../../../shared/widgets/empty_state_widget.dart';
import '../../../shared/widgets/product_card.dart';
import '../../../shared/widgets/section_header.dart';
import '../../cart/state/cart_controller.dart';
import '../../recent/state/recently_viewed_controller.dart';
import '../../wishlist/state/wishlist_controller.dart';
import '../state/catalog_controller.dart';
import 'widgets/browse_search_bar.dart';

class BrowseScreen extends ConsumerWidget {
  const BrowseScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final catalogState = ref.watch(catalogControllerProvider);
    final networkStatus = ref.watch(networkStatusProvider).value ?? NetworkStatus.online;
    final wishlist = ref.watch(wishlistControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('ShopRite'),
        actions: [
          IconButton(
            onPressed: () => context.push('/account'),
            icon: const Icon(Icons.person_outline),
          ),
          const WishlistCartActions(),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => ref.read(catalogControllerProvider.notifier).loadProducts(),
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: [
              // Search bar
              const BrowseSearchBar(),
              const SizedBox(height: AppSpacing.lg),
              _HeroBanner(networkStatus: networkStatus),
              const SizedBox(height: AppSpacing.lg),
              SectionHeader(
                title: 'Curated for you',
                actionLabel: 'Account',
                onAction: () => context.push('/account'),
              ),
              if (catalogState.recommended.isEmpty && !catalogState.isLoading)
                const EmptyStateWidget(
                  title: 'No highlights yet',
                  message: 'Your recommendations will appear once items land.',
                )
              else
                SizedBox(
                  height: 190,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: catalogState.recommended.length,
                    separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.md),
                    itemBuilder: (context, index) {
                      final product = catalogState.recommended[index];
                      return SizedBox(
                        width: 170,
                        child: ProductCard(
                          product: product,
                          isWishlisted: wishlist.contains(product.id),
                          onTap: () {
                            ref.read(recentlyViewedProvider.notifier).push(product.id);
                            context.push('/product/${product.id}');
                          },
                          onAddToCart: () => ref.read(cartControllerProvider.notifier).add(product),
                          onToggleWishlist: () => ref.read(wishlistControllerProvider.notifier).toggle(product.id),
                        ),
                      );
                    },
                  ),
                ),
              const SizedBox(height: AppSpacing.lg),
              SectionHeader(title: 'Browse by category'),
              SizedBox(
                height: 44,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: catalogState.categories.length,
                  separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.sm),
                  itemBuilder: (context, index) {
                    final category = catalogState.categories[index];
                    return ChoiceChip(
                      label: Text(category),
                      selected: category == catalogState.activeCategory,
                      onSelected: (_) => ref
                          .read(catalogControllerProvider.notifier)
                          .filterByCategory(category),
                    );
                  },
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              SectionHeader(title: 'All picks'),
              if (catalogState.isLoading)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: AppSpacing.xl),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (catalogState.filtered.isEmpty)
                EmptyStateWidget(
                  title: 'No products found',
                  message: 'Try another category or refresh the catalog.',
                  actionLabel: 'Refresh',
                  onAction: () => ref.read(catalogControllerProvider.notifier).loadProducts(),
                )
              else
                LayoutBuilder(
                  builder: (context, constraints) {
                    final columns = constraints.maxWidth > 900
                        ? 4
                        : constraints.maxWidth > 600
                            ? 3
                            : 2;
                    return GridView.builder(
                      physics: const NeverScrollableScrollPhysics(),
                      shrinkWrap: true,
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: columns,
                        mainAxisSpacing: AppSpacing.md,
                        crossAxisSpacing: AppSpacing.md,
                        childAspectRatio: 0.68,
                      ),
                      itemCount: catalogState.filtered.length,
                      itemBuilder: (context, index) {
                        final product = catalogState.filtered[index];
                        return ProductCard(
                          product: product,
                          isWishlisted: wishlist.contains(product.id),
                          onTap: () {
                            ref.read(recentlyViewedProvider.notifier).push(product.id);
                            context.push('/product/${product.id}');
                          },
                          onAddToCart: () => ref.read(cartControllerProvider.notifier).add(product),
                          onToggleWishlist: () => ref.read(wishlistControllerProvider.notifier).toggle(product.id),
                        );
                      },
                    );
                  },
                ),
              const SizedBox(height: AppSpacing.lg),
              SectionHeader(
                title: 'Recently viewed',
              ),
              Consumer(
                builder: (context, ref, child) {
                  final recentIds = ref.watch(recentlyViewedProvider);
                  final recentProducts = catalogState.products
                      .where((product) => recentIds.contains(product.id))
                      .toList();
                  if (recentProducts.isEmpty) {
                    return const EmptyStateWidget(
                      title: 'No recent views',
                      message: 'Products you explore will show up here.',
                    );
                  }
                  return SizedBox(
                    height: 170,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: recentProducts.length,
                      separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.md),
                      itemBuilder: (context, index) {
                        final product = recentProducts[index];
                        return SizedBox(
                          width: 150,
                          child: ProductCard(
                            product: product,
                            isWishlisted: wishlist.contains(product.id),
                            onTap: () {
                              ref.read(recentlyViewedProvider.notifier).push(product.id);
                              context.push('/product/${product.id}');
                            },
                            onAddToCart: () => ref.read(cartControllerProvider.notifier).add(product),
                            onToggleWishlist: () => ref.read(wishlistControllerProvider.notifier).toggle(product.id),
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
              const SizedBox(height: AppSpacing.lg),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeroBanner extends StatelessWidget {
  const _HeroBanner({required this.networkStatus});

  final NetworkStatus networkStatus;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: AppColors.heroGradient,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Breathe into summer.', style: Theme.of(context).textTheme.labelLarge?.copyWith(color: Colors.white70)),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Soft fabrics, clean fits, made for slower days.',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(color: Colors.white),
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text('Starts at ₹599', style: Theme.of(context).textTheme.labelLarge),
              ),
              const SizedBox(width: AppSpacing.md),
              if (networkStatus == NetworkStatus.offline)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    'Offline mode',
                    style: Theme.of(context)
                        .textTheme
                        .labelLarge
                        ?.copyWith(color: Colors.white),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

