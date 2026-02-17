class RestaurantTable {
  final int id;
  final String number;
  final int capacity;
  final TableStatus status;
  final int? currentOrderId;

  RestaurantTable({
    required this.id,
    required this.number,
    required this.capacity,
    required this.status,
    this.currentOrderId,
  });

  factory RestaurantTable.fromJson(Map<String, dynamic> json) {
    return RestaurantTable(
      id: json['id'] as int,
      number: json['number'] as String,
      capacity: json['capacity'] as int,
      status: TableStatus.fromString(json['status'] as String),
      currentOrderId: json['currentOrderId'] as int?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'number': number,
      'capacity': capacity,
      'status': status.value,
      'currentOrderId': currentOrderId,
    };
  }
}

enum TableStatus {
  available('AVAILABLE'),
  occupied('OCCUPIED'),
  reserved('RESERVED');

  final String value;
  const TableStatus(this.value);

  static TableStatus fromString(String value) {
    return TableStatus.values.firstWhere(
      (status) => status.value == value,
      orElse: () => TableStatus.available,
    );
  }

  String get displayName {
    switch (this) {
      case TableStatus.available:
        return 'Disponible';
      case TableStatus.occupied:
        return 'Ocupada';
      case TableStatus.reserved:
        return 'Reservada';
    }
  }
}
