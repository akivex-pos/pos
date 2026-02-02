// lib/services/storage/secure_storage_service.dart

abstract class SecureStorageService {
  Future<void> write({required String key, required String value});
  Future<String?> read({required String key});
  Future<void> deleteAll();
}
