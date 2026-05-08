import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'razorpay_config.dart';
import 'razorpay_service.dart';

final razorpayServiceProvider = Provider<RazorpayService>((_) {
  return RazorpayService(keyId: razorpayKeyId);
});

