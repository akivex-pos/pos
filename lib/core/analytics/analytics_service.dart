import 'package:flutter/foundation.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';

/// Servicio de Analytics y Crash Reporting profesional
class AnalyticsService {
  static AnalyticsService? _instance;
  final FirebaseAnalytics _analytics = FirebaseAnalytics.instance;
  final FirebaseCrashlytics _crashlytics = FirebaseCrashlytics.instance;

  AnalyticsService._();

  static AnalyticsService get instance {
    _instance ??= AnalyticsService._();
    return _instance!;
  }

  /// Inicializa el servicio
  Future<void> initialize() async {
    // Configurar Crashlytics
    FlutterError.onError = _crashlytics.recordFlutterFatalError;
    
    // Errores asíncronos
    PlatformDispatcher.instance.onError = (error, stack) {
      _crashlytics.recordError(error, stack, fatal: true);
      return true;
    };

    debugPrint('[Analytics] Inicializado');
  }

  // ==================== ANALYTICS ====================

  /// Log de evento genérico
  Future<void> logEvent({
    required String name,
    Map<String, Object>? parameters,
  }) async {
    try {
      await _analytics.logEvent(
        name: name,
        parameters: parameters,
      );
      debugPrint('[Analytics] Evento: $name');
    } catch (e) {
      debugPrint('[Analytics] Error: $e');
    }
  }

  /// Log de error
  Future<void> logError({
    required String error,
    StackTrace? stackTrace,
    bool fatal = false,
  }) async {
    try {
      await _crashlytics.recordError(
        error,
        stackTrace,
        fatal: fatal,
      );
      debugPrint('[Analytics] Error registrado: $error');
    } catch (e) {
      debugPrint('[Analytics] Error al registrar error: $e');
    }
  }

  /// Log de pantalla
  Future<void> logScreenView({
    required String screenName,
    String? screenClass,
  }) async {
    await _analytics.logScreenView(
      screenName: screenName,
      screenClass: screenClass,
    );
    debugPrint('[Analytics] Pantalla: $screenName');
  }

  /// Log de login
  Future<void> logLogin({required String method}) async {
    await _analytics.logLogin(loginMethod: method);
  }

  /// Log de compra/orden
  Future<void> logPurchase({
    required double value,
    required String currency,
    String? transactionId,
    Map<String, dynamic>? items,
  }) async {
    await _analytics.logPurchase(
      value: value,
      currency: currency,
      transactionId: transactionId,
    );
  }

  /// Establece propiedades de usuario
  Future<void> setUserProperties({
    required String userId,
    String? userRole,
    String? companyId,
  }) async {
    await _analytics.setUserId(id: userId);
    
    if (userRole != null) {
      await _analytics.setUserProperty(
        name: 'user_role',
        value: userRole,
      );
    }
    
    if (companyId != null) {
      await _analytics.setUserProperty(
        name: 'company_id',
        value: companyId,
      );
    }
  }

  // ==================== EVENTOS ESPECÍFICOS ====================

  /// Orden creada
  Future<void> logOrderCreated({
    required int orderId,
    required int tableId,
    required String orderType,
  }) async {
    await logEvent(
      name: 'order_created',
      parameters: {
        'order_id': orderId,
        'table_id': tableId,
        'order_type': orderType,
      },
    );
  }

  /// Item agregado a orden
  Future<void> logItemAdded({
    required int productId,
    required String productName,
    required int quantity,
    required double price,
  }) async {
    await logEvent(
      name: 'item_added',
      parameters: {
        'product_id': productId,
        'product_name': productName,
        'quantity': quantity,
        'price': price,
      },
    );
  }

  /// Modificador agregado
  Future<void> logModifierAdded({
    required int modifierId,
    required String modifierName,
    required double priceAdjustment,
  }) async {
    await logEvent(
      name: 'modifier_added',
      parameters: {
        'modifier_id': modifierId,
        'modifier_name': modifierName,
        'price_adjustment': priceAdjustment,
      },
    );
  }

  /// Orden enviada a cocina
  Future<void> logOrderSentToKitchen({
    required int orderId,
    required String station,
  }) async {
    await logEvent(
      name: 'order_sent_to_kitchen',
      parameters: {
        'order_id': orderId,
        'station': station,
      },
    );
  }

  /// Cuenta dividida
  Future<void> logBillSplit({
    required int orderId,
    required int splitCount,
    required String splitType,
  }) async {
    await logEvent(
      name: 'bill_split',
      parameters: {
        'order_id': orderId,
        'split_count': splitCount,
        'split_type': splitType,
      },
    );
  }

  /// Orden pagada
  Future<void> logOrderPaid({
    required int orderId,
    required double amount,
    required String paymentMethod,
  }) async {
    await logEvent(
      name: 'order_paid',
      parameters: {
        'order_id': orderId,
        'amount': amount,
        'payment_method': paymentMethod,
      },
    );
    
    // También log como purchase
    await logPurchase(
      value: amount,
      currency: 'COP',
      transactionId: orderId.toString(),
    );
  }

  // ==================== CRASH REPORTING ====================

  /// Reporta error no fatal
  Future<void> recordError(
    dynamic exception,
    StackTrace? stack, {
    String? reason,
    bool fatal = false,
  }) async {
    await _crashlytics.recordError(
      exception,
      stack,
      reason: reason,
      fatal: fatal,
    );
    debugPrint('[Crashlytics] Error reportado: $exception');
  }

  /// Log personalizado
  Future<void> log(String message) async {
    await _crashlytics.log(message);
  }

  /// Establece key-value personalizado
  Future<void> setCustomKey(String key, dynamic value) async {
    await _crashlytics.setCustomKey(key, value);
  }

  /// Establece ID de usuario para crashes
  Future<void> setCrashlyticsUserId(String userId) async {
    await _crashlytics.setUserIdentifier(userId);
  }

  /// Fuerza un crash (solo para testing)
  void forceCrash() {
    _crashlytics.crash();
  }
}

/// Extension para facilitar uso
extension AnalyticsExtension on AnalyticsService {
  /// Wrapper para ejecutar código con tracking de errores
  Future<T> trackErrors<T>(
    Future<T> Function() action, {
    String? context,
  }) async {
    try {
      return await action();
    } catch (e, stack) {
      await recordError(e, stack, reason: context);
      rethrow;
    }
  }
}
