import 'shift_total.dart';

class Shift {
  final int id;
  final int tenantId;
  final int openedByUserId;
  final DateTime openedAt;
  final DateTime? closedAt;
  final double initialCash;
  final String status; // "OPEN" | "CLOSED"
  final String? finalNotes;
  final List<ShiftTotal> totals;

  Shift({
    required this.id,
    required this.tenantId,
    required this.openedByUserId,
    required this.openedAt,
    required this.initialCash,
    required this.status,
    this.closedAt,
    this.finalNotes,
    this.totals = const [],
  });

  bool get isOpen => status == 'OPEN';

  Duration get openDuration =>
      (isOpen ? DateTime.now() : (closedAt ?? DateTime.now()))
          .difference(openedAt);

  factory Shift.fromJson(Map<String, dynamic> json) {
    final totalsJson = (json['totals'] as List?) ?? [];
    return Shift(
      id: json['id'] as int,
      tenantId: json['tenantId'] as int,
      openedByUserId: json['openedByUserId'] as int,
      openedAt: DateTime.parse(json['openedAt'] as String),
      closedAt: json['closedAt'] != null
          ? DateTime.parse(json['closedAt'] as String)
          : null,
      initialCash: (json['initialCash'] ?? 0).toDouble(),
      status: json['status'] as String,
      finalNotes: json['finalNotes'] as String?,
      totals: totalsJson
          .map((e) => ShiftTotal.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}
