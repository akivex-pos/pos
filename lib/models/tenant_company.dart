class TenantCompany {
  final int id;
  final String name;
  final String adminEmail;
  final String plan;
  final String status; // "ACTIVE", "OVERDUE", "SUSPENDED"
  final DateTime registrationDate;

  TenantCompany({
    required this.id,
    required this.name,
    required this.adminEmail,
    required this.plan,
    required this.status,
    required this.registrationDate,
  });

  factory TenantCompany.fromJson(Map<String, dynamic> json) {
    return TenantCompany(
      id: json['id'],
      name: json['name'] ?? 'N/A',
      adminEmail: json['adminEmail'] ?? 'N/A',
      plan: json['plan'] ?? 'Básico',
      status: json['status'] ?? 'INACTIVE',
      registrationDate: DateTime.parse(json['registrationDate']),
    );
  }
}
