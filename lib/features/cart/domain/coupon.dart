class Coupon {
  const Coupon({
    required this.code,
    required this.discountPercent,
    required this.minCartValue,
  });

  final String code;
  final double discountPercent;
  final double minCartValue;

  Map<String, dynamic> toJson() {
    return {
      'code': code,
      'discountPercent': discountPercent,
      'minCartValue': minCartValue,
    };
  }

  factory Coupon.fromJson(Map<String, dynamic> json) {
    return Coupon(
      code: json['code'] as String,
      discountPercent: (json['discountPercent'] as num).toDouble(),
      minCartValue: (json['minCartValue'] as num).toDouble(),
    );
  }
}

