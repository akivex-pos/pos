import 'package:flutter/foundation.dart';

/// Configuración centralizada de la aplicación
/// Soporta múltiples entornos (dev, staging, prod)
class AppConfig {
  final String apiBaseUrl;
  final String wsBaseUrl;
  final Duration connectTimeout;
  final Duration receiveTimeout;
  final bool enableLogging;
  final int? tenantId;

  const AppConfig({
    required this.apiBaseUrl,
    required this.wsBaseUrl,
    this.connectTimeout = const Duration(seconds: 30),
    this.receiveTimeout = const Duration(seconds: 30),
    this.enableLogging = true,
    this.tenantId,
  });

  /// Configuración para desarrollo
  factory AppConfig.development() {
    return const AppConfig(
      apiBaseUrl: 'http://192.168.2.33:8080/api',
      wsBaseUrl: 'ws://192.168.2.33:8080/ws',
      enableLogging: true,
    );
  }

  /// Configuración para staging
  factory AppConfig.staging() {
    return const AppConfig(
      apiBaseUrl: 'https://staging-api.akivex.com/api',
      wsBaseUrl: 'wss://staging-api.akivex.com/ws',
      enableLogging: true,
    );
  }

  /// Configuración para producción
  factory AppConfig.production() {
    return const AppConfig(
      apiBaseUrl: 'https://api.akivex.com/api',
      wsBaseUrl: 'wss://api.akivex.com/ws',
      enableLogging: false,
    );
  }

  /// Obtiene la configuración según el entorno
  static AppConfig get current {
    if (kReleaseMode) {
      return AppConfig.production();
    } else if (kProfileMode) {
      return AppConfig.staging();
    } else {
      return AppConfig.development();
    }
  }

  AppConfig copyWith({
    String? apiBaseUrl,
    String? wsBaseUrl,
    Duration? connectTimeout,
    Duration? receiveTimeout,
    bool? enableLogging,
    int? tenantId,
  }) {
    return AppConfig(
      apiBaseUrl: apiBaseUrl ?? this.apiBaseUrl,
      wsBaseUrl: wsBaseUrl ?? this.wsBaseUrl,
      connectTimeout: connectTimeout ?? this.connectTimeout,
      receiveTimeout: receiveTimeout ?? this.receiveTimeout,
      enableLogging: enableLogging ?? this.enableLogging,
      tenantId: tenantId ?? this.tenantId,
    );
  }
}
