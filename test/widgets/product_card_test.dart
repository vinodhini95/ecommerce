import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:ecommerce/widgets/product_card.dart';
import 'package:ecommerce/models/product.dart';
import 'package:ecommerce/providers/favourite_provider.dart';

void main() {
  group('ProductCard Widget Tests', () {
    late Product testProduct;

    setUp(() {
      testProduct = Product(
        apiId: 1,
        userId: 1,
        title: 'Test Product',
        body: 'Test Description',
        sellerName: 'Test Seller',
      );
    });

    Widget createTestWidget(Product product) {
      return MaterialApp(
        home: Scaffold(
          body: ChangeNotifierProvider(
            create: (_) => FavouriteProvider(),
            child: ProductCard(product: product),
          ),
        ),
      );
    }

    testWidgets('should display product information correctly', (WidgetTester tester) async {
      // Act
      await tester.pumpWidget(createTestWidget(testProduct));

      // Assert
      expect(find.text('Test Product'), findsOneWidget);
      expect(find.text('Test Description'), findsOneWidget);
      expect(find.text('Sold by Test Seller'), findsOneWidget);
    });

    testWidgets('should display favourite button', (WidgetTester tester) async {
      // Act
      await tester.pumpWidget(createTestWidget(testProduct));

      // Assert
      expect(find.byIcon(Icons.favorite_border), findsOneWidget);
    });

    testWidgets('should show arrow indicator', (WidgetTester tester) async {
      // Act
      await tester.pumpWidget(createTestWidget(testProduct));

      // Assert
      expect(find.byIcon(Icons.arrow_forward_ios), findsOneWidget);
    });

    testWidgets('should handle tap gesture', (WidgetTester tester) async {
      // Arrange
      bool tapCalled = false;
      final widget = MaterialApp(
        home: Scaffold(
          body: ChangeNotifierProvider(
            create: (_) => FavouriteProvider(),
            child: ProductCard(
              product: testProduct,
              onTap: () => tapCalled = true,
            ),
          ),
        ),
      );

      // Act
      await tester.pumpWidget(widget);
      await tester.tap(find.byType(ProductCard));
      await tester.pumpAndSettle();

      // Assert
      expect(tapCalled, true);
    });
  });
}
