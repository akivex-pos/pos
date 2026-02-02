// lib/services/dio_interceptor.dart

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'navigation_service.dart';
import 'session_manager.dart';

class DioInterceptor extends Interceptor {
  final SessionManager _sessionManager = SessionManager();

  bool _isAuthPath(String path) {
    // Ajusta rutas si cambian, pero mantén esta idea:
    // no adjuntar token en auth/login ni en auth/register-saas
    return path.contains('/auth/login') ||
        path.contains('/auth/register-saas');
  }

  @override
  void onRequest(
      RequestOptions options,
      RequestInterceptorHandler handler,
      ) async {
    // No adjuntar token en endpoints de autenticación
    if (_isAuthPath(options.path)) {
      debugPrint(
        '[DioInterceptor] -> Request[${options.method}] a ${options.path} | SIN token (endpoint auth)',
      );
      return super.onRequest(options, handler);
    }

    final token = await _sessionManager.getToken();
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
      debugPrint(
        '[DioInterceptor] -> Request[${options.method}] a ${options.path} | Token adjuntado',
      );
    } else {
      debugPrint(
        '[DioInterceptor] -> Request[${options.method}] a ${options.path} | Sin token',
      );
    }
    super.onRequest(options, handler);
  }

  @override
  void onResponse(
      Response response,
      ResponseInterceptorHandler handler,
      ) {
    debugPrint(
      '[DioInterceptor] <- Response[${response.statusCode}] de ${response.requestOptions.path}',
    );
    super.onResponse(response, handler);
  }

  @override
  void onError(
      DioException err,
      ErrorInterceptorHandler handler,
      ) async {
    debugPrint(
      '[DioInterceptor] <- ERROR[${err.response?.statusCode}] de ${err.requestOptions.path}',
    );
    debugPrint(
      '[DioInterceptor] <- Causa del Error: ${err.response?.data}',
    );

    if (err.response?.statusCode == 401 || err.response?.statusCode == 403) {
      debugPrint(
        '[DioInterceptor] <- Permiso denegado (401/403). Limpiando sesión local.',
      );

      // Solo limpiamos la sesión persistida aquí.
      await _sessionManager.clearSession();

      final context = NavigationService.navigatorKey.currentContext;
      if (context != null && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Sesión expirada o permisos insuficientes.'),
            backgroundColor: Colors.red,
          ),
        );
      }

      // La navegación al LoginScreen la controla AuthService (logout/initialize).
    }

    super.onError(err, handler);
  }
}
