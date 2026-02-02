// lib/services/storage/storage_service_web.dart
import 'package:universal_html/html.dart' as html;
import 'secure_storage_service.dart';

class SecureStorageWeb implements SecureStorageService {
  final _storage = html.window.localStorage;

  @override
  Future<void> write({required String key, required String value}) async {
    _storage[key] = value;
  }

  @override
  Future<String?> read({required String key}) async {
    return _storage[key];
  }

  @override
  Future<void> deleteAll() async {
    // Simulamos deleteAll borrando las claves que usamos
    _storage.remove('jwt_token');
    _storage.remove('user_role');
  }
}

// Función "factory" que devuelve la implementación web
SecureStorageService getSecureStorageService() => SecureStorageWeb();
