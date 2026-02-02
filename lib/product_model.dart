import 'models/supplier.dart';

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
  });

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
    );
  }

  /// Convierte a JSON listo para enviar al backend en create/update
  Map<String, dynamic> toRequestJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'price': price,
      'categoryId': categoryId,        // <--- clave para el PUT
      'stock': stock,
      'lowStockThreshold': lowStockThreshold,
      'active': active,
      'lastPurchasePrice': lastPurchasePrice,
      // supplier suele manejarse por otro flujo; se omite aquí salvo que tu DTO lo requiera
    };
  }
}
