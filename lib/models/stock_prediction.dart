import 'supplier.dart';

class StockPrediction {
  final int productId;
  final String productName;
  final double salesVelocity; // Unidades por hora
  final DateTime estimatedDepletionTime;
  final double potentialLoss;
  final int suggestedReorderQuantity;
  final Supplier? supplier;

  StockPrediction({
    required this.productId,
    required this.productName,
    required this.salesVelocity,
    required this.estimatedDepletionTime,
    required this.potentialLoss,
    required this.suggestedReorderQuantity,
    this.supplier,
  });

  factory StockPrediction.fromJson(Map<String, dynamic> json) {
    return StockPrediction(
      productId: json['productId'],
      productName: json['productName'] ?? 'N/A',
      salesVelocity: (json['salesVelocity'] as num?)?.toDouble() ?? 0.0,
      estimatedDepletionTime: DateTime.parse(json['estimatedDepletionTime']),
      potentialLoss: (json['potentialLoss'] as num?)?.toDouble() ?? 0.0,
      suggestedReorderQuantity: (json['suggestedReorderQuantity'] as num?)?.toInt() ?? 0,
      supplier: json['supplier'] != null ? Supplier.fromJson(json['supplier']) : null,
    );
  }
}
