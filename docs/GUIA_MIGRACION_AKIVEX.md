# 🔄 Guía de Migración e Integración AKIVEX

## 📊 Análisis del Sistema Actual

### Backend Existente
- **URL:** `http://192.168.2.33:8080/api`
- **Autenticación:** JWT con roles (ADMIN, CASHIER, WAITER, SUPER_ADMIN)
- **Multi-tenant:** Basado en `companyId` del JWT
- **Features:** Productos, Órdenes, Mesas, Inventario, Turnos, Reportes

### Backend AKIVEX (Nuevo)
- **URL:** `http://localhost:8080/api` (configurable)
- **Autenticación:** JWT (compatible)
- **Multi-tenant:** Header `X-Tenant-ID`
- **Features Nuevas:** Modificadores, División de cuenta, Comandas cocina

## 🎯 Estrategia de Integración

### Opción 1: Coexistencia (Recomendada)
Mantener ambos backends y usar AKIVEX solo para features específicas de restaurante.

**Ventajas:**
- No rompe funcionalidad existente
- Migración gradual
- Rollback fácil

**Desventajas:**
- Dos backends a mantener
- Complejidad adicional

### Opción 2: Migración Completa
Reemplazar completamente el backend existente por AKIVEX.

**Ventajas:**
- Un solo backend
- Arquitectura simplificada

**Desventajas:**
- Requiere migración de datos
- Mayor riesgo
- Tiempo de desarrollo

## 🚀 Implementación (Opción 1 - Coexistencia)

### Paso 1: Configurar Providers

Edita `lib/main.dart` y agrega el nuevo provider:

```dart
import 'providers/akivex_provider.dart';

void main() async {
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
        
        // NUEVO: Provider de AKIVEX
        ChangeNotifierProvider(
          create: (_) => AkivexProvider(
            tenantId: AkivexConfig.defaultTenantId,
          ),
        ),
      ],
      child: const AppEntry(),
    ),
  );
}
```

### Paso 2: Decidir Qué Backend Usar

Crea un helper para determinar qué backend usar según el tipo de negocio:

```dart
// lib/utils/backend_selector.dart
import '../models/business_config.dart';
import '../providers/config_provider.dart';

class BackendSelector {
  static bool shouldUseAkivex(ConfigProvider config) {
    // Usar AKIVEX solo para restaurantes (GASTRO)
    return config.isGastro;
  }
  
  static bool hasModifierSupport(ConfigProvider config) {
    return shouldUseAkivex(config);
  }
  
  static bool hasSplitBillSupport(ConfigProvider config) {
    return shouldUseAkivex(config);
  }
  
  static bool hasKitchenOrderSupport(ConfigProvider config) {
    return shouldUseAkivex(config);
  }
}
```

### Paso 3: Actualizar Pantallas Existentes

#### A. Pantalla de Mesas (screens/admin/tables_dashboard_screen.dart)

Agrega soporte para AKIVEX:

```dart
import 'package:provider/provider.dart';
import '../../providers/akivex_provider.dart';
import '../../providers/config_provider.dart';
import '../../utils/backend_selector.dart';

class TablesDashboardScreen extends StatefulWidget {
  @override
  _TablesDashboardScreenState createState() => _TablesDashboardScreenState();
}

class _TablesDashboardScreenState extends State<TablesDashboardScreen> {
  @override
  void initState() {
    super.initState();
    _loadTables();
  }

  Future<void> _loadTables() async {
    final config = Provider.of<ConfigProvider>(context, listen: false);
    
    if (BackendSelector.shouldUseAkivex(config)) {
      // Usar AKIVEX
      final akivex = Provider.of<AkivexProvider>(context, listen: false);
      await akivex.loadTables();
    } else {
      // Usar backend existente
      // Tu código actual aquí
    }
  }

  @override
  Widget build(BuildContext context) {
    final config = Provider.of<ConfigProvider>(context);
    
    if (BackendSelector.shouldUseAkivex(config)) {
      return _buildAkivexView();
    } else {
      return _buildLegacyView();
    }
  }

  Widget _buildAkivexView() {
    return Consumer<AkivexProvider>(
      builder: (context, akivex, child) {
        if (akivex.isLoading) {
          return Center(child: CircularProgressIndicator());
        }

        if (akivex.error != null) {
          return Center(child: Text('Error: ${akivex.error}'));
        }

        return GridView.builder(
          padding: EdgeInsets.all(16),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
          ),
          itemCount: akivex.tables.length,
          itemBuilder: (context, index) {
            final table = akivex.tables[index];
            return _buildTableCard(table);
          },
        );
      },
    );
  }

  Widget _buildLegacyView() {
    // Tu código actual aquí
    return Container();
  }

  Widget _buildTableCard(dynamic table) {
    // Implementación de la tarjeta de mesa
    return Card(
      child: InkWell(
        onTap: () => _openTable(table),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.table_restaurant, size: 48),
            SizedBox(height: 8),
            Text('Mesa ${table.number}'),
            Text(table.status.displayName),
          ],
        ),
      ),
    );
  }

  void _openTable(dynamic table) {
    // Navegar a pantalla de orden
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => OrderScreen(tableId: table.id),
      ),
    );
  }
}
```

#### B. Crear Nueva Pantalla de Orden con Modificadores

```dart
// lib/screens/gastro/akivex_order_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/akivex_provider.dart';
import '../../models/akivex/akivex_models.dart';

class AkivexOrderScreen extends StatefulWidget {
  final int tableId;

  const AkivexOrderScreen({required this.tableId});

  @override
  _AkivexOrderScreenState createState() => _AkivexOrderScreenState();
}

class _AkivexOrderScreenState extends State<AkivexOrderScreen> {
  @override
  void initState() {
    super.initState();
    _initializeOrder();
  }

  Future<void> _initializeOrder() async {
    final akivex = Provider.of<AkivexProvider>(context, listen: false);
    
    // Cargar productos
    await akivex.loadProducts();
    
    // Crear orden si no existe
    if (akivex.currentOrder == null) {
      await akivex.createOrder(
        tableId: widget.tableId,
        type: OrderType.dineIn,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Mesa ${widget.tableId}'),
        actions: [
          IconButton(
            icon: Icon(Icons.kitchen),
            onPressed: _sendToKitchen,
            tooltip: 'Enviar a cocina',
          ),
          IconButton(
            icon: Icon(Icons.call_split),
            onPressed: _splitBill,
            tooltip: 'Dividir cuenta',
          ),
          IconButton(
            icon: Icon(Icons.payment),
            onPressed: _pay,
            tooltip: 'Pagar',
          ),
        ],
      ),
      body: Consumer<AkivexProvider>(
        builder: (context, akivex, child) {
          if (akivex.isLoading) {
            return Center(child: CircularProgressIndicator());
          }

          return Row(
            children: [
              // Lista de productos
              Expanded(
                flex: 2,
                child: _buildProductList(akivex),
              ),
              // Resumen de orden
              Expanded(
                flex: 1,
                child: _buildOrderSummary(akivex),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildProductList(AkivexProvider akivex) {
    return GridView.builder(
      padding: EdgeInsets.all(16),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.8,
      ),
      itemCount: akivex.products.length,
      itemBuilder: (context, index) {
        final product = akivex.products[index];
        return _buildProductCard(product, akivex);
      },
    );
  }

  Widget _buildProductCard(Product product, AkivexProvider akivex) {
    return Card(
      child: InkWell(
        onTap: () => _addProduct(product, akivex),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.fastfood, size: 48),
            SizedBox(height: 8),
            Text(
              product.name,
              textAlign: TextAlign.center,
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            Text(
              '\$${product.price.toStringAsFixed(0)}',
              style: TextStyle(color: Colors.green),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderSummary(AkivexProvider akivex) {
    final order = akivex.currentOrder;

    if (order == null) {
      return Center(child: Text('No hay orden activa'));
    }

    return Container(
      color: Colors.grey[100],
      child: Column(
        children: [
          Expanded(
            child: ListView.builder(
              itemCount: order.items.length,
              itemBuilder: (context, index) {
                final item = order.items[index];
                return _buildOrderItem(item);
              },
            ),
          ),
          Divider(),
          _buildTotal(order),
        ],
      ),
    );
  }

  Widget _buildOrderItem(OrderItem item) {
    return ExpansionTile(
      title: Text(item.productName),
      subtitle: Text('Cantidad: ${item.quantity}'),
      trailing: Text('\$${item.totalPrice.toStringAsFixed(0)}'),
      children: [
        if (item.modifiers.isNotEmpty)
          ...item.modifiers.map((mod) => ListTile(
                dense: true,
                title: Text('  • ${mod.modifierName}'),
                trailing: Text(
                  mod.priceAdjustment >= 0
                      ? '+\$${mod.priceAdjustment.toStringAsFixed(0)}'
                      : '-\$${(-mod.priceAdjustment).toStringAsFixed(0)}',
                ),
              )),
        ListTile(
          dense: true,
          title: Text('Agregar modificador'),
          leading: Icon(Icons.add),
          onTap: () => _showModifiers(item),
        ),
      ],
    );
  }

  Widget _buildTotal(Order order) {
    return Padding(
      padding: EdgeInsets.all(16),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Total:', style: TextStyle(fontSize: 20)),
              Text(
                '\$${order.totalAmount.toStringAsFixed(0)}',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _addProduct(Product product, AkivexProvider akivex) async {
    await akivex.addItemToCurrentOrder(
      productId: product.id,
      quantity: 1,
    );

    // Cargar modificadores del producto
    await akivex.loadProductModifiers(product.id);

    // Si tiene modificadores, mostrarlos
    final modifiers = akivex.getModifiersForProduct(product.id);
    if (modifiers.isNotEmpty) {
      _showModifiersForNewItem(product, modifiers);
    }
  }

  void _showModifiersForNewItem(Product product, List<ProductModifier> modifiers) {
    // Mostrar diálogo de modificadores
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Modificadores para ${product.name}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: modifiers.map((mod) => CheckboxListTile(
                title: Text(mod.name),
                subtitle: Text(
                  mod.priceAdjustment >= 0
                      ? '+\$${mod.priceAdjustment.toStringAsFixed(0)}'
                      : 'Gratis',
                ),
                value: false,
                onChanged: (value) {
                  // Agregar modificador
                },
              )).toList(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cerrar'),
          ),
        ],
      ),
    );
  }

  void _showModifiers(OrderItem item) {
    // Similar a _showModifiersForNewItem
  }

  Future<void> _sendToKitchen() async {
    final akivex = Provider.of<AkivexProvider>(context, listen: false);
    
    // Mostrar diálogo para seleccionar estación
    final station = await showDialog<KitchenStation>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Seleccionar estación'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: KitchenStation.values.map((s) => ListTile(
                title: Text(s.displayName),
                onTap: () => Navigator.pop(context, s),
              )).toList(),
        ),
      ),
    );

    if (station != null) {
      await akivex.sendCurrentOrderToKitchen(station: station);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Orden enviada a ${station.displayName}')),
      );
    }
  }

  Future<void> _splitBill() async {
    final akivex = Provider.of<AkivexProvider>(context, listen: false);
    
    // Mostrar diálogo para dividir cuenta
    final splitCount = await showDialog<int>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('¿En cuántas partes dividir?'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [2, 3, 4, 5].map((count) => ListTile(
                title: Text('$count personas'),
                onTap: () => Navigator.pop(context, count),
              )).toList(),
        ),
      ),
    );

    if (splitCount != null) {
      final split = await akivex.splitCurrentOrder(
        splitCount: splitCount,
        type: SplitType.equal,
      );
      
      // Mostrar pantalla de pago dividido
      _showSplitPayment(split);
    }
  }

  void _showSplitPayment(OrderSplit split) {
    // Implementar pantalla de pago dividido
  }

  Future<void> _pay() async {
    final akivex = Provider.of<AkivexProvider>(context, listen: false);
    
    // Mostrar diálogo para seleccionar método de pago
    final method = await showDialog<PaymentMethod>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Método de pago'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: PaymentMethod.values.map((m) => ListTile(
                title: Text(m.value),
                onTap: () => Navigator.pop(context, m),
              )).toList(),
        ),
      ),
    );

    if (method != null) {
      await akivex.payCurrentOrder(method);
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Pago procesado exitosamente')),
      );
    }
  }
}
```

### Paso 4: Configurar URL del Backend

Edita `lib/config/akivex_config.dart`:

```dart
class AkivexConfig {
  // Cambiar según tu entorno
  static const String baseUrl = 'http://TU_IP:8080/api';
  static const int defaultTenantId = 1; // Obtener del JWT si es posible
  
  // ... resto del código
}
```

### Paso 5: Probar la Integración

1. Asegúrate de que ambos backends estén corriendo
2. Ejecuta la app: `flutter run`
3. Inicia sesión
4. Si el negocio es GASTRO, verás las features de AKIVEX
5. Si es RETAIL/SERVICE, verás el sistema existente

## 🧪 Testing

### Test de Integración

```dart
// test/integration/akivex_integration_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:sistema_pos/services/unified_api_service.dart';
import 'package:sistema_pos/models/akivex/akivex_models.dart';

void main() {
  late UnifiedApiService apiService;

  setUp(() {
    apiService = UnifiedApiService.akivex(tenantId: 1);
  });

  group('AKIVEX Integration', () {
    test('Get products', () async {
      final products = await apiService.getProducts();
      expect(products, isNotEmpty);
    });

    test('Create order flow', () async {
      // Crear orden
      final order = await apiService.createOrder(
        tableId: 1,
        type: OrderType.dineIn,
      );
      expect(order.status, equals(OrderStatus.open));

      // Agregar item
      await apiService.addOrderItem(
        orderId: order.id,
        productId: 1,
        quantity: 2,
      );

      // Verificar
      final updated = await apiService.getOrder(order.id);
      expect(updated.items.length, equals(1));
    });
  });
}
```

## 📊 Checklist de Migración

- [ ] Configurar AkivexProvider en main.dart
- [ ] Crear BackendSelector helper
- [ ] Actualizar TablesDashboardScreen
- [ ] Crear AkivexOrderScreen
- [ ] Configurar URL del backend AKIVEX
- [ ] Probar flujo completo de orden
- [ ] Probar modificadores
- [ ] Probar división de cuenta
- [ ] Probar comandas de cocina
- [ ] Agregar tests de integración
- [ ] Documentar cambios
- [ ] Capacitar al equipo

## 🐛 Troubleshooting

### Error: "Modificadores solo disponibles en backend AKIVEX"
**Causa:** Intentando usar features de AKIVEX con backend legacy  
**Solución:** Verificar que `BackendSelector.shouldUseAkivex()` retorne `true`

### Error: "X-Tenant-ID header missing"
**Causa:** Backend AKIVEX requiere tenant ID  
**Solución:** Configurar `tenantId` en `AkivexConfig` o extraerlo del JWT

### Error de CORS
**Causa:** Backend no permite requests desde el frontend  
**Solución:** Configurar CORS en el backend para permitir tu dominio

## 📞 Soporte

Si tienes problemas con la integración, revisa:
1. Logs del backend AKIVEX
2. Logs de Dio en el frontend
3. Documentación en `docs/CONTEXTO_FRONTEND_AKIVEX.md`

---

**Última actualización:** Febrero 16, 2026  
**Versión:** 1.0
