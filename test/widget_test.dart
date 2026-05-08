// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:shoprite_flutter_app/core/theme/app_theme.dart';
import 'package:shoprite_flutter_app/features/catalog/domain/product.dart';
import 'package:shoprite_flutter_app/shared/widgets/custom_button.dart';
import 'package:shoprite_flutter_app/shared/widgets/empty_state_widget.dart';
import 'package:shoprite_flutter_app/shared/widgets/product_card.dart';

void main() {
  testWidgets('CustomButton renders label', (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: const Scaffold(
          body: CustomButton(label: 'Continue', onPressed: null),
        ),
      ),
    );

    expect(find.text('Continue'), findsOneWidget);
  });

  testWidgets('EmptyStateWidget shows title and message', (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: const Scaffold(
          body: EmptyStateWidget(
            title: 'No items',
            message: 'Nothing to see here yet.',
          ),
        ),
      ),
    );

    expect(find.text('No items'), findsOneWidget);
    expect(find.text('Nothing to see here yet.'), findsOneWidget);
  });

  testWidgets('ProductCard shows product details', (WidgetTester tester) async {
    final product = Product(
      id: 'p01',
      name: 'Studio Shirt',
      category: 'Shirts',
      price: 1200,
      rating: 4.4,
      popularity: 80,
      imageUrl: 'https://images.unsplash.com/photo-1521572163474-6864f9cf17ab?auto=format&fit=crop&w=200&q=80',
      createdAt: DateTime(2024, 1, 10),
    );
    final testImage = Uint8List.fromList([
      0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A,
      0x00, 0x00, 0x00, 0x0D, 0x49, 0x48, 0x44, 0x52,
      0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01,
      0x08, 0x06, 0x00, 0x00, 0x00, 0x1F, 0x15, 0xC4,
      0x89, 0x00, 0x00, 0x00, 0x0A, 0x49, 0x44, 0x41,
      0x54, 0x78, 0x9C, 0x63, 0x60, 0x00, 0x00, 0x00,
      0x02, 0x00, 0x01, 0xE5, 0x27, 0xD4, 0xA2, 0x00,
      0x00, 0x00, 0x00, 0x49, 0x45, 0x4E, 0x44, 0xAE,
      0x42, 0x60, 0x82,
    ]);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(
          body: ProductCard(
            product: product,
            isWishlisted: false,
            onTap: () {},
            onAddToCart: () {},
            onToggleWishlist: () {},
            imageProvider: MemoryImage(testImage),
          ),
        ),
      ),
    );

    expect(find.text('Studio Shirt'), findsOneWidget);
    expect(find.text('₹1200'), findsOneWidget);
  });
}
