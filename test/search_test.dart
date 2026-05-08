import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shoprite_flutter_app/features/catalog/data/search_repository.dart';
import 'package:shoprite_flutter_app/features/catalog/domain/product.dart';
import 'package:shoprite_flutter_app/features/catalog/presentation/widgets/search_widgets.dart';

void main() {
  group('SearchRepository Tests', () {
    late SearchRepository searchRepository;
    late List<Product> mockProducts;

    setUp(() {
      // Create mock products
      final now = DateTime.now();
      mockProducts = [
        Product(
          id: '1',
          name: 'Organic Tomatoes',
          category: 'Vegetables',
          price: 5.99,
          rating: 4.5,
          popularity: 100,
          imageUrl: 'https://example.com/tomatoes.jpg',
          createdAt: now.subtract(const Duration(days: 1)),
        ),
        Product(
          id: '2',
          name: 'Fresh Lettuce',
          category: 'Vegetables',
          price: 3.99,
          rating: 4.2,
          popularity: 85,
          imageUrl: 'https://example.com/lettuce.jpg',
          createdAt: now.subtract(const Duration(days: 2)),
        ),
        Product(
          id: '3',
          name: 'Banana Bunch',
          category: 'Fruits',
          price: 2.99,
          rating: 4.8,
          popularity: 150,
          imageUrl: 'https://example.com/bananas.jpg',
          createdAt: now.subtract(const Duration(days: 3)),
        ),
        Product(
          id: '4',
          name: 'Red Apples',
          category: 'Fruits',
          price: 4.99,
          rating: 4.6,
          popularity: 120,
          imageUrl: 'https://example.com/apples.jpg',
          createdAt: now.subtract(const Duration(days: 4)),
        ),
      ];

      searchRepository = SearchRepository(products: mockProducts);
    });

    test('searchProducts returns empty list for empty query', () {
      final results = searchRepository.searchProducts('');
      expect(results.isEmpty, true);
    });

    test('searchProducts returns products matching name (case-insensitive)', () {
      final results = searchRepository.searchProducts('tomato');
      expect(results.length, 1);
      expect(results.first.id, '1');
    });

    test('searchProducts returns products matching partial name', () {
      final results = searchRepository.searchProducts('apple');
      expect(results.length, 1);
      expect(results.first.id, '4');
    });

    test('searchProducts returns products matching category', () {
      final results = searchRepository.searchProducts('vegetables');
      expect(results.length, 2);
      expect(results.map((p) => p.id), containsAll(['1', '2']));
    });

    test('searchProducts handles whitespace correctly', () {
      final results = searchRepository.searchProducts('  banana  ');
      expect(results.length, 1);
      expect(results.first.id, '3');
    });

    test('searchProducts is case-insensitive', () {
      final resultsLower = searchRepository.searchProducts('fruits');
      final resultsUpper = searchRepository.searchProducts('FRUITS');
      expect(resultsLower.length, resultsUpper.length);
      expect(resultsLower.length, 2);
    });

    test('getCategories returns unique categories sorted', () {
      final categories = searchRepository.getCategories();
      expect(categories.length, 2);
      expect(categories[0], 'Fruits');
      expect(categories[1], 'Vegetables');
    });

    test('getProductsByCategory filters correctly', () {
      final results = searchRepository.getProductsByCategory('Fruits');
      expect(results.length, 2);
      expect(results.map((p) => p.name), containsAll(['Banana Bunch', 'Red Apples']));
    });

    test('getTopRatedProducts returns sorted by rating', () {
      final topRated = searchRepository.getTopRatedProducts(limit: 2);
      expect(topRated.length, 2);
      expect(topRated[0].id, '3'); // Banana Bunch (4.8 rating)
      expect(topRated[1].id, '4'); // Red Apples (4.6 rating)
    });
  });

  group('SearchInput Widget Tests', () {
    testWidgets('SearchInput displays correctly', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SearchInput(
              onChanged: (_) {},
              onClear: () {},
              hintText: 'Search products...',
            ),
          ),
        ),
      );

      expect(find.byType(SearchInput), findsOneWidget);
      expect(find.byType(TextFormField), findsOneWidget);
      expect(find.byIcon(Icons.search), findsOneWidget);
    });

    testWidgets('SearchInput calls onChanged when text is entered', (WidgetTester tester) async {
      String? changedValue;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SearchInput(
              onChanged: (value) {
                changedValue = value;
              },
              onClear: () {},
              hintText: 'Search products...',
            ),
          ),
        ),
      );

      await tester.enterText(find.byType(TextFormField), 'banana');
      expect(changedValue, 'banana');
    });

    testWidgets('SearchInput shows clear button when text is entered', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SearchInput(
              onChanged: (_) {},
              onClear: () {},
              hintText: 'Search products...',
            ),
          ),
        ),
      );

      // Initially no close button
      expect(find.byIcon(Icons.close), findsNothing);

      // Enter text
      await tester.enterText(find.byType(TextFormField), 'test');
      await tester.pumpAndSettle();

      // Close button should appear
      expect(find.byIcon(Icons.close), findsWidgets);
    });

    testWidgets('SearchInput calls onClear when clear button is pressed', (WidgetTester tester) async {
      bool cleared = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SearchInput(
              onChanged: (_) {},
              onClear: () {
                cleared = true;
              },
              hintText: 'Search products...',
            ),
          ),
        ),
      );

      // Enter text
      await tester.enterText(find.byType(TextFormField), 'test');
      await tester.pumpAndSettle();

      // Tap clear button
      await tester.tap(find.byIcon(Icons.close));
      await tester.pumpAndSettle();

      expect(cleared, true);
    });
  });

  group('SearchEmptyState Widget Tests', () {
    testWidgets('SearchEmptyState displays correct message', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SearchEmptyState(
              query: 'nonexistent',
              onClear: () {},
            ),
          ),
        ),
      );

      expect(find.text('No results for "nonexistent"'), findsOneWidget);
      expect(find.text('Try searching with different keywords'), findsOneWidget);
      expect(find.byIcon(Icons.search_off_rounded), findsOneWidget);
    });

    testWidgets('SearchEmptyState shows clear button when provided', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SearchEmptyState(
              query: 'test',
              onClear: () {},
            ),
          ),
        ),
      );

      expect(find.byType(ElevatedButton), findsOneWidget);
      expect(find.text('Clear Search'), findsOneWidget);
    });

    testWidgets('SearchEmptyState calls onClear when button is tapped', (WidgetTester tester) async {
      bool cleared = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SearchEmptyState(
              query: 'test',
              onClear: () {
                cleared = true;
              },
            ),
          ),
        ),
      );

      await tester.tap(find.byType(ElevatedButton));
      expect(cleared, true);
    });
  });
}
