import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sistema_pos/presentation/widgets/order/product_grid.dart';
import 'package:sistema_pos/models/akivex/product.dart';

void main() {
  group('ProductGrid Widget Tests', () {
    final mockProducts = [
      Product(
        id: 1,
        name: 'Hamburguesa',
        price: 15000,
        category: 'Comida',
        type: ProductType.stockable,
        isActive: true,
      ),
      Product(
        id: 2,
        name: 'Cerveza',
        price: 5000,
        category: 'Bebidas',
        type: ProductType.stockable,
        isActive: true,
      ),
    ];

    testWidgets('displays products in grid', (tester) async {
      // Arrange
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ProductGrid(
              products: mockProducts,
              onProductTap: (_) {},
            ),
          ),
        ),
      );

      // Assert
      expect(find.text('Hamburguesa'), findsOneWidget);
      expect(find.text('Cerveza'), findsOneWidget);
      expect(find.byType(Card), findsNWidgets(2));
    });

    testWidgets('shows empty state when no products', (tester) async {
      // Arrange
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ProductGrid(
              products: const [],
              onProductTap: (_) {},
            ),
          ),
        ),
      );

      // Assert
      expect(find.text('No hay productos disponibles'), findsOneWidget);
    });

    testWidgets('calls onProductTap when product is tapped', (tester) async {
      // Arrange
      Product? tappedProduct;
      
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ProductGrid(
              products: mockProducts,
              onProductTap: (product) {
                tappedProduct = product;
              },
            ),
          ),
        ),
      );

      // Act
      await tester.tap(find.text('Hamburguesa'));
      await tester.pumpAndSettle();

      // Assert
      expect(tappedProduct, isNotNull);
      expect(tappedProduct!.name, 'Hamburguesa');
    });

    testWidgets('displays product prices correctly', (tester) async {
      // Arrange
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ProductGrid(
              products: mockProducts,
              onProductTap: (_) {},
            ),
          ),
        ),
      );

      // Assert
      expect(find.textContaining('\$15'), findsOneWidget);
      expect(find.textContaining('\$5'), findsOneWidget);
    });
  });
}
