// lib/models/auth_user.dart

enum UserRole { ADMIN, CASHIER, WAITER, SUPER_ADMIN, UNKNOWN }

class CurrentUser {
  final int id;
  final String email;
  final String username;
  final UserRole role;
  final int? companyId;
  final String? tenantId;

  const CurrentUser({
    required this.id,
    required this.email,
    required this.username,
    required this.role,
    this.companyId,
    this.tenantId,
  });

  // Atajos de rol
  bool get isAdmin => role == UserRole.ADMIN;
  bool get isSuperAdmin => role == UserRole.SUPER_ADMIN;
  bool get isCashier => role == UserRole.CASHIER;
  bool get isWaiter => role == UserRole.WAITER;

  // Permisos de negocio (solo para UI, el backend valida igual)
  bool get canViewDashboards => isAdmin || isSuperAdmin || isCashier;
  bool get canViewProfitability => isAdmin || isSuperAdmin;
  bool get canManageTables => isAdmin || isSuperAdmin;
  bool get canPayOrders => isAdmin || isSuperAdmin || isCashier;
  bool get canTakeOrders => isAdmin || isSuperAdmin || isWaiter || isCashier;

  factory CurrentUser.fromJwtPayload({
    required Map<String, dynamic> payload,
    required String rawRole,
  }) {
    final email = (payload['sub'] as String?) ?? '';
    final username = (payload['username'] as String?) ?? email;

    // ID de usuario: si el backend aún no lo manda, dejamos 0
    final idRaw = payload['userId'] ?? payload['id'];
    final int id = idRaw is num
        ? idRaw.toInt()
        : int.tryParse(idRaw?.toString() ?? '0') ?? 0;

    // companyId viene directo en el JWT (ej: "companyId": 1)
    final companyRaw = payload['companyId'] ?? payload['tenantCompanyId'];
    final int? companyId = companyRaw is num
        ? companyRaw.toInt()
        : int.tryParse(companyRaw?.toString() ?? '');

    // tenantId seguirá null hasta que el backend lo envíe
    final String? tenantId =
    (payload['tenant'] ?? payload['tenantId'])?.toString();

    // Resolver rol:
    // 1) Priorizar lista de authorities del payload: [{authority: "ROLE_ADMIN"}]
    // 2) Si rawRole viene vacío, usar lo del payload; si no, usar rawRole.
    String resolvedRole = rawRole.trim();
    if (resolvedRole.isEmpty && payload['role'] is List) {
      final list = payload['role'] as List;
      if (list.isNotEmpty && list.first is Map) {
        final auth = (list.first as Map)['authority'] as String?;
        if (auth != null && auth.isNotEmpty) {
          resolvedRole = auth;
        }
      }
    }

    // Normalizar a ADMIN / CASHIER / WAITER / SUPER_ADMIN
    resolvedRole = resolvedRole
        .toUpperCase()
        .replaceFirst('ROLE_', ''); // ROLE_ADMIN -> ADMIN

    final userRole = UserRole.values.firstWhere(
          (e) => e.name == resolvedRole,
      orElse: () => UserRole.UNKNOWN,
    );

    return CurrentUser(
      id: id,
      email: email,
      username: username,
      role: userRole,
      companyId: companyId,
      tenantId: tenantId,
    );
  }

  CurrentUser copyWith({
    int? id,
    String? email,
    String? username,
    UserRole? role,
    int? companyId,
    String? tenantId,
  }) {
    return CurrentUser(
      id: id ?? this.id,
      email: email ?? this.email,
      username: username ?? this.username,
      role: role ?? this.role,
      companyId: companyId ?? this.companyId,
      tenantId: tenantId ?? this.tenantId,
    );
  }
}
