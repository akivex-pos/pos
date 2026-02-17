import 'dart:async';
import '../cache/cache_manager.dart';
import '../offline/offline_manager.dart';

/// Gestiona la sincronización de datos entre cliente y servidor
class SyncManager {
  static final SyncManager _instance = SyncManager._internal();
  static SyncManager get instance => _instance;

  SyncManager._internal();

  final CacheManager _cacheManager = CacheManager.instance;
  final OfflineManager _offlineManager = OfflineManager.instance;

  Timer? _syncTimer;
  bool _isSyncing = false;

  final _syncStatusController = StreamController<SyncStatus>.broadcast();
  Stream<SyncStatus> get syncStatusStream => _syncStatusController.stream;

  /// Inicializa el manager
  Future<void> initialize({
    Duration syncInterval = const Duration(minutes: 5),
  }) async {
    // Cargar operaciones pendientes
    await _offlineManager.loadPendingOperations();

    // Configurar sincronización periódica
    _syncTimer = Timer.periodic(syncInterval, (_) => sync());

    // Escuchar cambios de conectividad
    _offlineManager.connectivityStream.listen((isOnline) {
      if (isOnline) {
        sync(); // Sincronizar cuando volvemos online
      }
    });
  }

  /// Sincroniza todos los datos
  Future<void> sync() async {
    if (_isSyncing || !_offlineManager.isOnline) return;

    _isSyncing = true;
    _syncStatusController.add(SyncStatus.syncing);

    try {
      // 1. Sincronizar operaciones pendientes
      await _syncPendingOperations();

      // 2. Actualizar caché con datos del servidor
      await _refreshCache();

      _syncStatusController.add(SyncStatus.completed);
    } catch (e) {
      _syncStatusController.add(SyncStatus.failed);
    } finally {
      _isSyncing = false;
    }
  }

  /// Sincroniza operaciones pendientes
  Future<void> _syncPendingOperations() async {
    final pendingCount = _offlineManager.pendingOperationsCount;
    if (pendingCount > 0) {
      // Las operaciones se sincronizan automáticamente en OfflineManager
      await Future.delayed(const Duration(seconds: 1));
    }
  }

  /// Refresca el caché con datos del servidor
  Future<void> _refreshCache() async {
    // Invalidar cachés que necesitan actualización
    final keysToRefresh = [
      'products_list',
      'orders_list',
      'tables_list',
      'kitchen_orders',
    ];

    for (final key in keysToRefresh) {
      await _cacheManager.invalidate(key);
    }
  }

  /// Fuerza una sincronización inmediata
  Future<void> forceSync() async {
    await sync();
  }

  /// Limpia todos los datos de sincronización
  Future<void> clearSyncData() async {
    await _offlineManager.clearPendingOperations();
    await _cacheManager.clear();
  }

  /// Obtiene el estado actual de sincronización
  SyncStatus get currentStatus {
    if (_isSyncing) return SyncStatus.syncing;
    if (!_offlineManager.isOnline) return SyncStatus.offline;
    return SyncStatus.idle;
  }

  /// Obtiene información de sincronización
  SyncInfo get syncInfo {
    return SyncInfo(
      isOnline: _offlineManager.isOnline,
      isSyncing: _isSyncing,
      pendingOperations: _offlineManager.pendingOperationsCount,
      lastSyncTime: _lastSyncTime,
    );
  }

  DateTime? _lastSyncTime;

  void dispose() {
    _syncTimer?.cancel();
    _syncStatusController.close();
  }
}

/// Estado de sincronización
enum SyncStatus {
  idle,
  syncing,
  completed,
  failed,
  offline,
}

/// Información de sincronización
class SyncInfo {
  final bool isOnline;
  final bool isSyncing;
  final int pendingOperations;
  final DateTime? lastSyncTime;

  SyncInfo({
    required this.isOnline,
    required this.isSyncing,
    required this.pendingOperations,
    this.lastSyncTime,
  });

  bool get hasChanges => pendingOperations > 0;
  bool get needsSync => hasChanges && isOnline && !isSyncing;
}
