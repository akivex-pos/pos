import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'models/auth_user.dart';
import 'ProductManagementScreen.dart';
import 'api_service.dart';
import 'providers/user_management_provider.dart';
import 'screens/admin/inventory_management_screen.dart';
import 'screens/admin/pro_stock_reception_screen.dart';
import 'screens/admin/profitability_analysis_screen.dart';
import 'screens/admin/sales_dashboard_screen.dart';
import 'screens/admin/supplier_management_screen.dart';
import 'screens/admin/user_list_screen.dart';
import 'screens/admin/table_management_screen.dart';
import 'screens/admin/shift_screen.dart';
import 'screens/super_admin/saas_dashboard_screen.dart';
import 'services/auth_service.dart';
import 'services/navigation_service.dart';
import 'services/table_websocket_service.dart';
import 'splash_screen.dart';
import 'table_model.dart';
import 'order_screen.dart';
import 'sales_summary_model.dart';
import 'DashboardWidget.dart';
import 'login_screen.dart';

// Tokens de diseño
const kError = Color(0xFFD32F2F); // Carmine Red
const kBgNeutral = Color(0xFFF5F5F5); // Light Gray
const kTextPrimary = Color(0xFF212121); // Dark Charcoal
const kTextSecondary = Color(0xFF9E9E9E); // Mid Gray;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) {
            final auth = AuthService();
            auth.initialize();
            return auth;
          },
        ),
        ChangeNotifierProvider(create: (_) => UserManagementProvider()),
      ],
      child: const AppEntry(),
    ),
  );
}

class AppEntry extends StatelessWidget {
  const AppEntry({super.key});

  ThemeData _buildLightTheme() {
    const seed = Color(0xFF2563EB);
    final scheme = ColorScheme.fromSeed(
      seedColor: seed,
      brightness: Brightness.light,
    ).copyWith(
      background: kBgNeutral,
      surface: Colors.white,
      error: kError,
      onError: Colors.white,
      onBackground: kTextPrimary,
      onSurface: kTextPrimary,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: kBgNeutral,
      appBarTheme: AppBarTheme(
        elevation: 0,
        backgroundColor: scheme.primary,
        foregroundColor: Colors.white,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      drawerTheme: const DrawerThemeData(
        backgroundColor: Color(0xFF0F172A),
      ),
      textTheme: const TextTheme(
        bodyLarge: TextStyle(color: kTextPrimary),
        bodyMedium: TextStyle(color: kTextPrimary),
        bodySmall: TextStyle(color: kTextSecondary),
        titleLarge: TextStyle(
          fontWeight: FontWeight.w600,
          color: kTextPrimary,
        ),
        labelMedium: TextStyle(
          color: kTextSecondary,
        ),
      ),
      inputDecorationTheme: const InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        labelStyle: TextStyle(color: kTextSecondary),
        hintStyle: TextStyle(color: kTextSecondary),
        errorStyle: TextStyle(
          color: kError,
          fontSize: 12,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(12)),
          borderSide: BorderSide(color: kTextSecondary, width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(12)),
          borderSide: BorderSide(color: kTextSecondary, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(12)),
          borderSide: BorderSide(color: kTextPrimary, width: 1.4),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(12)),
          borderSide: BorderSide(color: kError, width: 1.4),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(12)),
          borderSide: BorderSide(color: kError, width: 1.6),
        ),
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      snackBarTheme: const SnackBarThemeData(
        backgroundColor: kTextPrimary,
        contentTextStyle: TextStyle(color: Colors.white),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: Colors.white,
        titleTextStyle: const TextStyle(
          color: kTextPrimary,
          fontWeight: FontWeight.w600,
          fontSize: 18,
        ),
        contentTextStyle: const TextStyle(
          color: kTextPrimary,
          fontSize: 14,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    );
  }

  ThemeData _buildDarkTheme() {
    const seed = Color(0xFF2563EB);
    final scheme = ColorScheme.fromSeed(
      seedColor: seed,
      brightness: Brightness.dark,
    ).copyWith(
      background: const Color(0xFF020617),
      surface: const Color(0xFF111827),
      error: kError,
      onError: Colors.white,
      onBackground: Colors.white,
      onSurface: Colors.white,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.background,
      appBarTheme: AppBarTheme(
        elevation: 0,
        backgroundColor: scheme.background,
        foregroundColor: Colors.white,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: scheme.surface,
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
      drawerTheme: DrawerThemeData(
        backgroundColor: scheme.background,
      ),
      textTheme: const TextTheme(
        bodyLarge: TextStyle(color: Colors.white),
        bodyMedium: TextStyle(color: Colors.white),
        bodySmall: TextStyle(color: kTextSecondary),
        titleLarge: TextStyle(
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
        labelMedium: TextStyle(
          color: kTextSecondary,
        ),
      ),
      inputDecorationTheme: const InputDecorationTheme(
        filled: true,
        fillColor: Color(0xFF0B1220),
        labelStyle: TextStyle(color: kTextSecondary),
        hintStyle: TextStyle(color: kTextSecondary),
        errorStyle: TextStyle(
          color: kError,
          fontSize: 12,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(12)),
          borderSide: BorderSide(color: kTextSecondary, width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(12)),
          borderSide: BorderSide(color: kTextSecondary, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(12)),
          borderSide: BorderSide(color: Colors.white, width: 1.4),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(12)),
          borderSide: BorderSide(color: kError, width: 1.4),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(12)),
          borderSide: BorderSide(color: kError, width: 1.6),
        ),
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      snackBarTheme: const SnackBarThemeData(
        backgroundColor: kTextPrimary,
        contentTextStyle: TextStyle(color: Colors.white),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surface,
        titleTextStyle: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w600,
          fontSize: 18,
        ),
        contentTextStyle: const TextStyle(
          color: Colors.white,
          fontSize: 14,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthService>(
      builder: (context, auth, child) {
        debugPrint(
          '[AppEntry] -> isInitialized=${auth.isInitialized}, '
              'isLoggedIn=${auth.isLoggedIn}, '
              'user=${auth.currentUser?.email}',
        );

        Widget home;

        if (!auth.isInitialized) {
          home = const SplashScreen();
        } else if (!auth.isLoggedIn || auth.currentUser == null) {
          home = const LoginScreen();
        } else {
          final user = auth.currentUser!;
          if (user.isSuperAdmin) {
            home = const SaaSDashboardScreen();
          } else if (user.isAdmin) {
            home = const SistemaPOS();
          } else if (user.isCashier) {
            home = const TablesDashboard();
          } else if (user.isWaiter) {
            home = const TablesDashboard();
          } else {
            home = const TablesDashboard();
          }
        }

        return MaterialApp(
          navigatorKey: NavigationService.navigatorKey,
          debugShowCheckedModeBanner: false,
          title: 'MicroDato POS SaaS',
          theme: _buildLightTheme(),
          darkTheme: _buildDarkTheme(),
          themeMode: auth.isDarkMode ? ThemeMode.dark : ThemeMode.light,
          home: home,
        );
      },
    );
  }
}

// -----------------------------------------------------------------------------
// Sistema POS principal (panel admin / POS mesas)
// -----------------------------------------------------------------------------

class SistemaPOS extends StatelessWidget {
  const SistemaPOS({super.key});

  @override
  Widget build(BuildContext context) {
    return const TablesDashboard();
  }
}

class TablesDashboard extends StatefulWidget {
  const TablesDashboard({super.key});

  @override
  State<TablesDashboard> createState() => _TablesDashboardState();
}

class _TablesDashboardState extends State<TablesDashboard> {
  final ApiService apiService = ApiService();
  final TableWebSocketService _webSocketService = TableWebSocketService();
  late Future<List<dynamic>> futureData;

  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  List<RestaurantTable> _allTables = [];
  List<RestaurantTable> _filteredTables = [];

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) => _refreshData());
    _webSocketService.activate();
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    _webSocketService.deactivate();
    super.dispose();
  }

  void _onSearchChanged() {
    setState(() {
      _searchQuery = _searchController.text.trim();
      _applyFilter();
    });
  }

  void _applyFilter() {
    if (_searchQuery.isEmpty) {
      _filteredTables = List<RestaurantTable>.from(_allTables);
      return;
    }

    final query = _searchQuery.toLowerCase();
    _filteredTables = _allTables.where((t) {
      final name = (t.name ?? '').toLowerCase();
      final numberStr = t.number.toString();
      return name.contains(query) || numberStr.contains(query);
    }).toList();
  }

  void _refreshData() {
    final auth = Provider.of<AuthService>(context, listen: false);
    setState(() {
      futureData = Future.wait([
        auth.currentUser?.canViewDashboards ?? false
            ? apiService.getSalesSummary()
            : Future.value(SalesSummary.empty()),
        apiService.getTables(),
      ]);
    });
  }

  void _logout() {
    Provider.of<AuthService>(context, listen: false).logout();
  }

  void _msg(String t, {bool isError = false}) {
    if (!mounted) return;
    final scheme = Theme.of(context).colorScheme;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(t),
        backgroundColor: isError ? scheme.error : scheme.primary,
      ),
    );
  }

  void _showCreateTableDialog() {
    final numberController = TextEditingController();
    final nameController = TextEditingController();
    final capacityController = TextEditingController(text: '4');
    final orderController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Agregar nueva mesa'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: numberController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Número',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'Nombre (opcional)',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: capacityController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Capacidad',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: orderController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Orden (opcional)',
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('CANCELAR'),
          ),
          ElevatedButton(
            onPressed: () async {
              final number = int.tryParse(numberController.text.trim());
              final capacity = int.tryParse(capacityController.text.trim());
              final order = int.tryParse(orderController.text.trim());
              final name = nameController.text.trim();

              if (number == null || capacity == null) {
                _msg(
                  'Número y capacidad deben ser válidos.',
                  isError: true,
                );
                return;
              }

              try {
                await apiService.createTable(
                  number,
                  name: name.isEmpty ? null : name,
                  capacity: capacity,
                  displayOrder: order,
                );
                if (!mounted) return;
                Navigator.pop(context);
                _refreshData();
                _msg('Mesa creada correctamente');
              } catch (e) {
                _msg('Error al crear mesa', isError: true);
              }
            },
            child: const Text('GUARDAR'),
          ),
        ],
      ),
    );
  }

  void _showDeleteTableDialog(int tableId, int tableNumber) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('¿Eliminar mesa?'),
        content: Text(
          '¿Estás seguro de que quieres eliminar la Mesa $tableNumber?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('NO'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: kError,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              try {
                await apiService.deleteTable(tableId);
                if (!mounted) return;
                Navigator.pop(context);
                _refreshData();
                _msg('Mesa eliminada correctamente');
              } catch (e) {
                _msg('Error: $e', isError: true);
              }
            },
            child: const Text('SÍ, ELIMINAR'),
          ),
        ],
      ),
    );
  }

  Widget _buildAdaptiveScaffold({
    required BuildContext context,
    required Widget body,
  }) {
    final auth = Provider.of<AuthService>(context);
    final user = auth.currentUser!;
    final isSuperAdmin = user.isSuperAdmin;
    final isAdmin = user.isAdmin;

    final title = isSuperAdmin
        ? 'SaaS Panel Global'
        : (isAdmin ? 'Panel Administrativo' : 'POS Mesas');

    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= 1024;

        if (isDesktop) {
          return Scaffold(
            body: Row(
              children: [
                _SideNavigation(
                  user: user,
                  onLogout: _logout,
                ),
                Expanded(
                  child: Column(
                    children: [
                      _TopBar(
                        title: title,
                        onRefresh: _refreshData,
                      ),
                      Expanded(child: body),
                    ],
                  ),
                ),
              ],
            ),
          );
        }

        return Scaffold(
          appBar: AppBar(
            title: Text(title),
            actions: [
              IconButton(
                icon: const Icon(Icons.refresh),
                onPressed: _refreshData,
              ),
              IconButton(
                icon: const Icon(Icons.logout),
                onPressed: _logout,
                tooltip: 'Cerrar sesión',
              ),
            ],
          ),
          drawer: _DrawerNavigation(user: user),
          floatingActionButton: user.canManageTables
              ? FloatingActionButton(
            onPressed: _showCreateTableDialog,
            tooltip: 'Agregar mesa',
            child: const Icon(Icons.add),
          )
              : null,
          body: body,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthService>(context);
    final user = auth.currentUser;

    if (user == null) {
      return const Scaffold(
        body: Center(child: Text('Error de sesión. Reiniciando...')),
      );
    }

    return StreamBuilder<void>(
      stream: _webSocketService.tableUpdates,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.active) {
          WidgetsBinding.instance
              .addPostFrameCallback((_) => _refreshData());
        }

        return FutureBuilder<List<dynamic>>(
          future: futureData,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return _buildAdaptiveScaffold(
                context: context,
                body: const Center(
                  child: CircularProgressIndicator(),
                ),
              );
            }

            if (snapshot.hasError) {
              return _buildAdaptiveScaffold(
                context: context,
                body: Center(
                  child: Text('Error: ${snapshot.error}'),
                ),
              );
            }

            if (!snapshot.hasData) {
              return _buildAdaptiveScaffold(
                context: context,
                body: const Center(child: Text('Sin datos')),
              );
            }

            final SalesSummary summary = snapshot.data![0];
            final List<RestaurantTable> tables = snapshot.data![1];

            _allTables = tables;
            _applyFilter();

            final content = Column(
              children: [
                if (user.isAdmin)
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: DashboardWidget(summary: summary),
                  ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16.0,
                    vertical: 4,
                  ),
                  child: TextField(
                    controller: _searchController,
                    decoration: const InputDecoration(
                      labelText: 'Buscar mesa por nombre o número',
                      prefixIcon: Icon(Icons.search),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Text(
                    'ESTADO DE MESAS',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).textTheme.bodySmall?.color ??
                          kTextSecondary,
                      letterSpacing: 1.2,
                    ),
                  ),
                ),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      int crossAxisCount = 2;
                      if (constraints.maxWidth >= 1400) {
                        crossAxisCount = 5;
                      } else if (constraints.maxWidth >= 1000) {
                        crossAxisCount = 4;
                      } else if (constraints.maxWidth >= 700) {
                        crossAxisCount = 3;
                      }

                      final tablesToShow = _filteredTables;

                      return GridView.builder(
                        padding: const EdgeInsets.all(16),
                        gridDelegate:
                        SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: crossAxisCount,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                        ),
                        itemCount: tablesToShow.length,
                        itemBuilder: (context, index) {
                          final mesa = tablesToShow[index];
                          final bool isFree =
                              mesa.status == 'FREE' ||
                                  mesa.status == 'LIBRE';

                          return Card(
                            elevation: 3,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                            color: isFree
                                ? Colors.green.shade600
                                : Colors.orange.shade600,
                            child: InkWell(
                              borderRadius: BorderRadius.circular(14),
                              onTap: () async {
                                if (user.canTakeOrders) {
                                  await Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          OrderScreen(table: mesa),
                                    ),
                                  );
                                  _refreshData();
                                } else {
                                  _msg(
                                    'No tienes permiso para acceder a las mesas.',
                                    isError: true,
                                  );
                                }
                              },
                              onLongPress: user.canManageTables
                                  ? () => _showDeleteTableDialog(
                                mesa.id,
                                mesa.number,
                              )
                                  : null,
                              child: Center(
                                child: Column(
                                  mainAxisAlignment:
                                  MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      mesa.name?.isNotEmpty == true
                                          ? mesa.name!.toUpperCase()
                                          : 'MESA ${mesa.number}',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                      ),
                                    ),
                                    const SizedBox(height: 5),
                                    Text(
                                      isFree ? 'LIBRE' : 'OCUPADA',
                                      style: const TextStyle(
                                        color: Colors.white70,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            );

            return _buildAdaptiveScaffold(
              context: context,
              body: content,
            );
          },
        );
      },
    );
  }
}

// -----------------------------------------------------------------------------
// Navegación lateral / drawer
// -----------------------------------------------------------------------------

class _SideNavigation extends StatelessWidget {
  const _SideNavigation({
    required this.user,
    required this.onLogout,
  });

  final CurrentUser user;
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    final isSuperAdmin = user.isSuperAdmin;

    return Container(
      width: 260,
      color: const Color(0xFF020617),
      child: Column(
        children: [
          DrawerHeader(
            margin: EdgeInsets.zero,
            decoration: const BoxDecoration(color: Color(0xFF020617)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundColor: const Color(0xFF1F2937),
                  child: Text(
                    user.username.isNotEmpty
                        ? user.username[0].toUpperCase()
                        : '?',
                    style: const TextStyle(
                      fontSize: 22,
                      color: Color(0xFF2563EB),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  user.username,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  user.email,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: isSuperAdmin
                        ? kError.withOpacity(0.18)
                        : Colors.green.withOpacity(0.18),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    user.role.name,
                    style: TextStyle(
                      fontSize: 11,
                      color: isSuperAdmin ? kError : Colors.green,
                      letterSpacing: 1.1,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                if (isSuperAdmin)
                  ListTile(
                    leading: const Icon(
                      Icons.admin_panel_settings,
                      color: kError,
                    ),
                    title: const Text(
                      'SaaS Control Panel',
                      style: TextStyle(color: Colors.white),
                    ),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const SaaSDashboardScreen(),
                        ),
                      );
                    },
                  ),
                if (user.isAdmin) ...[
                  const _SectionHeader(label: 'Operación'),
                  ListTile(
                    leading: const Icon(
                      Icons.qr_code_scanner,
                      color: Colors.teal,
                    ),
                    title: const Text(
                      'Recepción de Mercancía',
                      style: TextStyle(color: Colors.white),
                    ),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const ProStockReceptionScreen(),
                      ),
                    ),
                  ),
                  ListTile(
                    leading: const Icon(
                      Icons.bar_chart,
                      color: Colors.indigo,
                    ),
                    title: const Text(
                      'Dashboard de Ventas',
                      style: TextStyle(color: Colors.white),
                    ),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const SalesDashboardScreen(),
                      ),
                    ),
                  ),
                  ListTile(
                    leading: const Icon(
                      Icons.insights,
                      color: Colors.deepPurple,
                    ),
                    title: const Text(
                      'Análisis de Rentabilidad',
                      style: TextStyle(color: Colors.white),
                    ),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) =>
                        const ProfitabilityAnalysisScreen(),
                      ),
                    ),
                  ),
                  // Nuevo: Cierre de Turno (ADMIN)
                  ListTile(
                    leading: const Icon(
                      Icons.lock_clock,
                      color: Colors.amber,
                    ),
                    title: const Text(
                      'Turno y Cierre de Caja',
                      style: TextStyle(color: Colors.white),
                    ),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const ShiftScreen(),
                        ),
                      );
                    },
                  ),
                  const _SectionHeader(label: 'Configuración'),
                  ListTile(
                    leading: const Icon(
                      Icons.people,
                      color: Colors.cyan,
                    ),
                    title: const Text(
                      'Gestionar Usuarios',
                      style: TextStyle(color: Colors.white),
                    ),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const UserListScreen(),
                      ),
                    ),
                  ),
                  ListTile(
                    leading: const Icon(
                      Icons.store,
                      color: Colors.brown,
                    ),
                    title: const Text(
                      'Gestionar Proveedores',
                      style: TextStyle(color: Colors.white),
                    ),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) =>
                        const SupplierManagementScreen(),
                      ),
                    ),
                  ),
                  ListTile(
                    leading: const Icon(
                      Icons.inventory,
                      color: Colors.purple,
                    ),
                    title: const Text(
                      'Gestión de Inventario',
                      style: TextStyle(color: Colors.white),
                    ),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) =>
                        const InventoryManagementScreen(),
                      ),
                    ),
                  ),
                  ListTile(
                    leading: const Icon(
                      Icons.menu_book,
                      color: Colors.orange,
                    ),
                    title: const Text(
                      'Gestión de Menú',
                      style: TextStyle(color: Colors.white),
                    ),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const ProductManagementScreen(),
                      ),
                    ),
                  ),
                  ListTile(
                    leading: const Icon(
                      Icons.table_bar,
                      color: Colors.lightBlue,
                    ),
                    title: const Text(
                      'Gestión de Mesas',
                      style: TextStyle(color: Colors.white),
                    ),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const TableManagementScreen(),
                        ),
                      );
                    },
                  ),
                ],
                if (user.role.name == 'CASHIER') ...[
                  const _SectionHeader(label: 'Operación'),
                  ListTile(
                    leading: const Icon(
                      Icons.lock_clock,
                      color: Colors.amber,
                    ),
                    title: const Text(
                      'Turno y Cierre de Caja',
                      style: TextStyle(color: Colors.white),
                    ),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const ShiftScreen(),
                        ),
                      );
                    },
                  ),
                ],
              ],
            ),
          ),
          const Divider(color: Colors.white24, height: 1),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.white),
            title: const Text(
              'Cerrar sesión',
              style: TextStyle(color: Colors.white),
            ),
            onTap: onLogout,
          ),
        ],
      ),
    );
  }
}

class _DrawerNavigation extends StatelessWidget {
  const _DrawerNavigation({required this.user});

  final CurrentUser user;

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthService>(context, listen: false);

    return Drawer(
      child: Container(
        color: const Color(0xFF0F172A),
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration:
              const BoxDecoration(color: Color(0xFF020617)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: const Color(0xFF1F2937),
                    child: Text(
                      user.username.isNotEmpty
                          ? user.username[0].toUpperCase()
                          : '?',
                      style: const TextStyle(
                        fontSize: 22,
                        color: Color(0xFF2563EB),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    user.username,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    user.email,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            if (user.isSuperAdmin)
              ListTile(
                leading: const Icon(
                  Icons.admin_panel_settings,
                  color: kError,
                ),
                title: const Text(
                  'SaaS Control Panel',
                  style: TextStyle(color: Colors.white),
                ),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const SaaSDashboardScreen(),
                    ),
                  );
                },
              ),
            if (user.isAdmin) ...[
              const _SectionHeader(label: 'Operación'),
              ListTile(
                leading: const Icon(
                  Icons.qr_code_scanner,
                  color: Colors.teal,
                ),
                title: const Text(
                  'Recepción de Mercancía',
                  style: TextStyle(color: Colors.white),
                ),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const ProStockReceptionScreen(),
                  ),
                ),
              ),
              ListTile(
                leading: const Icon(
                  Icons.bar_chart,
                  color: Colors.indigo,
                ),
                title: const Text(
                  'Dashboard de Ventas',
                  style: TextStyle(color: Colors.white),
                ),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const SalesDashboardScreen(),
                  ),
                ),
              ),
              ListTile(
                leading: const Icon(
                  Icons.insights,
                  color: Colors.deepPurple,
                ),
                title: const Text(
                  'Análisis de Rentabilidad',
                  style: TextStyle(color: Colors.white),
                ),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) =>
                    const ProfitabilityAnalysisScreen(),
                  ),
                ),
              ),
              // Cierre de turno ADMIN en drawer
              ListTile(
                leading: const Icon(
                  Icons.lock_clock,
                  color: Colors.amber,
                ),
                title: const Text(
                  'Turno y Cierre de Caja',
                  style: TextStyle(color: Colors.white),
                ),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const ShiftScreen(),
                    ),
                  );
                },
              ),
              const _SectionHeader(label: 'Configuración'),
              ListTile(
                leading: const Icon(
                  Icons.people,
                  color: Colors.cyan,
                ),
                title: const Text(
                  'Gestionar Usuarios',
                  style: TextStyle(color: Colors.white),
                ),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const UserListScreen(),
                  ),
                ),
              ),
              ListTile(
                leading: const Icon(
                  Icons.store,
                  color: Colors.brown,
                ),
                title: const Text(
                  'Gestionar Proveedores',
                  style: TextStyle(color: Colors.white),
                ),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) =>
                    const SupplierManagementScreen(),
                  ),
                ),
              ),
              ListTile(
                leading: const Icon(
                  Icons.inventory,
                  color: Colors.purple,
                ),
                title: const Text(
                  'Gestión de Inventario',
                  style: TextStyle(color: Colors.white),
                ),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) =>
                    const InventoryManagementScreen(),
                  ),
                ),
              ),
              ListTile(
                leading: const Icon(
                  Icons.menu_book,
                  color: Colors.orange,
                ),
                title: const Text(
                  'Gestión de Menú',
                  style: TextStyle(color: Colors.white),
                ),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const ProductManagementScreen(),
                  ),
                ),
              ),
              ListTile(
                leading: const Icon(
                  Icons.table_bar,
                  color: Colors.lightBlue,
                ),
                title: const Text(
                  'Gestión de Mesas',
                  style: TextStyle(color: Colors.white),
                ),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const TableManagementScreen(),
                    ),
                  );
                },
              ),
            ],
            if (user.role.name == 'CASHIER') ...[
              const _SectionHeader(label: 'Operación'),
              ListTile(
                leading: const Icon(
                  Icons.lock_clock,
                  color: Colors.amber,
                ),
                title: const Text(
                  'Turno y Cierre de Caja',
                  style: TextStyle(color: Colors.white),
                ),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const ShiftScreen(),
                    ),
                  );
                },
              ),
            ],
            const Divider(color: Colors.white24),
            SwitchListTile(
              title: const Text(
                'Modo noche',
                style: TextStyle(color: Colors.white),
              ),
              value: auth.isDarkMode,
              onChanged: (_) => auth.toggleDarkMode(),
              secondary: Icon(
                auth.isDarkMode ? Icons.dark_mode : Icons.light_mode,
                color: Colors.white,
              ),
            ),
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.white),
              title: const Text(
                'Cerrar sesión',
                style: TextStyle(color: Colors.white),
              ),
              onTap: () {
                Navigator.pop(context);
                auth.logout();
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.title,
    required this.onRefresh,
  });

  final String title;
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      decoration: const BoxDecoration(
        color: Color(0xFF0F172A),
        boxShadow: [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          const Spacer(),
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: onRefresh,
            tooltip: 'Actualizar datos',
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding:
      const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Text(
        label.toUpperCase(),
        style: TextStyle(
          color: Colors.white.withOpacity(0.7),
          fontSize: 11,
          letterSpacing: 1.1,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
