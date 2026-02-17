class ProductModifier {
  final int id;
  final int productId;
  final String name;
  final String? description;
  final double priceAdjustment;
  final ModifierType type;
  final bool isActive;
  final int displayOrder;

  ProductModifier({
    required this.id,
    required this.productId,
    required this.name,
    this.description,
    required this.priceAdjustment,
    required this.type,
    required this.isActive,
    required this.displayOrder,
  });

  factory ProductModifier.fromJson(Map<String, dynamic> json) {
    return ProductModifier(
      id: json['id'] as int,
      productId: json['productId'] as int,
      name: json['name'] as String,
      description: json['description'] as String?,
      priceAdjustment: (json['priceAdjustment'] as num).toDouble(),
      type: ModifierType.fromString(json['type'] as String),
      isActive: json['isActive'] as bool,
      displayOrder: json['displayOrder'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'productId': productId,
      'name': name,
      'description': description,
      'priceAdjustment': priceAdjustment,
      'type': type.value,
      'isActive': isActive,
      'displayOrder': displayOrder,
    };
  }
}

enum ModifierType {
  addition('ADDITION'),
  removal('REMOVAL'),
  substitution('SUBSTITUTION'),
  preparation('PREPARATION');

  final String value;
  const ModifierType(this.value);

  static ModifierType fromString(String value) {
    return ModifierType.values.firstWhere(
      (type) => type.value == value,
      orElse: () => ModifierType.addition,
    );
  }
}
