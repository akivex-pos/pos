import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../config/app_config.dart';
import '../network/api_client.dart';
import '../network/websocket_client.dart';
import '../cache/cache_manager.dart';
import '../analytics/analytics_service.dart';
import '../offline/offline_manager.dart';
import '../sync/sync_manager.dart';
import '../../data/repositories/product_repository.dart';
import '../../data/repositories/order_repository.dart';
import '../../data/repositories/kitchen_repository.dart';
import '../../data/repositories/table_repository.dart';

/// Dependency Injection con Riverpod
/// Configuración centralizada de todas las dependencias

// ==================== CONFIG ====================

final appConfigProvider = Provider<AppConfig>((ref) {
  return AppConfig.current;
});

// ==================== NETWORK ====================

final apiClientProvider = Provider<ApiClient>((ref) {
  final config = ref.watch(appConfigProvider);
  return ApiClient(config: config);
});

// ==================== SERVICES ====================

/// WebSocket Client para actualizaciones en tiempo real
final webSocketClientProvider = Provider<WebSocketClient>((ref) {
  final config = ref.watch(appConfigProvider);
  return WebSocketClient(url: config.wsBaseUrl);
});

/// Cache Manager para estrategias de caché
final cacheManagerProvider = Provider<CacheManager>((ref) {
  return CacheManager.instance;
});

/// Analytics Service para tracking de eventos
final analyticsServiceProvider = Provider<AnalyticsService>((ref) {
  return AnalyticsService.instance;
});

/// Offline Manager para modo offline
final offlineManagerProvider = Provider<OfflineManager>((ref) {
  return OfflineManager.instance;
});

/// Sync Manager para sincronización
final syncManagerProvider = Provider<SyncManager>((ref) {
  return SyncManager.instance;
});

// ==================== REPOSITORIES ====================

final productRepositoryProvider = Provider<ProductRepository>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return ProductRepositoryImpl(apiClient);
});

final orderRepositoryProvider = Provider<OrderRepository>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return OrderRepositoryImpl(apiClient);
});

final kitchenRepositoryProvider = Provider<KitchenRepository>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return KitchenRepositoryImpl(apiClient);
});

final tableRepositoryProvider = Provider<TableRepository>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return TableRepositoryImpl(apiClient);
});
