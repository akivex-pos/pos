import 'models/supplier.dart';

enum ProductType { STOCKABLE, SERVICE, COMPOSED }

class Product {
  final int? id;
  final String name;
  final String description;
  final double price;

  /// Nombre legible de la categoría (para mostrar en la UI)
  final String category;

  /// ID numérico de la categoría (para enviar al backend)
  final int categoryId;

  final int stock;
  final int lowStockThreshold;
  final bool active;
  final Supplier? supplier;
  final double lastPurchasePrice;

  // Nuevos campos para el Modelo Universal
  final ProductType type;
  final String? sku;
  final String? barcode;

  Product({
    this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.category,
    required this.categoryId,
    required this.stock,
    required this.lowStockThreshold,
    required this.active,
    this.supplier,
    required this.lastPurchasePrice,
    this.type = ProductType.STOCKABLE, // Por defecto es stockable para compatibilidad
    this.sku,
    this.barcode,
  });

  // Getter de conveniencia para la UI
  bool get isService => type == ProductType.SERVICE;

  factory Product.fromJson(Map<String, dynamic> json) {
    // Nombre de categoría (para mostrar)
    String categoryName = 'GENERAL';
    int categoryId = 0;

    if (json['category'] != null) {
      final cat = json['category'];
      if (cat is String) {
        // Backend podría enviarla como string plano
        categoryName = cat;
      } else if (cat is Map) {
        if (cat['name'] != null) {
          categoryName = cat['name'] as String;
        }
        if (cat['id'] != null) {
          categoryId = (cat['id'] as num).toInt();
        }
      }
    }

    // Fallback: si backend ya expone categoryId plano (ej: product.categoryId)
    if (categoryId == 0 && json['categoryId'] != null) {
      categoryId = (json['categoryId'] as num).toInt();
    }

    // Mapeo del tipo de producto
    ProductType productType = ProductType.STOCKABLE;
    if (json['type'] != null) {
      final typeStr = json['type'].toString().toUpperCase();
      productType = ProductType.values.firstWhere(
        (e) => e.name == typeStr,
        orElse: () => ProductType.STOCKABLE,
      );
    }

    return Product(
      id: json['id'] as int?,
      name: (json['name'] as String?) ?? 'Producto sin nombre',
      description:
      (json['description'] as String?) ?? 'Sin descripción',
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      category: categoryName.toUpperCase(),
      categoryId: categoryId,
      stock: (json['stock'] as num?)?.toInt() ?? 0,
      lowStockThreshold:
      (json['lowStockThreshold'] as num?)?.toInt() ?? 5,
      active: (json['active'] as bool?) ?? true,
      supplier: json['supplier'] != null
          ? Supplier.fromJson(json['supplier'] as Map<String, dynamic>)
          : null,
      lastPurchasePrice:
      (json['lastPurchasePrice'] as num?)?.toDouble() ?? 0.0,
      type: productType,
      sku: json['sku'] as String?,
      barcode: json['barcode'] as String?,
    );
  }

  Product copyWith({
    int? id,
    String? name,
    String? description,
    double? price,
    String? category,
    int? categoryId,
    int? stock,
    int? lowStockThreshold,
    bool? active,
    Supplier? supplier,
    double? lastPurchasePrice,
    ProductType? type,
    String? sku,
    String? barcode,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      price: price ?? this.price,
      category: category ?? this.category,
      categoryId: categoryId ?? this.categoryId,
      stock: stock ?? this.stock,
      lowStockThreshold:
      lowStockThreshold ?? this.lowStockThreshold,
      active: active ?? this.active,
      supplier: supplier ?? this.supplier,
      lastPurchasePrice:
      lastPurchasePrice ?? this.lastPurchasePrice,
      type: type ?? this.type,
      sku: sku ?? this.sku,
      barcode: barcode ?? this.barcode,
    );
  }

  /// Convierte a JSON listo para enviar al backend en create/update
  Map<String, dynamic> toRequestJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'price': price,
      'categoryId': categoryId,
      'stock': stock,
      'lowStockThreshold': lowStockThreshold,
      'active': active,
      'lastPurchasePrice': lastPurchasePrice,
      'type': type.name, // Enviamos el nombre del enum (STOCKABLE, SERVICE, etc.)
      'sku': sku,
      'barcode': barcode,
    };
  }
}
