import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../shared/widgets/app_bar_actions.dart';
import '../../../shared/widgets/custom_button.dart';
import '../../../shared/widgets/empty_state_widget.dart';
import '../state/cart_controller.dart';

class CartScreen extends ConsumerWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cartState = ref.watch(cartControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Your cart'),
        actions: const [WishlistCartActions()],
      ),
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: cartState.items.isEmpty
            ? const EmptyStateWidget(
                title: 'Cart is empty',
                message: 'Add pieces you love to start checkout.',
              )
            : Column(
                children: [
                  Expanded(
                    child: ListView.separated(
                      itemCount: cartState.items.length,
                      separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.md),
                      itemBuilder: (context, index) {
                        final item = cartState.items[index];
                        return Container(
                          padding: const EdgeInsets.all(AppSpacing.md),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Row(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: Image.network(
                                  item.product.imageUrl,
                                  height: 70,
                                  width: 70,
                                  fit: BoxFit.cover,
                                ),
                              ),
                              const SizedBox(width: AppSpacing.md),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(item.product.name,
                                        style: Theme.of(context).textTheme.bodyLarge),
                                    const SizedBox(height: 4),
                                    Text('₹${item.product.price.toStringAsFixed(0)}',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyMedium
                                            ?.copyWith(color: AppColors.textMuted)),
                                  ],
                                ),
                              ),
                              Row(
                                children: [
                                  IconButton(
                                    onPressed: () => ref
                                        .read(cartControllerProvider.notifier)
                                        .updateQuantity(item.product, item.quantity - 1),
                                    icon: const Icon(Icons.remove_circle_outline),
                                  ),
                                  Text('${item.quantity}'),
                                  IconButton(
                                    onPressed: () => ref
                                        .read(cartControllerProvider.notifier)
                                        .updateQuantity(item.product, item.quantity + 1),
                                    icon: const Icon(Icons.add_circle_outline),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      children: [
                        _line('Subtotal', cartState.subtotal),
                        _line('Discount', -cartState.discount),
                        const Divider(height: AppSpacing.lg),
                        _line('Total', cartState.total, emphasized: true),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  CustomButton(
                    label: 'Proceed to checkout',
                    onPressed: () {
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        if (!context.mounted) return;
                        context.push('/checkout');
                      });
                    },
                  ),
                ],
              ),
      ),
    );
  }

  Widget _line(String label, double value, {bool emphasized = false}) {
    final textStyle = emphasized ? const TextStyle(fontWeight: FontWeight.w700) : null;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: textStyle),
          Text('₹${value.toStringAsFixed(0)}', style: textStyle),
        ],
      ),
    );
  }
}

