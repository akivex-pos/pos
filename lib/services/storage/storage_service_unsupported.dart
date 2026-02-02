// lib/services/storage/storage_service_unsupported.dart
import 'secure_storage_service.dart';

class SecureStorageUnsupported implements SecureStorageService {
  @override
  Future<void> write({required String key, required String value}) async {
    throw UnimplementedError('Secure storage is not supported on this platform.');
  }

  @override
  Future<String?> read({required String key}) async {
    throw UnimplementedError('Secure storage is not supported on this platform.');
  }

  @override
  Future<void> deleteAll() async {
    throw UnimplementedError('Secure storage is not supported on this platform.');
  }
}

SecureStorageService getSecureStorageService() => SecureStorageUnsupported();
