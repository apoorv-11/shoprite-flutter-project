import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/payments/razorpay_provider.dart';
import '../../../core/payments/razorpay_service.dart';
import '../../orders/domain/order.dart' as order_model;
import '../../orders/state/order_controller.dart';
import '../domain/cart_item.dart';

enum PaymentOption {
  payNow,
  payLater,
}

class CheckoutState {
  const CheckoutState({
    required this.paymentOption,
    required this.isProcessing,
    required this.errorMessage,
    required this.processingOrderId,
  });

  final PaymentOption paymentOption;
  final bool isProcessing;
  final String? errorMessage;
  final String? processingOrderId;

  CheckoutState copyWith({
    PaymentOption? paymentOption,
    bool? isProcessing,
    String? errorMessage,
    String? processingOrderId,
  }) {
    return CheckoutState(
      paymentOption: paymentOption ?? this.paymentOption,
      isProcessing: isProcessing ?? this.isProcessing,
      errorMessage: errorMessage,
      processingOrderId: processingOrderId,
    );
  }
}

final checkoutControllerProvider = StateNotifierProvider<CheckoutController, CheckoutState>((ref) {
  return CheckoutController(
    razorpayService: ref.read(razorpayServiceProvider),
    orderController: ref.read(orderControllerProvider.notifier),
  );
});

class CheckoutController extends StateNotifier<CheckoutState> {
  CheckoutController({
    required this.razorpayService,
    required this.orderController,
  }) : super(const CheckoutState(
          paymentOption: PaymentOption.payLater,
          isProcessing: false,
          errorMessage: null,
          processingOrderId: null,
        ));

  final RazorpayService razorpayService;
  final OrderController orderController;

  void selectPaymentOption(PaymentOption option) {
    state = state.copyWith(paymentOption: option, errorMessage: null);
  }

  Future<order_model.Order?> placeOrder({
    required List<CartItem> items,
    required double totalAmount,
  }) async {
    if (state.isProcessing) {
      return null;
    }
    state = state.copyWith(isProcessing: true, errorMessage: null, processingOrderId: null);

    try {
      if (state.paymentOption == PaymentOption.payLater) {
        final order = await orderController.placeOrder(
          items: items,
          totalAmount: totalAmount,
          paymentStatus: order_model.PaymentStatus.pending,
        );
        state = state.copyWith(isProcessing: false);
        return order;
      }

      final paymentId = await _payWithRazorpay(totalAmount);
      final order = await orderController.placeOrder(
        items: items,
        totalAmount: totalAmount,
        paymentStatus: order_model.PaymentStatus.paid,
        paymentId: paymentId,
      );
      state = state.copyWith(isProcessing: false);
      return order;
    } catch (error) {
      state = state.copyWith(isProcessing: false, errorMessage: error.toString());
      return null;
    }
  }

  Future<bool> payPendingOrder(order_model.Order order) async {
    if (state.isProcessing || order.paymentStatus != order_model.PaymentStatus.pending) {
      return false;
    }
    state = state.copyWith(
      isProcessing: true,
      errorMessage: null,
      processingOrderId: order.id,
    );
    try {
      final paymentId = await _payWithRazorpay(order.totalAmount);
      await orderController.markOrderPaid(order, paymentId: paymentId);
      state = state.copyWith(isProcessing: false, processingOrderId: null);
      return true;
    } catch (error) {
      state = state.copyWith(isProcessing: false, errorMessage: error.toString(), processingOrderId: null);
      return false;
    }
  }

  Future<String> _payWithRazorpay(double totalAmount) async {
    final completer = Completer<String>();
    final amountInPaise = (totalAmount * 100).round();

    await razorpayService.openCheckout(
      amount: amountInPaise,
      onSuccess: (paymentId) {
        if (!completer.isCompleted) {
          completer.complete(paymentId);
        }
      },
      onFailure: (error) {
        if (!completer.isCompleted) {
          completer.completeError(error);
        }
      },
    );

    return completer.future;
  }
}


