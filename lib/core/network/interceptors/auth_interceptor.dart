import 'package:dio/dio.dart';
import '../../../services/session_manager.dart';

/// Interceptor para agregar token JWT a las peticiones
class AuthInterceptor extends Interceptor {
  final SessionManager _sessionManager = SessionManager();

  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    // Rutas que no requieren autenticación
    final publicPaths = ['/auth/login', '/auth/register', '/auth/register-saas'];
    
    if (publicPaths.any((path) => options.path.contains(path))) {
      return handler.next(options);
    }

    // Obtener token
    final token = await _sessionManager.getToken();
    
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }

    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    // Si es 401, limpiar sesión
    if (err.response?.statusCode == 401) {
      await _sessionManager.clearSession();
    }

    handler.next(err);
  }
}
