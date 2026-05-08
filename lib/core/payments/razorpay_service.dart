import 'dart:async';

import 'package:razorpay_flutter/razorpay_flutter.dart';

class RazorpayService {
  RazorpayService({required this.keyId});

  final String keyId;

  Future<void> openCheckout({
    required int amount,
    required void Function(String paymentId) onSuccess,
    required void Function(String error) onFailure,
  }) async {
    final razorpay = Razorpay();
    final completer = Completer<void>();
    var handled = false;

    void completeOnce(void Function() action) {
      if (handled) {
        return;
      }
      handled = true;
      action();
      razorpay.clear();
      if (!completer.isCompleted) {
        completer.complete();
      }
    }

    void handleSuccess(PaymentSuccessResponse response) {
      completeOnce(() => onSuccess(response.paymentId ?? ''));
    }

    void handleError(PaymentFailureResponse response) {
      final message = response.message ?? 'Payment failed';
      completeOnce(() => onFailure(message));
    }

    void handleExternalWallet(ExternalWalletResponse response) {
      final wallet = response.walletName ?? 'external wallet';
      completeOnce(() => onFailure('Payment cancelled via $wallet'));
    }

    razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, handleSuccess);
    razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, handleError);
    razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, handleExternalWallet);

    final options = {
      'key': keyId,
      'amount': amount,
      'name': 'ShopRite',
      'description': 'Order payment',
      'currency': 'INR',
    };

    razorpay.open(options);

    await completer.future;
  }
}

