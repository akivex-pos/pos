import 'package:flutter/material.dart';
import '../api_service.dart';
import '../models/business_config.dart';

class ConfigProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  BusinessConfig? _config;
  bool _isLoading = true;
  bool _isInitialized = false;

  BusinessConfig? get config => _config;
  bool get isLoading => _isLoading;
  bool get isInitialized => _isInitialized;
  
  // Getters de conveniencia para la UI
  bool get isGastro => _config?.businessType == BusinessType.GASTRO;
  bool get isRetail => _config?.businessType == BusinessType.RETAIL || _config?.businessType == BusinessType.SERVICE;

  Future<void> loadConfig() async {
    if (_isInitialized) return; // Evitar recargas innecesarias
    
    _isLoading = true;
    notifyListeners();
    
    try {
      _config = await _apiService.getBusinessRules();
      debugPrint('[ConfigProvider] -> Configuración cargada: ${_config?.businessType.name}');
    } catch (e) {
      debugPrint('[ConfigProvider] -> Error cargando config, usando GASTRO por defecto: $e');
      _config = BusinessConfig.defaultGastro(); // Fallback seguro
    } finally {
      _isLoading = false;
      _isInitialized = true;
      notifyListeners();
    }
  }
}
