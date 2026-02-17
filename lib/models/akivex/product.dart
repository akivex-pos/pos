class Product {
  final int id;
  final String name;
  final double price;
  final ProductType type;
  final int? stock;
  final String? barcode;
  
  // Campos adicionales del backend según auditoría
  final String? description;
  final int? lowStockThreshold;
  final int? companyId;
  final int? categoryId;
  final String? categoryName;
  final String? imageUrl;
  final int? supplierId;
  final String? sku;
  final double? lastPurchasePrice;
  final double? averageCost;
  final List<dynamic>? recipeItems;

  Product({
    required this.id,
    required this.name,
    required this.price,
    required this.type,
    this.stock,
    this.barcode,
    this.description,
    this.lowStockThreshold,
    this.companyId,
    this.categoryId,
    this.categoryName,
    this.imageUrl,
    this.supplierId,
    this.sku,
    this.lastPurchasePrice,
    this.averageCost,
    this.recipeItems,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'] as int,
      name: json['name'] as String,
      price: (json['price'] as num).toDouble(),
      type: ProductType.fromString(json['type'] as String),
      stock: json['stock'] as int?,
      barcode: json['barcode'] as String?,
      description: json['description'] as String?,
      lowStockThreshold: json['lowStockThreshold'] as int?,
      companyId: json['companyId'] as int?,
      categoryId: json['categoryId'] as int?,
      categoryName: json['categoryName'] as String?,
      imageUrl: json['imageUrl'] as String?,
      supplierId: json['supplierId'] as int?,
      sku: json['sku'] as String?,
      lastPurchasePrice: json['lastPurchasePrice'] != null
          ? (json['lastPurchasePrice'] as num).toDouble()
          : null,
      averageCost: json['averageCost'] != null
          ? (json['averageCost'] as num).toDouble()
          : null,
      recipeItems: json['recipeItems'] as List<dynamic>?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'price': price,
      'type': type.value,
      if (stock != null) 'stock': stock,
      if (barcode != null) 'barcode': barcode,
      if (description != null) 'description': description,
      if (lowStockThreshold != null) 'lowStockThreshold': lowStockThreshold,
      if (companyId != null) 'companyId': companyId,
      if (categoryId != null) 'categoryId': categoryId,
      if (categoryName != null) 'categoryName': categoryName,
      if (imageUrl != null) 'imageUrl': imageUrl,
      if (supplierId != null) 'supplierId': supplierId,
      if (sku != null) 'sku': sku,
      if (lastPurchasePrice != null) 'lastPurchasePrice': lastPurchasePrice,
      if (averageCost != null) 'averageCost': averageCost,
      if (recipeItems != null) 'recipeItems': recipeItems,
    };
  }
}

enum ProductType {
  stockable('STOCKABLE'),
  service('SERVICE'),
  composed('COMPOSED');

  final String value;
  const ProductType(this.value);

  static ProductType fromString(String value) {
    return ProductType.values.firstWhere(
      (type) => type.value == value,
      orElse: () => ProductType.stockable,
    );
  }
}
