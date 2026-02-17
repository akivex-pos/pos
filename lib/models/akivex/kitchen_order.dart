class KitchenOrder {
  final int id;
  final int orderId;
  final KitchenStation station;
  final KitchenStatus status;
  final DateTime sentAt;
  final DateTime? readyAt;
  final DateTime? deliveredAt;
  final List<int> itemIds;
  final String? notes;

  KitchenOrder({
    required this.id,
    required this.orderId,
    required this.station,
    required this.status,
    required this.sentAt,
    this.readyAt,
    this.deliveredAt,
    required this.itemIds,
    this.notes,
  });

  factory KitchenOrder.fromJson(Map<String, dynamic> json) {
    return KitchenOrder(
      id: json['id'] as int,
      orderId: json['orderId'] as int,
      station: KitchenStation.fromString(json['station'] as String),
      status: KitchenStatus.fromString(json['status'] as String),
      sentAt: DateTime.parse(json['sentAt'] as String),
      readyAt: json['readyAt'] != null 
          ? DateTime.parse(json['readyAt'] as String)
          : null,
      deliveredAt: json['deliveredAt'] != null
          ? DateTime.parse(json['deliveredAt'] as String)
          : null,
      itemIds: (json['itemIds'] as List<dynamic>).cast<int>(),
      notes: json['notes'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'orderId': orderId,
      'station': station.value,
      'status': status.value,
      'sentAt': sentAt.toIso8601String(),
      'readyAt': readyAt?.toIso8601String(),
      'deliveredAt': deliveredAt?.toIso8601String(),
      'itemIds': itemIds,
      'notes': notes,
    };
  }
}

enum KitchenStation {
  cocina('COCINA'),
  bar('BAR'),
  parrilla('PARRILLA'),
  postres('POSTRES'),
  ensaladas('ENSALADAS');

  final String value;
  const KitchenStation(this.value);

  static KitchenStation fromString(String value) {
    return KitchenStation.values.firstWhere(
      (station) => station.value == value,
      orElse: () => KitchenStation.cocina,
    );
  }

  String get displayName {
    switch (this) {
      case KitchenStation.cocina:
        return 'Cocina';
      case KitchenStation.bar:
        return 'Bar';
      case KitchenStation.parrilla:
        return 'Parrilla';
      case KitchenStation.postres:
        return 'Postres';
      case KitchenStation.ensaladas:
        return 'Ensaladas';
    }
  }
}

enum KitchenStatus {
  pending('PENDING'),
  preparing('PREPARING'),
  ready('READY'),
  delivered('DELIVERED');

  final String value;
  const KitchenStatus(this.value);

  static KitchenStatus fromString(String value) {
    return KitchenStatus.values.firstWhere(
      (status) => status.value == value,
      orElse: () => KitchenStatus.pending,
    );
  }

  String get displayName {
    switch (this) {
      case KitchenStatus.pending:
        return 'Pendiente';
      case KitchenStatus.preparing:
        return 'Preparando';
      case KitchenStatus.ready:
        return 'Listo';
      case KitchenStatus.delivered:
        return 'Entregado';
    }
  }
}
