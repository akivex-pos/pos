class ProfitabilityReport {
  final double totalInventoryValue;        // inversión total en inventario
  final double averageBusinessMargin;      // margen promedio (0–1 o 0–100 según backend)
  final String starProduct;                // nombre del plato estrella
  final List<ProductProfit> top5ProfitableProducts;
  final List<ProductProfit> allProductMargins;

  // campos adicionales útiles (por si solo recibes estos)
  final double totalRevenue;
  final double totalCost;
  final double netProfit;
  final double profitMargin;

  ProfitabilityReport({
    required this.totalInventoryValue,
    required this.averageBusinessMargin,
    required this.starProduct,
    required this.top5ProfitableProducts,
    required this.allProductMargins,
    required this.totalRevenue,
    required this.totalCost,
    required this.netProfit,
    required this.profitMargin,
  });

  factory ProfitabilityReport.fromJson(Map<String, dynamic> json) {
    final topList = (json['top5ProfitableProducts'] as List<dynamic>?)
        ?.map((item) =>
        ProductProfit.fromJson(item as Map<String, dynamic>))
        .toList() ??
        <ProductProfit>[];

    final allList = (json['allProductMargins'] as List<dynamic>?)
        ?.map((item) =>
        ProductProfit.fromJson(item as Map<String, dynamic>))
        .toList() ??
        <ProductProfit>[];

    return ProfitabilityReport(
      // si el backend no envía totalInventoryValue, usa totalCost como aproximación
      totalInventoryValue:
      (json['totalInventoryValue'] as num?)?.toDouble() ??
          (json['totalCost'] as num?)?.toDouble() ??
          0.0,
      // si no envía averageBusinessMargin, usa profitMargin
      averageBusinessMargin:
      (json['averageBusinessMargin'] as num?)?.toDouble() ??
          (json['profitMargin'] as num?)?.toDouble() ??
          0.0,
      starProduct: (json['starProduct'] as String?) ??
          'N/A',
      top5ProfitableProducts: topList,
      allProductMargins: allList,
      totalRevenue:
      (json['totalRevenue'] as num?)?.toDouble() ?? 0.0,
      totalCost:
      (json['totalCost'] as num?)?.toDouble() ?? 0.0,
      netProfit:
      (json['netProfit'] as num?)?.toDouble() ?? 0.0,
      profitMargin:
      (json['profitMargin'] as num?)?.toDouble() ?? 0.0,
    );
  }

  static ProfitabilityReport empty() {
    return ProfitabilityReport(
      totalInventoryValue: 0,
      averageBusinessMargin: 0,
      starProduct: 'N/A',
      top5ProfitableProducts: const [],
      allProductMargins: const [],
      totalRevenue: 0,
      totalCost: 0,
      netProfit: 0,
      profitMargin: 0,
    );
  }
}

class ProductProfit {
  final String productName;
  final double profitPerUnit;
  final double profitMarginPercentage; // 0–100
  final double totalNetProfit;

  ProductProfit({
    required this.productName,
    required this.profitPerUnit,
    required this.profitMarginPercentage,
    required this.totalNetProfit,
  });

  factory ProductProfit.fromJson(Map<String, dynamic> json) {
    return ProductProfit(
      productName: (json['productName'] as String?) ?? 'N/A',
      profitPerUnit:
      (json['profitPerUnit'] as num?)?.toDouble() ?? 0.0,
      profitMarginPercentage:
      (json['profitMarginPercentage'] as num?)?.toDouble() ??
          // si tu API envía margin en 0–1:
          ((json['margin'] as num?)?.toDouble() ?? 0.0) * 100,
      totalNetProfit:
      (json['totalNetProfit'] as num?)?.toDouble() ?? 0.0,
    );
  }
}
