class ReceptionHistoryItem {
  final String productName;
  final int quantity;
  final double unitCost;
  final DateTime timestamp;

  ReceptionHistoryItem({
    required this.productName,
    required this.quantity,
    required this.unitCost,
    required this.timestamp,
  });

  // Puedes añadir un factory constructor para deserializar desde JSON si el backend lo devuelve
  // factory ReceptionHistoryItem.fromJson(Map<String, dynamic> json) {
  //   return ReceptionHistoryItem(
  //     productName: json['productName'],
  //     quantity: json['quantity'],
  //     unitCost: json['unitCost'],
  //     timestamp: DateTime.parse(json['timestamp']),
  //   );
  // }
}
