enum TransactionStatus { open, paid, cancelled }

TransactionStatus transactionStatusFromString(String? value) {
  switch ((value ?? '').toUpperCase()) {
    case 'PAGADA':
    case 'PAID':
      return TransactionStatus.paid;
    case 'CANCELADA':
    case 'CANCELLED':
      return TransactionStatus.cancelled;
    default:
      return TransactionStatus.open;
  }
}

class PosLineItem {
  final String description;
  final int quantity;
  final double unitPrice;
  final double lineTotal;

  PosLineItem({
    required this.description,
    required this.quantity,
    required this.unitPrice,
    required this.lineTotal,
  });

  factory PosLineItem.fromJson(Map<String, dynamic> json) {
    final String name =
        (json['productName'] as String?) ??
            (json['product'] is Map
                ? (json['product'] as Map)['name'] as String?
                : null) ??
            'Item';

    final int qty = (json['quantity'] as num?)?.toInt() ?? 0;

    final double price =
        (json['price'] as num?)?.toDouble() ??
            (json['priceAtMoment'] as num?)?.toDouble() ??
            0.0;

    final double subtotalBackend =
        (json['subtotal'] as num?)?.toDouble() ?? 0.0;

    return PosLineItem(
      description: name,
      quantity: qty,
      unitPrice: price,
      lineTotal: subtotalBackend > 0 ? subtotalBackend : price * qty,
    );
  }
}

class PosTransaction {
  final int id;
  final DateTime createdAt;
  final DateTime? paidAt;
  final TransactionStatus status;
  final String? paymentMethod;
  final List<PosLineItem> items;
  final double subtotal;
  final double tax;
  final double total;
  final String? customerName;
  final String? referenceLabel;

  PosTransaction({
    required this.id,
    required this.createdAt,
    this.paidAt,
    required this.status,
    required this.paymentMethod,
    required this.items,
    required this.subtotal,
    required this.tax,
    required this.total,
    this.customerName,
    this.referenceLabel,
  });

  factory PosTransaction.fromJson(Map<String, dynamic> json) {
    final itemsJson = (json['items'] as List<dynamic>? ?? []);

    final items = itemsJson
        .map((e) => PosLineItem.fromJson(e as Map<String, dynamic>))
        .toList();

    final double total =
        (json['total'] as num?)?.toDouble() ??
            (json['totalAmount'] as num?)?.toDouble() ??
            0.0;

    final double subtotal =
        (json['subtotal'] as num?)?.toDouble() ??
            items.fold(0.0, (sum, it) => sum + it.lineTotal);

    final double tax =
        (json['tax'] as num?)?.toDouble() ?? 0.0;

    final String statusStr =
        (json['status'] as String?) ?? 'ABIERTA';

    return PosTransaction(
      id: json['id'] as int,
      createdAt: DateTime.parse(json['date'] as String),
      paidAt: json['paidAt'] != null
          ? DateTime.tryParse(json['paidAt'] as String)
          : null,
      status: transactionStatusFromString(statusStr),
      paymentMethod: json['paymentMethod'] as String?,
      items: items,
      subtotal: subtotal,
      tax: tax,
      total: total,
      customerName: json['customerName'] as String?,
      referenceLabel: json['referenceLabel'] as String?,
    );
  }

  bool get isPaid => status == TransactionStatus.paid;
}
