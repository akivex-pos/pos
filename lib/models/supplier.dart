class Supplier {
  final int id;
  final String name;
  final String? contactName;
  final String? phone;
  final String? email;
  final String? notes;

  Supplier({
    required this.id,
    required this.name,
    this.contactName,
    this.phone,
    this.email,
    this.notes,
  });

  factory Supplier.fromJson(Map<String, dynamic> json) {
    return Supplier(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      contactName: json['contactName'],
      phone: json['phone'],
      email: json['email'],
      notes: json['notes'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'contactName': contactName,
      'phone': phone,
      'email': email,
      'notes': notes,
    };
  }
}
