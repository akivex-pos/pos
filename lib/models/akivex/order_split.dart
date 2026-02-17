class OrderSplit {
  final int id;
  final int orderId;
  final int splitCount;
  final SplitType type;
  final double totalAmount;
  final List<OrderSplitPayment> payments;

  OrderSplit({
    required this.id,
    required this.orderId,
    required this.splitCount,
    required this.type,
    required this.totalAmount,
    required this.payments,
  });

  factory OrderSplit.fromJson(Map<String, dynamic> json) {
    return OrderSplit(
      id: json['id'] as int,
      orderId: json['orderId'] as int,
      splitCount: json['splitCount'] as int,
      type: SplitType.fromString(json['type'] as String),
      totalAmount: (json['totalAmount'] as num).toDouble(),
      payments: (json['payments'] as List<dynamic>)
          .map((payment) => OrderSplitPayment.fromJson(payment as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'orderId': orderId,
      'splitCount': splitCount,
      'type': type.value,
      'totalAmount': totalAmount,
      'payments': payments.map((payment) => payment.toJson()).toList(),
    };
  }
}

class OrderSplitPayment {
  final int id;
  final int splitNumber;
  final double amount;
  final String method;
  final PaymentStatus status;
  final DateTime? paidAt;

  OrderSplitPayment({
    required this.id,
    required this.splitNumber,
    required this.amount,
    required this.method,
    required this.status,
    this.paidAt,
  });

  factory OrderSplitPayment.fromJson(Map<String, dynamic> json) {
    return OrderSplitPayment(
      id: json['id'] as int,
      splitNumber: json['splitNumber'] as int,
      amount: (json['amount'] as num).toDouble(),
      method: json['method'] as String,
      status: PaymentStatus.fromString(json['status'] as String),
      paidAt: json['paidAt'] != null 
          ? DateTime.parse(json['paidAt'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'splitNumber': splitNumber,
      'amount': amount,
      'method': method,
      'status': status.value,
      'paidAt': paidAt?.toIso8601String(),
    };
  }
}

enum SplitType {
  equal('EQUAL'),
  byItem('BY_ITEM'),
  custom('CUSTOM');

  final String value;
  const SplitType(this.value);

  static SplitType fromString(String value) {
    return SplitType.values.firstWhere(
      (type) => type.value == value,
      orElse: () => SplitType.equal,
    );
  }
}

enum PaymentStatus {
  pending('PENDING'),
  completed('COMPLETED'),
  failed('FAILED');

  final String value;
  const PaymentStatus(this.value);

  static PaymentStatus fromString(String value) {
    return PaymentStatus.values.firstWhere(
      (status) => status.value == value,
      orElse: () => PaymentStatus.pending,
    );
  }
}
