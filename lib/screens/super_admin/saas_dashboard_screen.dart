import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

// --------------------------------------------------------------------------------------
// MODEL: TenantCompany
// --------------------------------------------------------------------------------------

class TenantCompany {
  final int id;
  final String name;
  final String nit;
  final String address;
  final String status; // ACTIVE / SUSPENDED
  final String planName;
  final int subscriptionPlanId;
  final DateTime? createdAt;

  TenantCompany({
    required this.id,
    required this.name,
    required this.nit,
    required this.address,
    required this.status,
    required this.planName,
    required this.subscriptionPlanId,
    this.createdAt,
  });
}

// --------------------------------------------------------------------------------------
// SERVICE: SuperAdminTenantService (requiere que adaptes cómo obtienes el token)
// --------------------------------------------------------------------------------------

class SuperAdminTenantService {
  SuperAdminTenantService({
    required this.baseUrl,
  });

  final String baseUrl;

  Future<Map<String, String>> _buildHeaders() async {
    // TODO: Reemplaza esto por tu forma real de obtener el token (SessionManager, etc.)
    final token = ''; // p.ej.: await SessionManager().getToken();
    return {
      'Content-Type': 'application/json',
      if (token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  Future<List<_RawTenant>> fetchTenants() async {
    // Implementa aquí el http.get real contra '$baseUrl/api/v1/super-admin/tenants'
    // y parsea la lista de JSON a List<_RawTenant>.
    // Lo dejo como placeholder para que puedas conectar tu capa HTTP.
    throw UnimplementedError('Conecta aquí tu llamada HTTP GET de tenants');
  }

  Future<void> updateTenantStatus({
    required int tenantId,
    required String status,
  }) async {
    // Implementa aquí el http.patch real para cambiar estado.
    throw UnimplementedError('Conecta aquí tu PATCH de estado de tenant');
  }

  Future<void> assignSubscriptionPlan({
    required int tenantId,
    required int subscriptionPlanId,
  }) async {
    // Implementa aquí el http.post real para asignar plan.
    throw UnimplementedError('Conecta aquí tu POST de asignación de plan');
  }
}

// Modelo interno de ejemplo para mapear el JSON crudo
class _RawTenant {
  final int id;
  final String name;
  final String nit;
  final String address;
  final String status;
  final int subscriptionPlanId;
  final String? planName;
  final String? createdAt;

  _RawTenant({
    required this.id,
    required this.name,
    required this.nit,
    required this.address,
    required this.status,
    required this.subscriptionPlanId,
    this.planName,
    this.createdAt,
  });

  factory _RawTenant.fromJson(Map<String, dynamic> json) {
    return _RawTenant(
      id: json['id'] as int,
      name: json['name'] as String,
      nit: json['nit'] as String,
      address: json['address'] as String,
      status: json['status'] as String,
      subscriptionPlanId: json['subscriptionPlanId'] as int,
      planName: json['planName'] as String?,
      createdAt: json['createdAt'] as String?,
    );
  }
}

// --------------------------------------------------------------------------------------
// PROVIDER: SaaSDashboardProvider
// --------------------------------------------------------------------------------------

class SaaSMetrics {
  final int totalCompanies;
  final double monthlyRecurringRevenue;
  final int companiesWithOverduePayments;

  SaaSMetrics({
    required this.totalCompanies,
    required this.monthlyRecurringRevenue,
    required this.companiesWithOverduePayments,
  });
}

class SaaSDashboardProvider extends ChangeNotifier {
  SaaSDashboardProvider({
    required SuperAdminTenantService tenantService,
  }) : _tenantService = tenantService {
    _init();
  }

  final SuperAdminTenantService _tenantService;

  bool isLoading = false;
  String? error;

  final _currencyFormat =
  NumberFormat.currency(locale: 'es_CO', symbol: '\$');

  List<TenantCompany> _companies = [];
  List<TenantCompany> filteredCompanies = [];

  SaaSMetrics? metrics;

  Future<void> _init() async {
    await loadData();
  }

  Future<void> loadData() async {
    isLoading = true;
    error = null;
    notifyListeners();

    try {
      final rawTenants = await _tenantService.fetchTenants();

      _companies = rawTenants
          .map(
            (t) => TenantCompany(
          id: t.id,
          name: t.name,
          nit: t.nit,
          address: t.address,
          status: t.status,
          subscriptionPlanId: t.subscriptionPlanId,
          planName: t.planName ?? 'Plan #${t.subscriptionPlanId}',
          createdAt: t.createdAt != null
              ? DateTime.tryParse(t.createdAt!)
              : null,
        ),
      )
          .toList();

      filteredCompanies = List.from(_companies);

      metrics = _buildMetrics(_companies);
    } catch (e) {
      error = e.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  SaaSMetrics _buildMetrics(List<TenantCompany> companies) {
    final total = companies.length;

    // Ejemplo simple: MRR ficticio basado en plan.
    final mrr = companies.fold<double>(0, (sum, c) {
      const planBase = 100000; // Ajusta a tu realidad
      return sum + planBase;
    });

    final overdue =
        companies.where((c) => c.status == 'SUSPENDED').length;

    return SaaSMetrics(
      totalCompanies: total,
      monthlyRecurringRevenue: mrr,
      companiesWithOverduePayments: overdue,
    );
  }

  void filterCompanies(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) {
      filteredCompanies = List.from(_companies);
    } else {
      filteredCompanies = _companies.where((c) {
        return c.name.toLowerCase().contains(q) ||
            c.nit.toLowerCase().contains(q) ||
            c.address.toLowerCase().contains(q);
      }).toList();
    }
    notifyListeners();
  }

  Future<void> toggleCompanyStatus(TenantCompany company) async {
    final newStatus =
    company.status == 'ACTIVE' ? 'SUSPENDED' : 'ACTIVE';

    try {
      await _tenantService.updateTenantStatus(
        tenantId: company.id,
        status: newStatus,
      );

      _companies = _companies
          .map(
            (c) => c.id == company.id
            ? TenantCompany(
          id: c.id,
          name: c.name,
          nit: c.nit,
          address: c.address,
          status: newStatus,
          planName: c.planName,
          subscriptionPlanId: c.subscriptionPlanId,
          createdAt: c.createdAt,
        )
            : c,
      )
          .toList();

      filterCompanies('');
      metrics = _buildMetrics(_companies);
      notifyListeners();
    } catch (e) {
      error = e.toString();
      notifyListeners();
    }
  }

  String formatCurrency(num value) => _currencyFormat.format(value);
}

// --------------------------------------------------------------------------------------
// SCREEN: SaaSDashboardScreen (SUPER_ADMIN)
// --------------------------------------------------------------------------------------

class SaaSDashboardScreen extends StatelessWidget {
  const SaaSDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => SaaSDashboardProvider(
        tenantService: SuperAdminTenantService(
          baseUrl: 'https://api.tu-dominio.com', // TODO: reemplaza por tu URL
        ),
      ),
      child: const _SaaSDashboardView(),
    );
  }
}

class _SaaSDashboardView extends StatelessWidget {
  const _SaaSDashboardView();

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<SaaSDashboardProvider>();

    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final backgroundColor =
    isDark ? const Color(0xFF020617) : const Color(0xFFF9FAFB);
    final appBarColor = const Color(0xFF0F172A);
    final accentBlue = const Color(0xFF2563EB);

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: appBarColor,
        title: Row(
          children: [
            const Icon(Icons.shield, color: Colors.white),
            const SizedBox(width: 8),
            const Text(
              'SaaS Global Control Panel',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const Spacer(),
            Container(
              padding:
              const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: accentBlue.withOpacity(0.15),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Row(
                children: const [
                  Icon(Icons.verified_user, color: Colors.white, size: 18),
                  SizedBox(width: 6),
                  Text(
                    'SUPER ADMIN',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      letterSpacing: 1.2,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: provider.isLoading
            ? const Center(child: CircularProgressIndicator())
            : provider.error != null
            ? _ErrorView(
          message: provider.error!,
          onRetry: provider.loadData,
        )
            : Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _HeaderSection(onRefresh: provider.loadData),
            const SizedBox(height: 24),
            _MetricsRow(),
            const SizedBox(height: 24),
            Expanded(
              child: _TenantsCard(),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeaderSection extends StatelessWidget {
  final VoidCallback onRefresh;

  const _HeaderSection({required this.onRefresh});

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat.yMMMMd('es_CO');

    return Row(
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Visión general del SaaS',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Actualizado al ${dateFormat.format(DateTime.now())}',
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(color: Colors.grey[600]),
            ),
          ],
        ),
        const Spacer(),
        ElevatedButton.icon(
          onPressed: onRefresh,
          icon: const Icon(Icons.refresh),
          label: const Text('Actualizar'),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF2563EB),
            foregroundColor: Colors.white,
            elevation: 0,
            padding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          ),
        ),
      ],
    );
  }
}

class _MetricsRow extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final provider = context.watch<SaaSDashboardProvider>();
    final metrics = provider.metrics;

    final total = metrics?.totalCompanies ?? 0;
    final mrr =
    provider.formatCurrency(metrics?.monthlyRecurringRevenue ?? 0);
    final overdue = metrics?.companiesWithOverduePayments ?? 0;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isNarrow = constraints.maxWidth < 900;

        final children = [
          _MetricCard(
            title: 'Total de Empresas',
            subtitle: 'Tenants activos en el SaaS',
            value: '$total',
            icon: Icons.business,
            color: const Color(0xFF2563EB),
          ),
          _MetricCard(
            title: 'MRR Estimado',
            subtitle: 'Ingresos mensuales recurrentes',
            value: mrr,
            icon: Icons.trending_up,
            color: const Color(0xFF22C55E),
          ),
          _MetricCard(
            title: 'Pagos Vencidos',
            subtitle: 'Empresas con problemas de pago',
            value: '$overdue',
            icon: Icons.warning_amber,
            color: const Color(0xFFF97316),
          ),
        ];

        if (isNarrow) {
          return Column(
            children: [
              children[0],
              const SizedBox(height: 16),
              children[1],
              const SizedBox(height: 16),
              children[2],
            ],
          );
        }

        return Row(
          children: [
            Expanded(child: children[0]),
            const SizedBox(width: 16),
            Expanded(child: children[1]),
            const SizedBox(width: 16),
            Expanded(child: children[2]),
          ],
        );
      },
    );
  }
}

class _MetricCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String value;
  final IconData icon;
  final Color color;

  const _MetricCard({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final cardColor = Theme.of(context).cardColor;

    return Card(
      elevation: 0,
      color: cardColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.withOpacity(0.15)),
        ),
        child: Row(
          children: [
            Container(
              decoration: BoxDecoration(
                color: color.withOpacity(0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.all(10),
              child: Icon(icon, color: color, size: 28),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: Theme.of(context)
                        .textTheme
                        .bodySmall
                        ?.copyWith(color: Colors.grey[600]),
                  ),
                ],
              ),
            ),
            Text(
              value,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TenantsCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final provider = context.watch<SaaSDashboardProvider>();

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.withOpacity(0.15)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _TenantsHeader(),
            const SizedBox(height: 16),
            _SearchField(
              onChanged: provider.filterCompanies,
            ),
            const SizedBox(height: 16),
            Expanded(
              child: _TenantsTable(companies: provider.filteredCompanies),
            ),
          ],
        ),
      ),
    );
  }
}

class _TenantsHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Text(
          'Empresas registradas',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        const Spacer(),
        Text(
          'Control centralizado de tenants',
          style: Theme.of(context)
              .textTheme
              .bodySmall
              ?.copyWith(color: Colors.grey[600]),
        ),
      ],
    );
  }
}

class _SearchField extends StatelessWidget {
  final ValueChanged<String> onChanged;

  const _SearchField({required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return TextField(
      onChanged: onChanged,
      decoration: InputDecoration(
        labelText: 'Buscar por nombre, NIT o dirección...',
        prefixIcon: const Icon(Icons.search),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(999),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 20),
      ),
    );
  }
}

class _TenantsTable extends StatelessWidget {
  final List<TenantCompany> companies;

  const _TenantsTable({required this.companies});

  @override
  Widget build(BuildContext context) {
    return PaginatedDataTable(
      header: const Text('Listado de empresas'),
      rowsPerPage: 10,
      columnSpacing: 24,
      horizontalMargin: 12,
      columns: const [
        DataColumn(label: Text('Nombre')),
        DataColumn(label: Text('NIT')),
        DataColumn(label: Text('Plan')),
        DataColumn(label: Text('Estado')),
        DataColumn(label: Text('Creación')),
        DataColumn(label: Text('Acciones')),
      ],
      source: _TenantDataSource(
        context: context,
        companies: companies,
      ),
    );
  }
}

class _TenantDataSource extends DataTableSource {
  final BuildContext context;
  final List<TenantCompany> companies;

  _TenantDataSource({
    required this.context,
    required this.companies,
  });

  @override
  DataRow? getRow(int index) {
    if (index >= companies.length) return null;

    final company = companies[index];
    final provider = Provider.of<SaaSDashboardProvider>(
      context,
      listen: false,
    );
    final dateFormat = DateFormat.yMd('es_CO');

    Color statusColor;
    String statusLabel;
    switch (company.status) {
      case 'ACTIVE':
        statusColor = const Color(0xFF22C55E);
        statusLabel = 'Activa';
        break;
      case 'SUSPENDED':
        statusColor = const Color(0xFFF97316);
        statusLabel = 'Suspendida';
        break;
      default:
        statusColor = Colors.grey;
        statusLabel = company.status;
    }

    return DataRow(
      cells: [
        DataCell(Text(company.name)),
        DataCell(Text(company.nit)),
        DataCell(Text(company.planName)),
        DataCell(
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: statusColor,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                statusLabel,
                style: TextStyle(color: statusColor),
              ),
            ],
          ),
        ),
        DataCell(
          Text(
            company.createdAt != null
                ? dateFormat.format(company.createdAt!)
                : '-',
          ),
        ),
        DataCell(
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.visibility_outlined),
                tooltip: 'Ver detalle',
                onPressed: () {
                  // TODO: navegar a detalle de tenant
                },
              ),
              IconButton(
                icon: const Icon(Icons.edit_outlined),
                tooltip: 'Editar plan',
                onPressed: () {
                  // TODO: abrir modal para cambiar plan
                },
              ),
              IconButton(
                icon: Icon(
                  company.status == 'ACTIVE'
                      ? Icons.power_settings_new
                      : Icons.play_arrow,
                ),
                color: company.status == 'ACTIVE'
                    ? Colors.red
                    : const Color(0xFF22C55E),
                tooltip: company.status == 'ACTIVE'
                    ? 'Suspender'
                    : 'Reactivar',
                onPressed: () => provider.toggleCompanyStatus(company),
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  bool get isRowCountApproximate => false;

  @override
  int get rowCount => companies.length;

  @override
  int get selectedRowCount => 0;
}

class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorView({
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Card(
        elevation: 0,
        shape:
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, color: Colors.red, size: 40),
              const SizedBox(height: 12),
              const Text(
                'No se pudo cargar el panel',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                message,
                textAlign: TextAlign.center,
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(color: Colors.grey[700]),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh),
                label: const Text('Reintentar'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
