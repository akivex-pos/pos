class ScannedPurchaseOrderItem {
  final int purchaseOrderItemId;
  final int productId;
  final String productName;
  final int expectedQuantity;
  final double unitPrice;
  final String supplierName;

  ScannedPurchaseOrderItem({
    required this.purchaseOrderItemId,
    required this.productId,
    required this.productName,
    required this.expectedQuantity,
    required this.unitPrice,
    required this.supplierName,
  });

  factory ScannedPurchaseOrderItem.fromJson(Map<String, dynamic> json) {
    return ScannedPurchaseOrderItem(
      purchaseOrderItemId: json['id'] ?? json['purchaseOrderItemId'] ?? 0,
      productId: json['productId'] ?? 0,
      productName: json['productName'] ?? 'N/A',
      expectedQuantity: (json['quantity'] ?? json['expectedQuantity'] as num?)?.toInt() ?? 0,
      unitPrice: (json['unitPrice'] ?? json['unitCost'] as num?)?.toDouble() ?? 0.0,
      supplierName: json['supplierName'] ?? 'N/A',
    );
  }
}