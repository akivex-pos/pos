class Shift {
  final int? id;
  final int userId;
  final DateTime startTime;
  final DateTime? endTime;
  final double initialCash;
  final double? finalCash;
  final String status; // "OPEN", "CLOSED"
  final double totalSalesCash;
  final double totalSalesCard;
  final double totalSalesTransfer;
  final double difference;

  Shift({
    this.id,
    required this.userId,
    required this.startTime,
    this.endTime,
    required this.initialCash,
    this.finalCash,
    required this.status,
    this.totalSalesCash = 0.0,
    this.totalSalesCard = 0.0,
    this.totalSalesTransfer = 0.0,
    this.difference = 0.0,
  });

  factory Shift.fromJson(Map<String, dynamic> json) {
    return Shift(
      id: json['id'],
      userId: json['userId'],
      startTime: DateTime.parse(json['startTime']),
      endTime: json['endTime'] != null ? DateTime.parse(json['endTime']) : null,
      initialCash: (json['initialCash'] as num).toDouble(),
      finalCash: json['finalCash'] != null ? (json['finalCash'] as num).toDouble() : null,
      status: json['status'],
      totalSalesCash: (json['totalSalesCash'] as num?)?.toDouble() ?? 0.0,
      totalSalesCard: (json['totalSalesCard'] as num?)?.toDouble() ?? 0.0,
      totalSalesTransfer: (json['totalSalesTransfer'] as num?)?.toDouble() ?? 0.0,
      difference: (json['difference'] as num?)?.toDouble() ?? 0.0,
    );
  }
}
