// lib/services/storage/storage_service_native.dart
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'secure_storage_service.dart';

class SecureStorageNative implements SecureStorageService {
  final _storage = const FlutterSecureStorage();

  @override
  Future<void> write({required String key, required String value}) {
    return _storage.write(key: key, value: value);
  }

  @override
  Future<String?> read({required String key}) {
    return _storage.read(key: key);
  }

  @override
  Future<void> deleteAll() {
    return _storage.deleteAll();
  }
}

// Función "factory" que devuelve la implementación nativa
SecureStorageService getSecureStorageService() => SecureStorageNative();
