class ShiftTotal {
  final String paymentMethod; // "CASH", "CARD", "NEQUI", etc.
  final double expectedAmount;
  final double reportedAmount;
  final double difference;

  const ShiftTotal({
    required this.paymentMethod,
    required this.expectedAmount,
    required this.reportedAmount,
    required this.difference,
  });

  factory ShiftTotal.fromJson(Map<String, dynamic> json) {
    double _d(dynamic v) =>
        v is num ? v.toDouble() : double.tryParse(v?.toString() ?? '0') ?? 0;

    return ShiftTotal(
      paymentMethod: json['paymentMethod'] as String,
      expectedAmount: _d(json['expectedAmount']),
      reportedAmount: _d(json['reportedAmount']),
      difference: _d(json['difference']),
    );
  }
}
