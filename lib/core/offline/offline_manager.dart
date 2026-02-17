import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import '../cache/cache_manager.dart';

/// Gestiona el modo offline y la conectividad
class OfflineManager {
  static final OfflineManager _instance = OfflineManager._internal();
  static OfflineManager get instance => _instance;

  OfflineManager._internal();

  final Connectivity _connectivity = Connectivity();
  final CacheManager _cacheManager = CacheManager.instance;

  final _connectivityController = StreamController<bool>.broadcast();
  Stream<bool> get connectivityStream => _connectivityController.stream;

  bool _isOnline = true;
  bool get isOnline => _isOnline;

  final List<PendingOperation> _pendingOperations = [];

  /// Inicializa el manager
  Future<void> initialize() async {
    // Verificar conectividad inicial
    final result = await _connectivity.checkConnectivity();
    _isOnline = result != ConnectivityResult.none;

    // Escuchar cambios de conectividad
    _connectivity.onConnectivityChanged.listen((result) {
      final wasOnline = _isOnline;
      _isOnline = result != ConnectivityResult.none;

      _connectivityController.add(_isOnline);

      // Si volvimos online, sincronizar operaciones pendientes
      if (!wasOnline && _isOnline) {
        _syncPendingOperations();
      }
    });
  }

  /// Agrega una operación pendiente para ejecutar cuando haya conexión
  Future<void> addPendingOperation(PendingOperation operation) async {
    _pendingOperations.add(operation);
    await _savePendingOperations();

    // Si estamos online, intentar sincronizar inmediatamente
    if (_isOnline) {
      await _syncPendingOperations();
    }
  }

  /// Sincroniza todas las operaciones pendientes
  Future<void> _syncPendingOperations() async {
    if (_pendingOperations.isEmpty) return;

    final operations = List<PendingOperation>.from(_pendingOperations);
    _pendingOperations.clear();

    for (final operation in operations) {
      try {
        await operation.execute();
      } catch (e) {
        // Si falla, volver a agregar a la cola
        _pendingOperations.add(operation);
      }
    }

    await _savePendingOperations();
  }

  /// Guarda operaciones pendientes en caché
  Future<void> _savePendingOperations() async {
    await _cacheManager.set(
      'pending_operations',
      _pendingOperations.map((op) => op.toJson()).toList(),
      ttl: const Duration(days: 7),
    );
  }

  /// Carga operaciones pendientes desde caché
  Future<void> loadPendingOperations() async {
    final cached = await _cacheManager.get('pending_operations');
    if (cached != null && cached is List) {
      _pendingOperations.clear();
      for (final item in cached) {
        _pendingOperations.add(PendingOperation.fromJson(item));
      }
    }
  }

  /// Limpia todas las operaciones pendientes
  Future<void> clearPendingOperations() async {
    _pendingOperations.clear();
    await _cacheManager.invalidate('pending_operations');
  }

  /// Obtiene el número de operaciones pendientes
  int get pendingOperationsCount => _pendingOperations.length;

  void dispose() {
    _connectivityController.close();
  }
}

/// Representa una operación pendiente de sincronización
class PendingOperation {
  final String id;
  final String type;
  final Map<String, dynamic> data;
  final DateTime createdAt;

  PendingOperation({
    required this.id,
    required this.type,
    required this.data,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  /// Ejecuta la operación
  Future<void> execute() async {
    // Implementar lógica según el tipo de operación
    switch (type) {
      case 'create_order':
        // await orderRepository.createOrder(data);
        break;
      case 'update_order':
        // await orderRepository.updateOrder(data['id'], data);
        break;
      case 'pay_order':
        // await orderRepository.payOrder(data['id'], data['method']);
        break;
      default:
        throw UnimplementedError('Operation type $type not implemented');
    }
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type,
        'data': data,
        'createdAt': createdAt.toIso8601String(),
      };

  factory PendingOperation.fromJson(Map<String, dynamic> json) {
    return PendingOperation(
      id: json['id'],
      type: json['type'],
      data: json['data'],
      createdAt: DateTime.parse(json['createdAt']),
    );
  }
}
