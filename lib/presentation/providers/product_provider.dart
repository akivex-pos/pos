import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/di/injection.dart';
import '../../core/cache/cache_manager.dart';
import '../../core/analytics/analytics_service.dart';
import '../../core/network/websocket_client.dart';
import '../../data/repositories/product_repository.dart';
import '../../models/akivex/product.dart';
import '../../models/akivex/product_modifier.dart';

/// Estado de productos
class ProductState {
  final List<Product> products;
  final Map<int, List<ProductModifier>> modifiersByProduct;
  final bool isLoading;
  final String? error;

  const ProductState({
    this.products = const [],
    this.modifiersByProduct = const {},
    this.isLoading = false,
    this.error,
  });

  ProductState copyWith({
    List<Product>? products,
    Map<int, List<ProductModifier>>? modifiersByProduct,
    bool? isLoading,
    String? error,
  }) {
    return ProductState(
      products: products ?? this.products,
      modifiersByProduct: modifiersByProduct ?? this.modifiersByProduct,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

/// Notifier para gestión de productos
class ProductNotifier extends StateNotifier<ProductState> {
  final ProductRepository _repository;
  final CacheManager _cacheManager;
  final AnalyticsService _analytics;
  final WebSocketClient _webSocket;

  ProductNotifier(
    this._repository,
    this._cacheManager,
    this._analytics,
    this._webSocket,
  ) : super(const ProductState()) {
    _initWebSocket();
  }

  /// Inicializa WebSocket para actualizaciones en tiempo real
  void _initWebSocket() {
    _webSocket.connect();
    _webSocket.messages.listen((message) {
      if (message['type'] == 'product_updated') {
        loadProducts(); // Recargar productos cuando hay cambios
      }
    });
  }

  /// Carga todos los productos con estrategia de caché
  Future<void> loadProducts() async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      // Usar estrategia Cache-First para productos
      final products = await _cacheManager.cacheFirst<List<Product>>(
        key: 'products_list',
        fetcher: () => _repository.getProducts(),
        fromJson: (json) => (json as List)
            .map((item) => Product.fromJson(item))
            .toList(),
        toJson: (products) => products.map((p) => p.toJson()).toList(),
      );

      state = state.copyWith(
        products: products,
        isLoading: false,
      );

      // Track analytics
      await _analytics.logEvent(
        name: 'products_loaded',
        parameters: {'count': products.length},
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );

      // Track error
      await _analytics.logError(
        error: e.toString(),
        stackTrace: StackTrace.current,
      );
    }
  }

  /// Carga modificadores de un producto con caché
  Future<void> loadProductModifiers(int productId) async {
    try {
      final modifiers = await _cacheManager.cacheFirst<List<ProductModifier>>(
        key: 'product_modifiers_$productId',
        fetcher: () => _repository.getProductModifiers(productId),
        fromJson: (json) => (json as List)
            .map((item) => ProductModifier.fromJson(item))
            .toList(),
        toJson: (modifiers) => modifiers.map((m) => m.toJson()).toList(),
        ttl: const Duration(minutes: 10),
      );

      final updatedMap = Map<int, List<ProductModifier>>.from(
        state.modifiersByProduct,
      );
      updatedMap[productId] = modifiers;

      state = state.copyWith(modifiersByProduct: updatedMap);

      // Track analytics
      await _analytics.logEvent(
        name: 'modifiers_loaded',
        parameters: {
          'product_id': productId,
          'count': modifiers.length,
        },
      );
    } catch (e) {
      // No lanzar error, solo no mostrar modificadores
      await _analytics.logError(
        error: 'Failed to load modifiers: $e',
        stackTrace: StackTrace.current,
      );
    }
  }

  /// Obtiene modificadores de un producto
  List<ProductModifier> getModifiersForProduct(int productId) {
    return state.modifiersByProduct[productId] ?? [];
  }

  /// Crea un nuevo producto
  Future<Product> createProduct(Product product) async {
    final created = await _repository.createProduct(product);
    state = state.copyWith(
      products: [...state.products, created],
    );

    // Invalidar caché
    await _cacheManager.invalidate('products_list');

    // Track analytics
    await _analytics.logEvent(
      name: 'product_created',
      parameters: {
        'product_id': created.id,
        'product_name': created.name,
      },
    );

    return created;
  }

  /// Actualiza un producto
  Future<Product> updateProduct(int id, Product product) async {
    final updated = await _repository.updateProduct(id, product);
    final products = state.products.map((p) {
      return p.id == id ? updated : p;
    }).toList();

    state = state.copyWith(products: products);

    // Invalidar caché
    await _cacheManager.invalidate('products_list');

    // Track analytics
    await _analytics.logEvent(
      name: 'product_updated',
      parameters: {
        'product_id': id,
        'product_name': updated.name,
      },
    );

    return updated;
  }

  /// Elimina un producto
  Future<void> deleteProduct(int id) async {
    await _repository.deleteProduct(id);
    state = state.copyWith(
      products: state.products.where((p) => p.id != id).toList(),
    );

    // Invalidar caché
    await _cacheManager.invalidate('products_list');

    // Track analytics
    await _analytics.logEvent(
      name: 'product_deleted',
      parameters: {'product_id': id},
    );
  }

  /// Limpia el error
  void clearError() {
    state = state.copyWith(error: null);
  }

  @override
  void dispose() {
    _webSocket.disconnect();
    super.dispose();
  }
}

/// Provider del notifier
final productProvider =
    StateNotifierProvider<ProductNotifier, ProductState>((ref) {
  final repository = ref.watch(productRepositoryProvider);
  final cacheManager = ref.watch(cacheManagerProvider);
  final analytics = ref.watch(analyticsServiceProvider);
  final webSocket = ref.watch(webSocketClientProvider);

  return ProductNotifier(repository, cacheManager, analytics, webSocket);
});
