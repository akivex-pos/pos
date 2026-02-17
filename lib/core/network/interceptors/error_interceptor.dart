import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

/// Interceptor para manejo centralizado de errores
class ErrorInterceptor extends Interceptor {
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    // Log del error
    debugPrint('[ErrorInterceptor] ${err.type}: ${err.message}');

    // Aquí puedes agregar lógica adicional:
    // - Reportar a Sentry/Firebase Crashlytics
    // - Mostrar notificaciones globales
    // - Retry automático
    // - etc.

    handler.next(err);
  }
}
