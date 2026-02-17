// lib/services/auth_service.dart

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:jwt_decode/jwt_decode.dart';

import '../models/auth_user.dart';
import 'navigation_service.dart';
import '../login_screen.dart';
import 'session_manager.dart';

class AuthService with ChangeNotifier {
  AuthService._internal();
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;

  final SessionManager _sessionManager = SessionManager();

  CurrentUser? _currentUser;
  bool _isInitialized = false;
  bool _isDarkMode = false;

  CurrentUser? get currentUser => _currentUser;
  bool get isLoggedIn => _currentUser != null;
  bool get isInitialized => _isInitialized;
  bool get isDarkMode => _isDarkMode;

  Future<void> initialize() async {
    debugPrint('[AuthService] -> Inicializando servicio...');

    _isDarkMode = await _sessionManager.loadIsDarkMode();

    final token = await _sessionManager.getToken();
    final storedRole = await _sessionManager.getRole();

    debugPrint('[AuthService] -> Token almacenado: ${token != null ? 'presente' : 'null'}');
    debugPrint('[AuthService] -> Rol almacenado: $storedRole');

    if (token != null && token.isNotEmpty) {
      try {
        if (Jwt.isExpired(token)) {
          debugPrint('[AuthService] -> Token expirado. Limpiando sesión.');
          await _clearSessionOnly();
        } else {
          debugPrint(
            '[AuthService] -> Token válido encontrado. Decodificando...',
          );
          final payload = Jwt.parseJwt(token);
          debugPrint('[AuthService] -> Payload restaurado: $payload');

          final roleString = (storedRole ?? '').toUpperCase();
          if (roleString.isEmpty) {
            debugPrint(
              '[AuthService] -> Rol almacenado vacío. Limpiando sesión por seguridad.',
            );
            await _clearSessionOnly();
          } else {
            // IMPORTANTE: siempre usar fromJwtPayload, nunca CurrentUser(...)
            _currentUser = CurrentUser.fromJwtPayload(
              payload: payload,
              rawRole: roleString,
            );

            debugPrint(
              '[AuthService] -> Usuario restaurado: ${_currentUser?.username}, '
                  'rol: ${_currentUser?.role}, '
                  'companyId: ${_currentUser?.companyId}, '
                  'tenantId: ${_currentUser?.tenantId}',
            );
          }
        }
      } catch (e) {
        debugPrint(
          '[AuthService] -> ERROR al decodificar token almacenado: $e. '
              'Limpiando sesión.',
        );
        await _clearSessionOnly();
      }
    } else {
      debugPrint('[AuthService] -> No se encontró token en storage.');
      _currentUser = null;
    }

    _isInitialized = true;
    debugPrint(
      '[AuthService] -> Inicialización completa. '
          '¿Logueado?: $isLoggedIn, isDarkMode: $_isDarkMode',
    );
    notifyListeners();
  }

  Future<void> login({
    required String token,
    required String role,
    required String username,
  }) async {
    debugPrint('[AuthService] -> Proceso de login iniciado.');

    // Siempre sobreescribe sesión previa
    await _sessionManager.saveSession(token: token, role: role);

    try {
      final payload = Jwt.parseJwt(token);
      debugPrint('[AuthService] -> Payload login: $payload');

      final email = (payload['sub'] as String?) ?? username;
      final normalizedRole = role.toUpperCase();

      if (normalizedRole.isEmpty) {
        throw Exception('Rol vacío o inválido recibido en login.');
      }

      _currentUser = CurrentUser.fromJwtPayload(
        payload: {
          ...payload,
          'username': payload['username'] ?? username,
          'sub': email,
        },
        rawRole: normalizedRole,
      );

      debugPrint(
        '[AuthService] -> Login exitoso: ${_currentUser?.username}, '
            'rol: ${_currentUser?.role}, '
            'companyId: ${_currentUser?.companyId}, '
            'tenantId: ${_currentUser?.tenantId}',
      );
    } catch (e) {
      debugPrint(
        '[AuthService] -> ERROR al decodificar token durante login: $e. '
            'Limpiando sesión.',
      );
      await _clearSessionOnly();
      // Si quieres manejar error en LoginScreen, puedes rethrow aquí.
      // rethrow;
    }

    debugPrint(
      '[AuthService] -> Login finalizado. Notificando a los listeners. '
          '¿Logueado ahora?: $isLoggedIn',
    );
    notifyListeners();
    // AppEntry decide pantalla según isLoggedIn.
  }

  Future<void> logout() async {
    debugPrint('[AuthService] -> Proceso de logout iniciado.');
    await _safeLogout(clearNavigation: true);
    debugPrint(
      '[AuthService] -> Logout finalizado. Notificando a los listeners.',
    );
    notifyListeners();
  }

  /// Limpia sesión en storage y en memoria sin navegar.
  Future<void> _clearSessionOnly() async {
    debugPrint('[AuthService] -> _clearSessionOnly() llamado.');
    await _sessionManager.clearSession();
    _currentUser = null;
  }

  /// Limpia sesión en storage y en memoria.
  /// Si [clearNavigation] es true, fuerza navegación al LoginScreen.
  Future<void> _safeLogout({required bool clearNavigation}) async {
    await _clearSessionOnly();

    if (clearNavigation) {
      final nav = NavigationService.navigatorKey.currentState;
      debugPrint('[AuthService] -> Navegando a LoginScreen tras logout.');
      nav?.pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const LoginScreen()),
            (route) => false,
      );
    }
  }

  /// Alterna el modo oscuro y lo persiste en SessionManager.
  Future<void> toggleDarkMode() async {
    _isDarkMode = !_isDarkMode;
    await _sessionManager.saveThemeMode(_isDarkMode);
    debugPrint(
      '[AuthService] -> Tema cambiado. isDarkMode: $_isDarkMode',
    );
    notifyListeners();
  }
}
