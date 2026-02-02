class RestaurantTable {
  final int id;
  final int number;
  final int capacity;
  final String status;
  final String name;// Recibirá "LIBRE" u "OCUPADA"

  RestaurantTable({
    required this.id,
    required this.number,
    required this.capacity,
    required this.status,
    required this.name
  });

  factory RestaurantTable.fromJson(Map<String, dynamic> json) {
    return RestaurantTable(
      id: json['id'],
      number: json['number'],
      // Manejo de seguridad por si viene null, defecto 4 sillas
      capacity: json['capacity'] ?? 4,
      // Convertimos a String por seguridad para evitar errores de tipo
      status: json['status'].toString(),

      name: json['name'] ?? ''
    );
  }
}