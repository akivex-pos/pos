import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart';

/// Gestor de caché profesional con TTL y estrategias
class CacheManager {
  static final CacheManager instance = CacheManager._internal();
  SharedPreferences? _prefs;
  bool _initialized = false;

  CacheManager._internal();

  /// Inicializa el cache manager
  Future<void> initialize() async {
    if (_initialized) return;
    _prefs = await SharedPreferences.getInstance();
    _initialized = true;
    debugPrint('[CacheManager] Inicializado correctamente');
  }

  void _ensureInitialized() {
    if (!_initialized || _prefs == null) {
      throw StateError('CacheManager no inicializado. Llama a initialize() primero.');
    }
  }

  // ==================== CACHE OPERATIONS ====================

  /// Guarda datos en caché con TTL
  Future<bool> set(
    String key,
    dynamic value, {
    Duration? ttl,
  }) async {
    _ensureInitialized();
    try {
      final cacheEntry = CacheEntry(
        data: value,
        timestamp: DateTime.now(),
        ttl: ttl,
      );

      final json = jsonEncode(cacheEntry.toJson());
      final success = await _prefs!.setString(key, json);

      if (success) {
        debugPrint('[Cache] Guardado: $key (TTL: ${ttl?.inMinutes ?? '∞'}min)');
      }

      return success;
    } catch (e) {
      debugPrint('[Cache] Error guardando $key: $e');
      return false;
    }
  }

  /// Obtiene datos del caché
  Future<dynamic> get(String key) async {
    _ensureInitialized();
    try {
      final json = _prefs!.getString(key);
      if (json == null) return null;

      final cacheEntry = CacheEntry.fromJson(jsonDecode(json));

      // Verificar si expiró
      if (cacheEntry.isExpired) {
        debugPrint('[Cache] Expirado: $key');
        await remove(key);
        return null;
      }

      debugPrint('[Cache] Hit: $key');
      return cacheEntry.data;
    } catch (e) {
      debugPrint('[Cache] Error leyendo $key: $e');
      return null;
    }
  }

  /// Elimina un item del caché
  Future<bool> remove(String key) async {
    _ensureInitialized();
    debugPrint('[Cache] Eliminado: $key');
    return await _prefs!.remove(key);
  }

  /// Invalida (elimina) un item del caché
  Future<void> invalidate(String key) async {
    await remove(key);
  }

  /// Limpia todo el caché
  Future<bool> clear() async {
    _ensureInitialized();
    debugPrint('[Cache] Limpiando todo el caché');
    return await _prefs!.clear();
  }

  /// Verifica si existe un key
  bool has(String key) {
    _ensureInitialized();
    return _prefs!.containsKey(key);
  }

  /// Obtiene todas las keys
  Set<String> getKeys() {
    _ensureInitialized();
    return _prefs!.getKeys();
  }

  // ==================== CACHE STRATEGIES ====================

  /// Cache-First: Intenta caché primero, luego red
  Future<T> cacheFirst<T>({
    required String key,
    required Future<T> Function() fetcher,
    required T Function(dynamic) fromJson,
    required dynamic Function(T) toJson,
    Duration ttl = const Duration(hours: 1),
  }) async {
    // Intentar caché
    final cached = await get(key);
    if (cached != null) {
      try {
        return fromJson(cached);
      } catch (e) {
        debugPrint('[Cache] Error deserializando: $e');
      }
    }

    // Fetch de red
    final data = await fetcher();
    await set(key, toJson(data), ttl: ttl);
    return data;
  }

  /// Network-First: Intenta red primero, fallback a caché
  Future<T> networkFirst<T>({
    required String key,
    required Future<T> Function() fetcher,
    required T Function(dynamic) fromJson,
    required dynamic Function(T) toJson,
    Duration ttl = const Duration(hours: 1),
  }) async {
    try {
      // Intentar red
      final data = await fetcher();
      await set(key, toJson(data), ttl: ttl);
      return data;
    } catch (e) {
      // Fallback a caché
      debugPrint('[Cache] Network failed, usando caché: $e');
      final cached = await get(key);
      if (cached != null) {
        try {
          return fromJson(cached);
        } catch (e2) {
          debugPrint('[Cache] Error deserializando: $e2');
        }
      }
      rethrow;
    }
  }

  /// Stale-While-Revalidate: Retorna caché y actualiza en background
  Future<T> staleWhileRevalidate<T>({
    required String key,
    required Future<T> Function() fetcher,
    required T Function(dynamic) fromJson,
    required dynamic Function(T) toJson,
    Duration ttl = const Duration(hours: 1),
  }) async {
    // Retornar caché si existe
    final cached = await get(key);
    T? cachedData;
    if (cached != null) {
      try {
        cachedData = fromJson(cached);
      } catch (e) {
        debugPrint('[Cache] Error deserializando: $e');
      }
    }

    // Actualizar en background
    fetcher().then((data) {
      set(key, toJson(data), ttl: ttl);
    }).catchError((e) {
      debugPrint('[Cache] Background update failed: $e');
    });

    if (cachedData != null) {
      return cachedData;
    }

    // Si no hay caché, esperar fetch
    return await fetcher();
  }
}

/// Entrada de caché con metadata
class CacheEntry {
  final dynamic data;
  final DateTime timestamp;
  final Duration? ttl;

  CacheEntry({
    required this.data,
    required this.timestamp,
    this.ttl,
  });

  bool get isExpired {
    if (ttl == null) return false;
    return DateTime.now().difference(timestamp) > ttl!;
  }

  Map<String, dynamic> toJson() {
    return {
      'data': data,
      'timestamp': timestamp.toIso8601String(),
      'ttl': ttl?.inSeconds,
    };
  }

  factory CacheEntry.fromJson(Map<String, dynamic> json) {
    return CacheEntry(
      data: json['data'],
      timestamp: DateTime.parse(json['timestamp']),
      ttl: json['ttl'] != null ? Duration(seconds: json['ttl']) : null,
    );
  }
}

/// Keys de caché predefinidas
class CacheKeys {
  static const String products = 'cache_products';
  static const String tables = 'cache_tables';
  static const String orders = 'cache_orders';
  static const String kitchenOrders = 'cache_kitchen_orders';
  
  static String productModifiers(int productId) => 'cache_modifiers_$productId';
  static String order(int orderId) => 'cache_order_$orderId';
}
