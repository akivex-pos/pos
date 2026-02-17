# 🍽️ AKIVEX - Sistema POS Multi-Tenant

## 📖 Descripción

AKIVEX es un sistema POS (Point of Sale) multi-tenant diseñado para tres sectores principales en Colombia:

- **🍽 GASTRO:** Restaurantes, cafeterías, bares
- **🛍 RETAIL:** Tiendas, boutiques
- **💆 SERVICES:** Barberías, spas, salones de belleza

## ✨ Características Principales

### Módulo GASTRO (Restaurantes)

- ✅ Gestión de mesas con estados (disponible, ocupada, reservada)
- ✅ Órdenes con múltiples items
- ✅ Modificadores de productos (sin cebolla, extra queso, etc.)
- ✅ División de cuenta (igual, por item, personalizada)
- ✅ Comandas de cocina por estación (cocina, bar, parrilla, etc.)
- ✅ Múltiples métodos de pago (efectivo, tarjeta, transferencia)
- ✅ Facturación electrónica asíncrona

### Módulo RETAIL (Tiendas)

- ✅ POS simplificado
- ✅ Búsqueda por código de barras
- ✅ Control de inventario
- ✅ Alertas de stock bajo

### Módulo SERVICES (Servicios)

- ✅ Gestión de servicios
- ✅ Asignación de empleados
- ✅ Cálculo de comisiones

## 🏗️ Arquitectura

### Backend
- **Framework:** Spring Boot
- **Base de datos:** PostgreSQL
- **API:** RESTful
- **Autenticación:** JWT
- **Multi-tenancy:** Header-based (`X-Tenant-ID`)

### Frontend (Flutter)
- **Framework:** Flutter 3.0+
- **Estado:** Provider
- **HTTP Client:** Dio
- **Almacenamiento:** Flutter Secure Storage

## 📁 Estructura del Proyecto

```
lib/
├── models/akivex/           # Modelos de datos
│   ├── product.dart
│   ├── product_modifier.dart
│   ├── order.dart
│   ├── order_split.dart
│   ├── kitchen_order.dart
│   ├── table.dart
│   └── akivex_models.dart   # Exportación centralizada
├── services/
│   └── akivex_api_service.dart  # Cliente API
├── config/
│   └── akivex_config.dart   # Configuración
└── screens/gastro/          # Pantallas (por implementar)
    ├── tables_dashboard_screen.dart
    ├── order_screen.dart
    └── kitchen_screen.dart
```

## 🚀 Inicio Rápido

### 1. Configuración

Edita `lib/config/akivex_config.dart`:

```dart
static const String baseUrl = 'http://TU_IP:8080/api';
static const int defaultTenantId = 1;
```

### 2. Uso Básico

```dart
import 'package:sistema_pos/services/akivex_api_service.dart';
import 'package:sistema_pos/models/akivex/akivex_models.dart';
import 'package:sistema_pos/config/akivex_config.dart';

// Inicializar servicio
final apiService = AkivexApiService(
  baseUrl: AkivexConfig.baseUrl,
  tenantId: AkivexConfig.defaultTenantId,
);

// Obtener productos
final products = await apiService.getProducts();

// Crear orden
final order = await apiService.createOrder(
  tableId: 5,
  type: OrderType.dineIn,
);

// Agregar item
await apiService.addOrderItem(
  orderId: order.id,
  productId: 1,
  quantity: 2,
);

// Pagar
await apiService.payOrder(
  orderId: order.id,
  paymentMethod: PaymentMethod.card,
);
```

## 📊 Flujos de Trabajo

### Flujo de Orden en Restaurante

```
1. Seleccionar mesa
   ↓
2. Crear orden (POST /api/orders)
   ↓
3. Agregar productos (POST /api/orders/{id}/items)
   ↓
4. Agregar modificadores (POST /api/orders/{id}/items/{itemId}/modifiers)
   ↓
5. Enviar a cocina (POST /api/orders/{id}/send-to-kitchen)
   ↓
6. Dividir cuenta (POST /api/orders/{id}/split) [Opcional]
   ↓
7. Pagar (POST /api/orders/{id}/pay)
```

### Flujo de Comanda en Cocina

```
1. Recibir comanda (GET /api/kitchen-orders?status=PENDING)
   ↓
2. Marcar como preparando (PUT /api/kitchen-orders/{id}/status)
   ↓
3. Marcar como listo (PUT /api/kitchen-orders/{id}/status)
   ↓
4. Marcar como entregado (PUT /api/kitchen-orders/{id}/status)
```

## 🎨 Componentes UI Sugeridos

### 1. TableCard
Tarjeta visual para representar una mesa con su estado.

### 2. ProductCard
Tarjeta de producto con imagen, nombre, precio y botón de agregar.

### 3. ModifierSelector
Selector de modificadores con checkboxes/radios según el tipo.

### 4. OrderSummary
Resumen de la orden con items, modificadores y total.

### 5. SplitPaymentDialog
Diálogo para dividir la cuenta y procesar pagos.

### 6. KitchenCard
Tarjeta de comanda con botones de estado.

## 🧪 Testing

### Datos de Prueba

```dart
// Tenant
tenantId: 1

// Productos
Hamburguesa: $15,000
Cerveza: $5,000
Postre: $8,000

// Modificadores
Sin cebolla: $0
Extra queso: +$2,000
Término medio: $0
```

### Flujo de Prueba Completo

```dart
// 1. Crear orden
final order = await apiService.createOrder(
  tableId: 5,
  type: OrderType.dineIn,
);

// 2. Agregar 2 hamburguesas
await apiService.addOrderItem(
  orderId: order.id,
  productId: 1, // Hamburguesa
  quantity: 2,
);

// 3. Agregar modificador a una hamburguesa
final orderWithItems = await apiService.getOrder(order.id);
await apiService.addOrderItemModifier(
  orderId: order.id,
  itemId: orderWithItems.items[0].id,
  modifierId: 2, // Extra queso
);

// 4. Enviar a cocina
await apiService.sendToKitchen(
  orderId: order.id,
  station: KitchenStation.cocina,
);

// 5. Dividir cuenta en 2
final split = await apiService.splitOrder(
  orderId: order.id,
  splitCount: 2,
  type: SplitType.equal,
);

// 6. Pagar primera división
await apiService.paySplitOrder(
  orderId: order.id,
  splitId: split.id,
  splitNumber: 1,
  paymentMethod: 'CARD',
);

// 7. Pagar segunda división
await apiService.paySplitOrder(
  orderId: order.id,
  splitId: split.id,
  splitNumber: 2,
  paymentMethod: 'CASH',
);

// Total esperado: $32,000 ($15,000 + $17,000)
// Por división: $16,000 c/u
```

## 📚 Documentación

- [Contexto Frontend](./CONTEXTO_FRONTEND_AKIVEX.md) - Documentación completa del backend
- [Guía de Implementación](./GUIA_IMPLEMENTACION_FRONTEND.md) - Pasos detallados para implementar
- Colección Postman - Para probar endpoints

## 🔐 Seguridad

### Autenticación
- JWT tokens (por implementar)
- Almacenamiento seguro con `flutter_secure_storage`

### Multi-tenancy
- Header `X-Tenant-ID` en cada request
- Aislamiento de datos por tenant

## 🐛 Troubleshooting

### Error de conexión
```
Error: Connection refused
```
**Solución:** Verifica que el backend esté corriendo en `http://localhost:8080`

### Error de tenant
```
Error 403: Tenant not found
```
**Solución:** Verifica el `tenantId` en la configuración

### Error de CORS (Web)
```
Error: CORS policy
```
**Solución:** Configura CORS en el backend para permitir requests desde localhost

## 🎯 Roadmap

### Fase 1: MVP Restaurante (2 semanas) ✅
- [x] Modelos de datos
- [x] Servicio API
- [ ] Dashboard de mesas
- [ ] Pantalla de orden
- [ ] Modificadores
- [ ] División de cuenta
- [ ] Comandas cocina

### Fase 2: Retail (1 semana)
- [ ] POS simplificado
- [ ] Búsqueda por código de barras
- [ ] Control de inventario

### Fase 3: Services (1 semana)
- [ ] Gestión de servicios
- [ ] Asignación de empleados
- [ ] Comisiones

### Fase 4: Optimizaciones
- [ ] WebSocket para actualizaciones en tiempo real
- [ ] Caché local
- [ ] Modo offline
- [ ] Sincronización

## 📞 Soporte

**Backend Lead:** Carlos  
**Email:** carlos@akivex.com  
**Slack:** #akivex-backend

---

**Versión:** 1.0  
**Última actualización:** Febrero 16, 2026  
**Estado:** ✅ Backend listo, Frontend en desarrollo
