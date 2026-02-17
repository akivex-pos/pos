import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';
import 'package:dio/dio.dart';
import 'package:sistema_pos/core/network/api_client.dart';
import 'package:sistema_pos/data/repositories/product_repository.dart';
import 'package:sistema_pos/models/akivex/product.dart';

@GenerateMocks([ApiClient])
import 'product_repository_test.mocks.dart';

void main() {
  late ProductRepository repository;
  late MockApiClient mockApiClient;

  setUp(() {
    mockApiClient = MockApiClient();
    repository = ProductRepositoryImpl(mockApiClient);
  });

  group('ProductRepository', () {
    test('getProducts returns list of products', () async {
      // Arrange
      final mockResponse = Response(
        data: [
          {
            'id': 1,
            'name': 'Hamburguesa',
            'price': 15000,
            'category': 'Comida',
            'type': 'STOCKABLE',
            'isActive': true,
          },
          {
            'id': 2,
            'name': 'Cerveza',
            'price': 5000,
            'category': 'Bebidas',
            'type': 'STOCKABLE',
            'isActive': true,
          },
        ],
        requestOptions: RequestOptions(path: '/products'),
        statusCode: 200,
      );

      when(mockApiClient.get('/products'))
          .thenAnswer((_) async => mockResponse);

      // Act
      final result = await repository.getProducts();

      // Assert
      expect(result, isA<List<Product>>());
      expect(result.length, 2);
      expect(result[0].name, 'Hamburguesa');
      expect(result[1].name, 'Cerveza');
      verify(mockApiClient.get('/products')).called(1);
    });

    test('getProduct returns single product', () async {
      // Arrange
      final mockResponse = Response(
        data: {
          'id': 1,
          'name': 'Hamburguesa',
          'price': 15000,
          'category': 'Comida',
          'type': 'STOCKABLE',
          'isActive': true,
        },
        requestOptions: RequestOptions(path: '/products/1'),
        statusCode: 200,
      );

      when(mockApiClient.get('/products/1'))
          .thenAnswer((_) async => mockResponse);

      // Act
      final result = await repository.getProduct(1);

      // Assert
      expect(result, isA<Product>());
      expect(result.id, 1);
      expect(result.name, 'Hamburguesa');
      verify(mockApiClient.get('/products/1')).called(1);
    });

    test('createProduct creates and returns product', () async {
      // Arrange
      final product = Product(
        id: 0,
        name: 'Nueva Hamburguesa',
        price: 18000,
        category: 'Comida',
        type: ProductType.stockable,
        isActive: true,
      );

      final mockResponse = Response(
        data: {
          'id': 3,
          'name': 'Nueva Hamburguesa',
          'price': 18000,
          'category': 'Comida',
          'type': 'STOCKABLE',
          'isActive': true,
        },
        requestOptions: RequestOptions(path: '/products'),
        statusCode: 201,
      );

      when(mockApiClient.post('/products', data: anyNamed('data')))
          .thenAnswer((_) async => mockResponse);

      // Act
      final result = await repository.createProduct(product);

      // Assert
      expect(result, isA<Product>());
      expect(result.id, 3);
      expect(result.name, 'Nueva Hamburguesa');
      verify(mockApiClient.post('/products', data: anyNamed('data'))).called(1);
    });

    test('deleteProduct calls delete endpoint', () async {
      // Arrange
      final mockResponse = Response(
        data: null,
        requestOptions: RequestOptions(path: '/products/1'),
        statusCode: 204,
      );

      when(mockApiClient.delete('/products/1'))
          .thenAnswer((_) async => mockResponse);

      // Act
      await repository.deleteProduct(1);

      // Assert
      verify(mockApiClient.delete('/products/1')).called(1);
    });

    test('getProductModifiers returns list of modifiers', () async {
      // Arrange
      final mockResponse = Response(
        data: [
          {
            'id': 1,
            'productId': 1,
            'name': 'Sin cebolla',
            'priceAdjustment': 0,
            'type': 'REMOVAL',
            'isActive': true,
            'displayOrder': 1,
          },
          {
            'id': 2,
            'productId': 1,
            'name': 'Extra queso',
            'priceAdjustment': 2000,
            'type': 'ADDITION',
            'isActive': true,
            'displayOrder': 2,
          },
        ],
        requestOptions: RequestOptions(path: '/products/1/modifiers'),
        statusCode: 200,
      );

      when(mockApiClient.get('/products/1/modifiers'))
          .thenAnswer((_) async => mockResponse);

      // Act
      final result = await repository.getProductModifiers(1);

      // Assert
      expect(result.length, 2);
      expect(result[0].name, 'Sin cebolla');
      expect(result[1].name, 'Extra queso');
      verify(mockApiClient.get('/products/1/modifiers')).called(1);
    });
  });
}
