import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../shared/widgets/product_card.dart';
import '../../cart/state/cart_controller.dart';
import '../../recent/state/recently_viewed_controller.dart';
import '../../wishlist/state/wishlist_controller.dart';
import '../domain/product.dart';
import '../state/search_controller.dart';
import 'widgets/search_widgets.dart';

/// Dedicated search screen with full search functionality
class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({
    this.initialQuery = '',
    super.key,
  });

  final String initialQuery;

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  late FocusNode _focusNode;

  @override
  void initState() {
    super.initState();
    _focusNode = FocusNode();
    // Set initial query if provided
    if (widget.initialQuery.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref.read(searchProvider.notifier).updateQuery(widget.initialQuery);
      });
    }
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final searchState = ref.watch(searchProvider);
    final currentQuery = ref.watch(searchQueryProvider);
    final wishlist = ref.watch(wishlistControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Search Products'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Search input
            Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: SearchInput(
                hintText: 'Search by name or category',
                autofocus: true,
                onChanged: (query) {
                  ref.read(searchProvider.notifier).updateQuery(query);
                },
                onClear: () {
                  ref.read(searchProvider.notifier).clearSearch();
                },
              ),
            ),
            // Search results or suggestions
            Expanded(
              child: searchState.when(
                loading: () => const SearchLoadingState(),
                error: (error, stackTrace) => SearchErrorState(
                  error: error.toString(),
                  onRetry: () {
                    if (currentQuery.isNotEmpty) {
                      ref.read(searchProvider.notifier).updateQuery(currentQuery);
                    }
                  },
                ),
                data: (products) {
                  if (currentQuery.trim().isEmpty) {
                    return _buildSuggestionsSection(context, ref, wishlist.toList());
                  }

                  if (products.isEmpty) {
                    return SearchEmptyState(
                      query: currentQuery,
                      onClear: () {
                        ref.read(searchProvider.notifier).clearSearch();
                      },
                    );
                  }

                  return _buildSearchResults(context, products, wishlist.toList(), ref);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Build suggestions section (top-rated and recent products)
  Widget _buildSuggestionsSection(
    BuildContext context,
    WidgetRef ref,
    List<String> wishlist,
  ) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top Rated
          Text(
            'Top Rated',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: AppColors.textStrong,
                  fontWeight: FontWeight.bold,
                ),
          ),
           const SizedBox(height: AppSpacing.md),
           ref.watch(searchSuggestionsProvider).when(
                 loading: () => const Center(child: CircularProgressIndicator()),
                 error: (error, stackTrace) => Center(
                   child: Text('Error loading suggestions: $error'),
                 ),
                 data: (suggestions) {
                  if (suggestions.isEmpty) {
                    return const Center(
                      child: Text('No suggestions available'),
                    );
                  }

                  return SizedBox(
                    height: 190,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: suggestions.length,
                      separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.md),
                      itemBuilder: (context, index) {
                        final product = suggestions[index];
                        return SizedBox(
                          width: 170,
                          child: ProductCard(
                            product: product,
                            isWishlisted: wishlist.contains(product.id),
                            onTap: () {
                              ref.read(recentlyViewedProvider.notifier).push(product.id);
                              context.push('/product/${product.id}');
                            },
                            onAddToCart: () =>
                                ref.read(cartControllerProvider.notifier).add(product),
                            onToggleWishlist: () =>
                                ref.read(wishlistControllerProvider.notifier).toggle(product.id),
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
          const SizedBox(height: AppSpacing.xl),
          // Recently Added
          Text(
            'Recently Added',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: AppColors.textStrong,
                  fontWeight: FontWeight.bold,
                ),
          ),
           const SizedBox(height: AppSpacing.md),
           ref.watch(recentSearchProductsProvider).when(
                 loading: () => const Center(child: CircularProgressIndicator()),
                 error: (error, stackTrace) => Center(
                   child: Text('Error loading recent: $error'),
                 ),
                 data: (recent) {
                  if (recent.isEmpty) {
                    return const Center(
                      child: Text('No recent products'),
                    );
                  }

                  return SizedBox(
                    height: 190,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: recent.length,
                      separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.md),
                      itemBuilder: (context, index) {
                        final product = recent[index];
                        return SizedBox(
                          width: 170,
                          child: ProductCard(
                            product: product,
                            isWishlisted: wishlist.contains(product.id),
                            onTap: () {
                              ref.read(recentlyViewedProvider.notifier).push(product.id);
                              context.push('/product/${product.id}');
                            },
                            onAddToCart: () =>
                                ref.read(cartControllerProvider.notifier).add(product),
                            onToggleWishlist: () =>
                                ref.read(wishlistControllerProvider.notifier).toggle(product.id),
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
        ],
      ),
    );
  }

  /// Build grid of search results
  Widget _buildSearchResults(
    BuildContext context,
    List<Product> products,
    List<String> wishlist,
    WidgetRef ref,
  ) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth > 900
            ? 4
            : constraints.maxWidth > 600
                ? 3
                : 2;

        return GridView.builder(
          padding: const EdgeInsets.all(AppSpacing.lg),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            mainAxisSpacing: AppSpacing.md,
            crossAxisSpacing: AppSpacing.md,
            childAspectRatio: 0.68,
          ),
          itemCount: products.length,
          itemBuilder: (context, index) {
            final product = products[index];
            return ProductCard(
              product: product,
              isWishlisted: wishlist.contains(product.id),
              onTap: () {
                ref.read(recentlyViewedProvider.notifier).push(product.id);
                context.push('/product/${product.id}');
              },
              onAddToCart: () => ref.read(cartControllerProvider.notifier).add(product),
              onToggleWishlist: () =>
                  ref.read(wishlistControllerProvider.notifier).toggle(product.id),
            );
          },
        );
      },
    );
  }
}
