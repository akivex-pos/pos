// lib/sales_summary_model.dart

class SalesSummary {
  final double totalSales;
  final double cashSales;
  final double cardSales;
  final double transferSales;
  final int orderCount;
  final double averageTicket; // Promedio por orden
  final int activeTables;
  final int lowStockCount;

  SalesSummary({
    required this.totalSales,
    required this.cashSales,
    required this.cardSales,
    required this.transferSales,
    required this.orderCount,
    required this.averageTicket,
    required this.activeTables,
    required this.lowStockCount,
  });

  factory SalesSummary.fromJson(Map<String, dynamic> json) {
    double _toDouble(dynamic v) =>
        v is num ? v.toDouble() : double.tryParse(v?.toString() ?? '0') ?? 0;

    int _toInt(dynamic v) =>
        v is num ? v.toInt() : int.tryParse(v?.toString() ?? '0') ?? 0;

    return SalesSummary(
      totalSales: _toDouble(json['totalSales']),
      cashSales: _toDouble(json['cashSales']),
      cardSales: _toDouble(json['cardSales']),
      transferSales: _toDouble(json['transferSales']),
      orderCount: _toInt(json['orderCount']),
      averageTicket: _toDouble(json['averageTicket']),
      activeTables: _toInt(json['activeTables']),
      lowStockCount: _toInt(json['lowStockCount']),
    );
  }

  static SalesSummary empty() {
    return SalesSummary(
      totalSales: 0,
      cashSales: 0,
      cardSales: 0,
      transferSales: 0,
      orderCount: 0,
      averageTicket: 0,
      activeTables: 0,
      lowStockCount: 0,
    );
  }
}
