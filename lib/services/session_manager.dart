// lib/services/session_manager.dart

import 'package:flutter/material.dart';

import 'storage/storage_service.dart';

/// Gestiona la sesión del usuario, incluyendo token, rol y preferencias locales.
class SessionManager {
  SessionManager();

  final SecureStorageService _storage = getSecureStorageService();

  static const String _keyToken = 'jwt_token';
  static const String _keyRole = 'user_role';
  static const String _keyThemeMode = 'theme_mode'; // 'light' | 'dark'

  Future<String?> getToken() {
    return _storage.read(key: _keyToken);
  }

  Future<void> saveSession({
    required String token,
    required String role,
  }) async {
    debugPrint(
      '[SessionManager] -> Guardando sesión. Rol: $role, token length: ${token.length}',
    );
    await _storage.write(key: _keyToken, value: token);
    await _storage.write(key: _keyRole, value: role);
  }

  Future<String?> getRole() {
    return _storage.read(key: _keyRole);
  }

  Future<bool> isLoggedIn() async {
    final token = await _storage.read(key: _keyToken);
    final logged = token != null && token.isNotEmpty;
    debugPrint('[SessionManager] -> isLoggedIn? $logged');
    return logged;
  }

  // Preferencia de tema -------------------------------------------------------

  Future<void> saveThemeMode(bool isDarkMode) async {
    await _storage.write(
      key: _keyThemeMode,
      value: isDarkMode ? 'dark' : 'light',
    );
  }

  Future<bool> loadIsDarkMode() async {
    final stored = await _storage.read(key: _keyThemeMode);
    if (stored == 'dark') return true;
    if (stored == 'light') return false;
    return false; // por defecto tema claro
  }

  /// Borra todos los datos de la sesión (sin navegar).
  Future<void> clearSession() async {
    debugPrint('[SessionManager] -> clearSession() llamado. Borrando storage.');
    await _storage.deleteAll();
  }
}
