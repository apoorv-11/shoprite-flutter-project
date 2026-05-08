import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../shared/widgets/app_bar_actions.dart';
import '../../../shared/widgets/custom_button.dart';
import '../../../shared/widgets/empty_state_widget.dart';
import '../../account/state/address_controller.dart';
import '../../orders/domain/order.dart' as order_model;
import '../../orders/state/order_controller.dart';
import '../domain/coupon.dart';
import '../state/cart_controller.dart';
import '../state/checkout_controller.dart';

class CheckoutScreen extends ConsumerStatefulWidget {
  const CheckoutScreen({super.key});

  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {
  final _couponController = TextEditingController();
  bool _orderPlaced = false;
  String? _placedOrderId;
  order_model.PaymentStatus? _placedPaymentStatus;
  String? _placedPaymentId;

  final List<Coupon> _coupons = const [
    Coupon(code: 'RITE10', discountPercent: 10, minCartValue: 1200),
    Coupon(code: 'FRESH15', discountPercent: 15, minCartValue: 2000),
  ];

  @override
  void dispose() {
    _couponController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cartState = ref.watch(cartControllerProvider);
    final orderState = ref.watch(orderControllerProvider);
    final checkoutState = ref.watch(checkoutControllerProvider);
    final addressState = ref.watch(addressControllerProvider);
    final selectedAddress = addressState.selectedAddress;

    ref.listen(checkoutControllerProvider, (previous, next) {
      if (next.errorMessage != null && next.errorMessage != previous?.errorMessage) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(next.errorMessage!)),
        );
      }
    });

    ref.listen(orderControllerProvider, (previous, next) {
      if (next.errorMessage != null && next.errorMessage != previous?.errorMessage) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(next.errorMessage!)),
        );
      }
    });

    if (_orderPlaced) {
      final wasPaid = _placedPaymentStatus == order_model.PaymentStatus.paid;
      return Scaffold(
        appBar: AppBar(
          title: const Text('Checkout'),
          actions: const [WishlistCartActions()],
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.check_circle, color: AppColors.success, size: 72),
                const SizedBox(height: AppSpacing.md),
                Text(wasPaid ? 'Payment successful' : 'Order placed',
                    style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  wasPaid
                      ? 'Payment received. Your order is being prepared.'
                      : 'Payment is pending. You can pay later from your account.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.textMuted),
                ),
                if (_placedOrderId != null) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'Order #$_placedOrderId',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.textMuted),
                  ),
                ],
                if (_placedPaymentId?.isNotEmpty == true) ...[
                  const SizedBox(height: 4),
                  Text(
                    'Payment ID: $_placedPaymentId',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.textMuted),
                  ),
                ],
                const SizedBox(height: AppSpacing.lg),
                CustomButton(
                  label: 'View order history',
                  onPressed: () => context.go('/account'),
                ),
                const SizedBox(height: AppSpacing.sm),
                CustomButton(
                  label: 'Continue shopping',
                  isOutlined: true,
                  onPressed: () => context.go('/browse'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (cartState.items.isEmpty) {
      return const Scaffold(
        body: EmptyStateWidget(
          title: 'Cart is empty',
          message: 'Add items before checking out.',
        ),
      );
    }

    final isBusy = checkoutState.isProcessing || orderState.isPlacing;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Checkout'),
        actions: const [WishlistCartActions()],
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          Text('Delivery details', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: AppSpacing.md),
          if (selectedAddress == null)
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('No address selected', style: Theme.of(context).textTheme.titleSmall),
                  const SizedBox(height: 6),
                  Text(
                    'Add a delivery address now or keep it pending for later.',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.textMuted),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  TextButton(
                    onPressed: () => context.push('/address'),
                    child: const Text('Add address'),
                  ),
                ],
              ),
            )
          else
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(selectedAddress.label, style: Theme.of(context).textTheme.titleSmall),
                      TextButton(
                        onPressed: () => context.push('/address'),
                        child: const Text('Change'),
                      ),
                    ],
                  ),
                  Text(selectedAddress.recipientName, style: Theme.of(context).textTheme.bodyLarge),
                  const SizedBox(height: 4),
                  Text(
                    selectedAddress.fullAddress,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.textMuted),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    selectedAddress.phone,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.textMuted),
                  ),
                ],
              ),
            ),
          const SizedBox(height: AppSpacing.lg),
          Text('Apply a coupon', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _couponController,
                  decoration: const InputDecoration(hintText: 'Enter code'),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              SizedBox(
                width: 120,
                child: CustomButton(
                  label: 'Apply',
                  onPressed: () {
                    final code = _couponController.text.trim().toUpperCase();
                    final coupon = _coupons.firstWhere(
                      (item) => item.code == code,
                      orElse: () => const Coupon(code: '', discountPercent: 0, minCartValue: 999999),
                    );
                    if (coupon.code.isEmpty) {
                      ScaffoldMessenger.of(context)
                          .showSnackBar(const SnackBar(content: Text('Invalid coupon.')));
                      return;
                    }
                    if (cartState.subtotal < coupon.minCartValue) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Cart must be ₹${coupon.minCartValue.toStringAsFixed(0)} to apply.'),
                        ),
                      );
                      return;
                    }
                    ref.read(cartControllerProvider.notifier).applyCoupon(coupon);
                    ScaffoldMessenger.of(context)
                        .showSnackBar(SnackBar(content: Text('${coupon.code} applied.')));
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Text('Payment option', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: AppSpacing.sm),
          Container(
            padding: const EdgeInsets.all(AppSpacing.sm),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              children: [
                RadioListTile<PaymentOption>(
                  value: PaymentOption.payNow,
                  groupValue: checkoutState.paymentOption,
                  title: const Text('Pay now'),
                  subtitle: const Text('Complete payment with Razorpay'),
                  onChanged: (value) {
                    if (value != null) {
                      ref.read(checkoutControllerProvider.notifier).selectPaymentOption(value);
                    }
                  },
                ),
                RadioListTile<PaymentOption>(
                  value: PaymentOption.payLater,
                  groupValue: checkoutState.paymentOption,
                  title: const Text('Pay later'),
                  subtitle: const Text('Place order and pay from your account'),
                  onChanged: (value) {
                    if (value != null) {
                      ref.read(checkoutControllerProvider.notifier).selectPaymentOption(value);
                    }
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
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
                if (isBusy)
                  const Padding(
                    padding: EdgeInsets.only(top: AppSpacing.md),
                    child: LinearProgressIndicator(),
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          CustomButton(
            label: isBusy
                ? 'Processing...'
                : checkoutState.paymentOption == PaymentOption.payNow
                    ? 'Pay & place order'
                    : 'Place order',
            isLoading: isBusy,
            onPressed: isBusy
                ? null
                : () async {
                    if (selectedAddress == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Placing order without an address.')),
                      );
                    }
                    final order = await ref.read(checkoutControllerProvider.notifier).placeOrder(
                          items: cartState.items,
                          totalAmount: cartState.total,
                        );
                    if (order != null && context.mounted) {
                      // Defer state changes to after current frame completes
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        ref.read(cartControllerProvider.notifier).clear();
                        setState(() {
                          _placedOrderId = order.id;
                          _placedPaymentStatus = order.paymentStatus;
                          _placedPaymentId = order.paymentId;
                          _orderPlaced = true;
                        });
                      });
                    }
                  },
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            'Secure checkout is available in offline mode. Orders sync when you reconnect.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.textMuted),
          ),
        ],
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

