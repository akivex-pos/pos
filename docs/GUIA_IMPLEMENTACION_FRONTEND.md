# 🚀 Guía de Implementación Frontend - AKIVEX

## 📁 Estructura Creada

```
lib/
├── models/akivex/
│   ├── product.dart              # Modelo de productos
│   ├── product_modifier.dart     # Modelo de modificadores
│   ├── order.dart                # Modelo de órdenes
│   ├── order_split.dart          # Modelo de división de cuenta
│   ├── kitchen_order.dart        # Modelo de comandas
│   └── table.dart                # Modelo de mesas
├── services/
│   └── akivex_api_service.dart   # Servicio API completo
├── config/
│   └── akivex_config.dart        # Configuración centralizada
└── docs/
    ├── CONTEXTO_FRONTEND_AKIVEX.md
    └── GUIA_IMPLEMENTACION_FRONTEND.md
```

## 🎯 Próximos Pasos

### 1. Configurar el Backend URL

Edita `lib/config/akivex_config.dart` y actualiza:

```dart
static const String baseUrl = 'http://TU_IP:8080/api';
static const int defaultTenantId = TU_TENANT_ID;
```

### 2. Crear Provider para Gestión de Estado

Crea `lib/providers/akivex_provider.dart`:

```dart
import 'package:flutter/foundation.dart';
import '../services/akivex_api_service.dart';
import '../models/akivex/order.dart';
import '../models/akivex/product.dart';
import '../config/akivex_config.dart';

class AkivexProvider with ChangeNotifier {
  final AkivexApiService _apiService;
  
  List<Product> _products = [];
  List<Order> _orders = [];
  Order? _currentOrder;
  bool _isLoading = false;
  String? _error;

  AkivexProvider()
      : _apiService = AkivexApiService(
          baseUrl: AkivexConfig.baseUrl,
          tenantId: AkivexConfig.defaultTenantId,
        );

  // Getters
  List<Product> get products => _products;
  List<Order> get orders => _orders;
  Order? get currentOrder => _currentOrder;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Cargar productos
  Future<void> loadProducts() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _products = await _apiService.getProducts();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Crear orden
  Future<void> createOrder({int? tableId, required OrderType type}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _currentOrder = await _apiService.createOrder(
        tableId: tableId,
        type: type,
      );
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Agregar item a orden
  Future<void> addItemToOrder({
    required int productId,
    required int quantity,
  }) async {
    if (_currentOrder == null) return;

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _apiService.addOrderItem(
        orderId: _currentOrder!.id,
        productId: productId,
        quantity: quantity,
      );
      // Recargar orden
      _currentOrder = await _apiService.getOrder(_currentOrder!.id);
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Pagar orden
  Future<void> payOrder(PaymentMethod method) async {
    if (_currentOrder == null) return;

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _currentOrder = await _apiService.payOrder(
        orderId: _currentOrder!.id,
        paymentMethod: method,
      );
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
```

### 3. Registrar Provider en main.dart

```dart
import 'package:provider/provider.dart';
import 'providers/akivex_provider.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AkivexProvider()),
        // ... otros providers
      ],
      child: MyApp(),
    ),
  );
}
```

### 4. Crear Pantallas Principales

#### A. Dashboard de Mesas

Crea `lib/screens/gastro/tables_dashboard_screen.dart`:

```dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/akivex_provider.dart';
import '../../models/akivex/table.dart';

class TablesDashboardScreen extends StatefulWidget {
  @override
  _TablesDashboardScreenState createState() => _TablesDashboardScreenState();
}

class _TablesDashboardScreenState extends State<TablesDashboardScreen> {
  @override
  void initState() {
    super.initState();
    // Cargar mesas
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Mesas')),
      body: GridView.builder(
        padding: EdgeInsets.all(16),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
        ),
        itemCount: 12, // Número de mesas
        itemBuilder: (context, index) {
          return TableCard(
            tableNumber: '${index + 1}',
            status: TableStatus.available,
            onTap: () {
              // Navegar a pantalla de orden
            },
          );
        },
      ),
    );
  }
}

class TableCard extends StatelessWidget {
  final String tableNumber;
  final TableStatus status;
  final VoidCallback onTap;

  const TableCard({
    required this.tableNumber,
    required this.status,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    Color color;
    switch (status) {
      case TableStatus.available:
        color = Color(0xFF10B981); // Verde
        break;
      case TableStatus.occupied:
        color = Color(0xFFEF4444); // Rojo
        break;
      case TableStatus.reserved:
        color = Color(0xFFF59E0B); // Naranja
        break;
    }

    return InkWell(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          border: Border.all(color: color, width: 2),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.table_restaurant, size: 48, color: color),
            SizedBox(height: 8),
            Text(
              'Mesa $tableNumber',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            Text(
              status.displayName,
              style: TextStyle(color: color),
            ),
          ],
        ),
      ),
    );
  }
}
```

#### B. Pantalla de Orden

Crea `lib/screens/gastro/order_screen.dart`:

```dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/akivex_provider.dart';
import '../../models/akivex/product.dart';

class OrderScreen extends StatelessWidget {
  final int tableId;

  const OrderScreen({required this.tableId});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AkivexProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: Text('Mesa $tableId'),
        actions: [
          IconButton(
            icon: Icon(Icons.kitchen),
            onPressed: () {
              // Enviar a cocina
            },
          ),
          IconButton(
            icon: Icon(Icons.payment),
            onPressed: () {
              // Pagar
            },
          ),
        ],
      ),
      body: Row(
        children: [
          // Lista de productos
          Expanded(
            flex: 2,
            child: ProductList(),
          ),
          // Orden actual
          Expanded(
            flex: 1,
            child: OrderSummary(),
          ),
        ],
      ),
    );
  }
}

class ProductList extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AkivexProvider>(context);

    return GridView.builder(
      padding: EdgeInsets.all(16),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.8,
      ),
      itemCount: provider.products.length,
      itemBuilder: (context, index) {
        final product = provider.products[index];
        return ProductCard(product: product);
      },
    );
  }
}

class ProductCard extends StatelessWidget {
  final Product product;

  const ProductCard({required this.product});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: () {
          // Agregar a orden
          Provider.of<AkivexProvider>(context, listen: false)
              .addItemToOrder(productId: product.id, quantity: 1);
        },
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
}

class OrderSummary extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AkivexProvider>(context);
    final order = provider.currentOrder;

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
                return ListTile(
                  title: Text(item.productName),
                  subtitle: Text('Cantidad: ${item.quantity}'),
                  trailing: Text('\$${item.totalPrice.toStringAsFixed(0)}'),
                );
              },
            ),
          ),
          Divider(),
          Padding(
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
                SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    // Pagar
                  },
                  child: Text('PAGAR'),
                  style: ElevatedButton.styleFrom(
                    minimumSize: Size(double.infinity, 50),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
```

### 5. Probar la Integración

1. Asegúrate de que el backend esté corriendo en `http://localhost:8080`
2. Ejecuta la app: `flutter run`
3. Prueba el flujo completo:
   - Ver productos
   - Crear orden
   - Agregar items
   - Pagar

## 🧪 Testing

### Prueba Manual

1. Abre Postman e importa la colección AKIVEX
2. Prueba cada endpoint manualmente
3. Verifica que los datos se muestren correctamente en la app

### Prueba de Integración

Crea `test/akivex_api_service_test.dart`:

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:sistema_pos/services/akivex_api_service.dart';
import 'package:sistema_pos/config/akivex_config.dart';

void main() {
  late AkivexApiService apiService;

  setUp(() {
    apiService = AkivexApiService(
      baseUrl: AkivexConfig.baseUrl,
      tenantId: AkivexConfig.defaultTenantId,
    );
  });

  group('Products API', () {
    test('Get all products', () async {
      final products = await apiService.getProducts();
      expect(products, isNotEmpty);
    });

    test('Get product by id', () async {
      final product = await apiService.getProduct(1);
      expect(product.id, equals(1));
    });
  });

  group('Orders API', () {
    test('Create order', () async {
      final order = await apiService.createOrder(
        tableId: 1,
        type: OrderType.dineIn,
      );
      expect(order.status, equals(OrderStatus.open));
    });
  });
}
```

## 📚 Recursos Adicionales

- [Documentación Backend](./CONTEXTO_FRONTEND_AKIVEX.md)
- [Colección Postman](../AKIVEX_Postman_Collection.json)
- [Flutter Provider](https://pub.dev/packages/provider)
- [Dio HTTP Client](https://pub.dev/packages/dio)

## 🐛 Troubleshooting

### Error de conexión

```
Error: Connection refused
```

**Solución:** Verifica que el backend esté corriendo y que la URL sea correcta.

### Error de tenant

```
Error 403: Tenant not found
```

**Solución:** Verifica que el `X-Tenant-ID` header esté configurado correctamente.

### Error de CORS (Web)

```
Error: CORS policy
```

**Solución:** Configura CORS en el backend para permitir requests desde `localhost`.

## 🎯 Checklist de Implementación

- [ ] Configurar URL del backend
- [ ] Crear provider de gestión de estado
- [ ] Implementar pantalla de mesas
- [ ] Implementar pantalla de orden
- [ ] Implementar selección de modificadores
- [ ] Implementar división de cuenta
- [ ] Implementar comandas de cocina
- [ ] Implementar pantalla de pago
- [ ] Agregar manejo de errores
- [ ] Agregar loading states
- [ ] Probar flujo completo
- [ ] Optimizar rendimiento

---

**¡Éxito con la implementación!** 🚀
