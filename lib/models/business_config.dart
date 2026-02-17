enum BusinessType { GASTRO, RETAIL, SERVICE }

class BusinessConfig {
  final BusinessType businessType;
  final bool enableKitchen;
  final bool enableTables;
  final String currencySymbol;

  BusinessConfig({
    required this.businessType,
    required this.enableKitchen,
    required this.enableTables,
    required this.currencySymbol,
  });

  factory BusinessConfig.fromJson(Map<String, dynamic> json) {
    return BusinessConfig(
      businessType: _parseType(json['businessType']),
      enableKitchen: json['enableKitchen'] ?? false,
      enableTables: json['enableTables'] ?? false,
      currencySymbol: json['currencySymbol'] ?? '\$',
    );
  }

  static BusinessType _parseType(String? type) {
    switch (type?.toUpperCase()) {
      case 'RETAIL':
        return BusinessType.RETAIL;
      case 'SERVICE':
        return BusinessType.SERVICE;
      case 'GASTRO':
      default:
        return BusinessType.GASTRO;
    }
  }

  // Configuración por defecto (Gastro) para cuando no hay datos o error
  static BusinessConfig defaultGastro() {
    return BusinessConfig(
      businessType: BusinessType.GASTRO,
      enableKitchen: true,
      enableTables: true,
      currencySymbol: '\$',
    );
  }
}
