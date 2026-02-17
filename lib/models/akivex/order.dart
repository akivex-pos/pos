class Order {
  final int id;
  final int? resourceId; // Cambiado de tableId a resourceId para alinearse con backend
  final OrderStatus status;
  final List<OrderItem> items;
  final double totalAmount;
  final PaymentMethod? paymentMethod;
  final DateTime createdAt;
  
  // Campos adicionales del backend
  final int? companyId;
  final bool? requiresBilling;
  final String? customerIdentification;
  final String? customerName;
  final String? customerEmail;
  final String? clientUuid;
  final DateTime? occurredAt;
  final double? discountAmount;
  final double? subtotal;
  final double? totalVentaCompleta;

  Order({
    required this.id,
    this.resourceId,
    required this.status,
    required this.items,
    required this.totalAmount,
    this.paymentMethod,
    required this.createdAt,
    this.companyId,
    this.requiresBilling,
    this.customerIdentification,
    this.customerName,
    this.customerEmail,
    this.clientUuid,
    this.occurredAt,
    this.discountAmount,
    this.subtotal,
    this.totalVentaCompleta,
  });

  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      id: json['id'] as int,
      resourceId: json['resourceId'] as int?,
      status: OrderStatus.fromString(json['status'] as String),
      items: (json['items'] as List<dynamic>?)
          ?.map((item) => OrderItem.fromJson(item as Map<String, dynamic>))
          .toList() ?? [],
      totalAmount: (json['totalAmount'] as num).toDouble(),
      paymentMethod: json['paymentMethod'] != null
          ? PaymentMethod.fromString(json['paymentMethod'] as String)
          : null,
      createdAt: DateTime.parse(json['createdAt'] as String),
      companyId: json['companyId'] as int?,
      requiresBilling: json['requiresBilling'] as bool?,
      customerIdentification: json['customerIdentification'] as String?,
      customerName: json['customerName'] as String?,
      customerEmail: json['customerEmail'] as String?,
      clientUuid: json['clientUuid'] as String?,
      occurredAt: json['occurredAt'] != null 
          ? DateTime.parse(json['occurredAt'] as String)
          : null,
      discountAmount: json['discountAmount'] != null
          ? (json['discountAmount'] as num).toDouble()
          : null,
      subtotal: json['subtotal'] != null
          ? (json['subtotal'] as num).toDouble()
          : null,
      totalVentaCompleta: json['totalVentaCompleta'] != null
          ? (json['totalVentaCompleta'] as num).toDouble()
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'resourceId': resourceId,
      'status': status.value,
      'items': items.map((item) => item.toJson()).toList(),
      'totalAmount': totalAmount,
      if (paymentMethod != null) 'paymentMethod': paymentMethod!.value,
      'createdAt': createdAt.toIso8601String(),
      if (companyId != null) 'companyId': companyId,
      if (requiresBilling != null) 'requiresBilling': requiresBilling,
      if (customerIdentification != null) 'customerIdentification': customerIdentification,
      if (customerName != null) 'customerName': customerName,
      if (customerEmail != null) 'customerEmail': customerEmail,
      if (clientUuid != null) 'clientUuid': clientUuid,
      if (occurredAt != null) 'occurredAt': occurredAt!.toIso8601String(),
      if (discountAmount != null) 'discountAmount': discountAmount,
      if (subtotal != null) 'subtotal': subtotal,
      if (totalVentaCompleta != null) 'totalVentaCompleta': totalVentaCompleta,
    };
  }
}

class OrderItem {
  final int id;
  final int productId;
  final String productName;
  final int quantity;
  final double priceAtMoment;
  final List<OrderItemModifier> modifiers;
  final double totalPrice;

  OrderItem({
    required this.id,
    required this.productId,
    required this.productName,
    required this.quantity,
    required this.priceAtMoment,
    required this.modifiers,
    required this.totalPrice,
  });

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    return OrderItem(
      id: json['id'] as int,
      productId: json['productId'] as int,
      productName: json['productName'] as String,
      quantity: json['quantity'] as int,
      priceAtMoment: (json['priceAtMoment'] as num).toDouble(),
      modifiers: (json['modifiers'] as List<dynamic>)
          .map((mod) => OrderItemModifier.fromJson(mod as Map<String, dynamic>))
          .toList(),
      totalPrice: (json['totalPrice'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'productId': productId,
      'productName': productName,
      'quantity': quantity,
      'priceAtMoment': priceAtMoment,
      'modifiers': modifiers.map((mod) => mod.toJson()).toList(),
      'totalPrice': totalPrice,
    };
  }
}

class OrderItemModifier {
  final int id;
  final int modifierId;
  final String modifierName;
  final double priceAdjustment;
  final String type;
  final String? customText;

  OrderItemModifier({
    required this.id,
    required this.modifierId,
    required this.modifierName,
    required this.priceAdjustment,
    required this.type,
    this.customText,
  });

  factory OrderItemModifier.fromJson(Map<String, dynamic> json) {
    return OrderItemModifier(
      id: json['id'] as int,
      modifierId: json['modifierId'] as int,
      modifierName: json['modifierName'] as String,
      priceAdjustment: (json['priceAdjustment'] as num).toDouble(),
      type: json['type'] as String,
      customText: json['customText'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'modifierId': modifierId,
      'modifierName': modifierName,
      'priceAdjustment': priceAdjustment,
      'type': type,
      'customText': customText,
    };
  }
}

// OrderType eliminado - no existe en el backend según auditoría

enum OrderStatus {
  abierta('abierta'),      // Cambiado de OPEN a abierta
  pagada('pagada'),        // Cambiado de PAID a pagada
  cancelada('cancelada');  // Cambiado de CANCELLED a cancelada

  final String value;
  const OrderStatus(this.value);

  static OrderStatus fromString(String value) {
    return OrderStatus.values.firstWhere(
      (status) => status.value == value,
      orElse: () => OrderStatus.abierta,
    );
  }
}

enum PaymentMethod {
  cash('efectivo'),              // Cambiado de CASH a efectivo
  card('tarjeta'),               // Cambiado de CARD a tarjeta
  transferencia('transferencia'), // Cambiado de TRANSFER a transferencia
  nequi('nequi'),                // Agregado según auditoría
  daviplata('daviplata'),        // Agregado según auditoría
  bancolombia('bancolombia');    // Agregado según auditoría

  final String value;
  const PaymentMethod(this.value);

  static PaymentMethod fromString(String value) {
    return PaymentMethod.values.firstWhere(
      (method) => method.value == value,
      orElse: () => PaymentMethod.cash,
    );
  }
}
