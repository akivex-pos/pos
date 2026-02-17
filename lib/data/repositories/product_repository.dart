import '../../core/network/api_client.dart';
import '../../models/akivex/product.dart';
import '../../models/akivex/product_modifier.dart';

/// Repositorio para gestión de productos
/// Implementa Repository Pattern para separar lógica de negocio de acceso a datos
abstract class ProductRepository {
  Future<List<Product>> getProducts();
  Future<Product> getProduct(int id);
  Future<Product> createProduct(Product product);
  Future<Product> updateProduct(int id, Product product);
  Future<void> deleteProduct(int id);
  Future<List<ProductModifier>> getProductModifiers(int productId);
  Future<ProductModifier> createProductModifier(int productId, ProductModifier modifier);
}

class ProductRepositoryImpl implements ProductRepository {
  final ApiClient _apiClient;

  ProductRepositoryImpl(this._apiClient);

  @override
  Future<List<Product>> getProducts() async {
    final response = await _apiClient.get('/products');
    return (response.data as List)
        .map((json) => Product.fromJson(json))
        .toList();
  }

  @override
  Future<Product> getProduct(int id) async {
    final response = await _apiClient.get('/products/$id');
    return Product.fromJson(response.data);
  }

  @override
  Future<Product> createProduct(Product product) async {
    final response = await _apiClient.post(
      '/products',
      data: product.toJson(),
    );
    return Product.fromJson(response.data);
  }

  @override
  Future<Product> updateProduct(int id, Product product) async {
    final response = await _apiClient.put(
      '/products/$id',
      data: product.toJson(),
    );
    return Product.fromJson(response.data);
  }

  @override
  Future<void> deleteProduct(int id) async {
    await _apiClient.delete('/products/$id');
  }

  @override
  Future<List<ProductModifier>> getProductModifiers(int productId) async {
    final response = await _apiClient.get('/products/$productId/modifiers');
    return (response.data as List)
        .map((json) => ProductModifier.fromJson(json))
        .toList();
  }

  @override
  Future<ProductModifier> createProductModifier(
    int productId,
    ProductModifier modifier,
  ) async {
    final response = await _apiClient.post(
      '/products/$productId/modifiers',
      data: modifier.toJson(),
    );
    return ProductModifier.fromJson(response.data);
  }
}
