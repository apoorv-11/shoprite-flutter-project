import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../shared/widgets/app_bar_actions.dart';
import '../../../shared/widgets/custom_button.dart';
import '../../../shared/widgets/empty_state_widget.dart';
import '../../cart/state/checkout_controller.dart';
import '../domain/order.dart';
import '../state/order_controller.dart';

class OrderHistoryScreen extends ConsumerWidget {
  const OrderHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Order history'),
        actions: const [WishlistCartActions()],
      ),
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: const OrderHistorySection(),
      ),
    );
  }
}

class OrderHistorySection extends ConsumerWidget {
  const OrderHistorySection({super.key, this.showTitle = true});

  final bool showTitle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final OrderState orderState = ref.watch(orderControllerProvider);
    final checkoutState = ref.watch(checkoutControllerProvider);
    final orders = orderState.orders.cast<Order>();

    // Debug logging
    print('[OrderHistorySection] isLoading: ${orderState.isLoading}, errorMessage: ${orderState.errorMessage}, orders.length: ${orders.length}');

    if (orderState.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (orderState.errorMessage != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('Error: ${orderState.errorMessage}'),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => ref.read(orderControllerProvider.notifier).loadOrders(),
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    if (orders.isEmpty) {
      return const EmptyStateWidget(
        title: 'No orders yet',
        message: 'Once you checkout, your order trail appears here.',
      );
    }

    ref.listen(checkoutControllerProvider, (previous, next) {
      if (next.errorMessage != null && next.errorMessage != previous?.errorMessage) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(next.errorMessage!)),
        );
      }
    });

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showTitle) Text('Order history', style: Theme.of(context).textTheme.titleLarge),
        if (showTitle) const SizedBox(height: AppSpacing.md),
        Text('Recent orders', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: AppSpacing.md),
        ...orders.map((order) {
          final isPending = order.paymentStatus == PaymentStatus.pending;
          final isFailed = order.paymentStatus == PaymentStatus.failed;
          final isProcessing = checkoutState.isProcessing && checkoutState.processingOrderId == order.id;
          return Container(
            margin: const EdgeInsets.only(bottom: AppSpacing.md),
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Order #${order.id}', style: Theme.of(context).textTheme.bodyLarge),
                const SizedBox(height: 4),
                Text(
                  '${order.items.length} items · ₹${order.totalAmount.toStringAsFixed(0)}',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.textMuted),
                ),
                const SizedBox(height: 4),
                Text(
                  'Placed on ${order.createdAt.day}/${order.createdAt.month}/${order.createdAt.year}',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.textMuted),
                ),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _StatusChip(isPending: isPending, isFailed: isFailed),
                    if (isPending || isFailed)
                      SizedBox(
                        width: 120,
                        child: CustomButton(
                          label: isProcessing ? 'Paying...' : 'Pay now',
                          isLoading: isProcessing,
                          onPressed: checkoutState.isProcessing
                              ? null
                              : () => ref.read(checkoutControllerProvider.notifier).payPendingOrder(order),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          );
        }),
      ],
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.isPending, required this.isFailed});

  final bool isPending;
  final bool isFailed;

  @override
  Widget build(BuildContext context) {
    final color = isFailed
        ? AppColors.error
        : isPending
            ? AppColors.accent
            : AppColors.success;
    final label = isFailed ? 'Payment failed' : (isPending ? 'Payment pending' : 'Paid');
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(color: color),
      ),
    );
  }
}
