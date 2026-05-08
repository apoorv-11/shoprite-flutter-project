import '../../cart/domain/cart_item.dart';

enum PaymentStatus {
  pending,
  paid,
  failed,
}

class Order {
  const Order({
    required this.id,
    required this.items,
    required this.totalAmount,
    required this.createdAt,
    required this.paymentStatus,
    this.paymentId,
  });

  final String id;
  final List<CartItem> items;
  final double totalAmount;
  final DateTime createdAt;
  final PaymentStatus paymentStatus;
  final String? paymentId;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'items': items.map((item) => item.toJson()).toList(),
      'totalAmount': totalAmount,
      'createdAt': createdAt.toIso8601String(),
      // Legacy fields kept for backward-compatible reads and ordering.
      'total': totalAmount,
      'placedAt': createdAt.toIso8601String(),
      'paymentStatus': paymentStatus.name,
      'paymentId': paymentId,
    };
  }

  factory Order.fromJson(Map<String, dynamic> json) {
    final totalValue = (json['totalAmount'] ?? json['total']) as num? ?? 0;
    final createdAtValue = (json['createdAt'] ?? json['placedAt']) as String?;
    return Order(
      id: json['id'] as String,
      items: (json['items'] as List<dynamic>)
          .map((item) => CartItem.fromJson(item as Map<String, dynamic>))
          .toList(),
      totalAmount: totalValue.toDouble(),
      createdAt: createdAtValue != null ? DateTime.parse(createdAtValue) : DateTime.now(),
      paymentStatus: _paymentStatusFromJson(json['paymentStatus'] as String?),
      paymentId: json['paymentId'] as String?,
    );
  }
}

PaymentStatus _paymentStatusFromJson(String? value) {
  if (value == null) {
    return PaymentStatus.paid;
  }
  return PaymentStatus.values.firstWhere(
    (status) => status.name == value,
    orElse: () => PaymentStatus.paid,
  );
}
