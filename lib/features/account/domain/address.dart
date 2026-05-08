import 'package:cloud_firestore/cloud_firestore.dart';

class Address {
  const Address({
    required this.id,
    required this.label,
    required this.recipientName,
    required this.line1,
    required this.line2,
    required this.city,
    required this.region,
    required this.postalCode,
    required this.phone,
    this.createdAt,
  });

  final String id;
  final String label;
  final String recipientName;
  final String line1;
  final String line2;
  final String city;
  final String region;
  final String postalCode;
  final String phone;
  final DateTime? createdAt;

  String get shortAddress => '$line1, $city';

  String get fullAddress => '$line1, $line2, $city, $region $postalCode';

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'label': label,
      'recipientName': recipientName,
      'line1': line1,
      'line2': line2,
      'city': city,
      'region': region,
      'postalCode': postalCode,
      'phone': phone,
      if (createdAt != null) 'createdAt': Timestamp.fromDate(createdAt!),
    };
  }

  factory Address.fromJson(Map<String, dynamic> json) {
    return Address(
      id: json['id'] as String,
      label: json['label'] as String,
      recipientName: json['recipientName'] as String,
      line1: json['line1'] as String,
      line2: json['line2'] as String? ?? '',
      city: json['city'] as String,
      region: json['region'] as String,
      postalCode: json['postalCode'] as String,
      phone: json['phone'] as String,
      createdAt: json['createdAt'] != null ? (json['createdAt'] as Timestamp).toDate() : null,
    );
  }
}
