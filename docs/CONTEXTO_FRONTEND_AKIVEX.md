# 📱 CONTEXTO PARA FRONTEND - AKIVEX

**Objetivo:** Documentación completa del backend para desarrollo del frontend  
**Fecha:** Febrero 16, 2026  
**Estado Backend:** ✅ LISTO Y PROBADO

---

## 🎯 RESUMEN EJECUTIVO

AKIVEX es un POS multi-tenant para Colombia con 3 sectores:
- 🍽 GASTRO (restaurantes, cafeterías, bares)
- 🛍 RETAIL (tiendas, boutiques)
- 💆 SERVICES (barberías, spas, salones)

**Features implementadas:**
- ✅ Modificadores de producto
- ✅ División de cuenta
- ✅ Comandas cocina/bar
- ✅ Facturación electrónica asíncrona
- ✅ Multi-tenant
- ✅ Control de inventario 

---

## 🔌 API BASE

**URL Base:** `http://localhost:8080/api`  
**Autenticación:** JWT (pendiente implementar en frontend)  
**Multi-tenancy:** Header `X-Tenant-ID` en cada request

---

## 📋 ENDPOINTS PRINCIPALES

### 1. Productos

```
GET    /api/products
POST   /api/products
GET    /api/products/{id}
PUT    /api/products/{id}
DELETE /api/products/{id}
```

**Modelo Product:**
```typescript
interface Product {
  id: number;
  name: string;
  price: number;
  category: string;
  type: 'STOCKABLE' | 'SERVICE' | 'COMPOSED';
  stock?: number;
  barcode?: string;
  isActive: boolean;
}
```

---

### 2. Modificadores

```
GET  /api/products/{productId}/modifiers
POST /api/products/{productId}/modifiers
```

**Modelo ProductModifier:**
```typescript
interface ProductModifier {
  id: number;
  productId: number;
  name: string;
  description?: string;
  priceAdjustment: number;  // Puede ser negativo
  type: 'ADDITION' | 'REMOVAL' | 'SUBSTITUTION' | 'PREPARATION';
  isActive: boolean;
  displayOrder: number;
}
```

**Ejemplo de uso:**
- "Sin cebolla" → type: REMOVAL, priceAdjustment: 0
- "Extra queso" → type: ADDITION, priceAdjustment: 2000
- "Término medio" → type: PREPARATION, priceAdjustment: 0

---

### 3. Órdenes

```
GET    /api/orders
POST   /api/orders
GET    /api/orders/{id}
PUT    /api/orders/{id}
POST   /api/orders/{id}/items
POST   /api/orders/{id}/items/{itemId}/modifiers
POST   /api/orders/{id}/pay
```

**Modelo Order:**
```typescript
interface Order {
  id: number;
  tableId?: number;
  type: 'DINE_IN' | 'TAKEOUT' | 'DELIVERY';
  status: 'OPEN' | 'PAID' | 'CANCELLED';
  items: OrderItem[];
  totalAmount: number;
  paymentMethod?: 'CASH' | 'CARD' | 'TRANSFER';
  createdAt: string;
}

interface OrderItem {
  id: number;
  productId: number;
  productName: string;
  quantity: number;
  priceAtMoment: number;
  modifiers: OrderItemModifier[];
  totalPrice: number;  // Calculado automáticamente
}

interface OrderItemModifier {
  id: number;
  modifierId: number;
  modifierName: string;
  priceAdjustment: number;
  type: string;
  customText?: string;
}
```

**Flujo típico:**
1. POST /api/orders → Crear orden
2. POST /api/orders/{id}/items → Agregar productos
3. POST /api/orders/{id}/items/{itemId}/modifiers → Agregar modificadores
4. POST /api/orders/{id}/pay → Pagar

---

### 4. División de Cuenta

```
POST /api/orders/{orderId}/split
POST /api/orders/{orderId}/split/{splitId}/pay
GET  /api/orders/{orderId}/split/summary
```

**Modelo OrderSplit:**
```typescript
interface OrderSplit {
  id: number;
  orderId: number;
  splitCount: number;
  type: 'EQUAL' | 'BY_ITEM' | 'CUSTOM';
  totalAmount: number;
  payments: OrderSplitPayment[];
}

interface OrderSplitPayment {
  id: number;
  splitNumber: number;
  amount: number;
  method: 'CASH' | 'CARD' | 'TRANSFER';
  status: 'PENDING' | 'COMPLETED' | 'FAILED';
  paidAt?: string;
}
```

**Flujo típico:**
1. POST /api/orders/{id}/split → Dividir cuenta
2. POST /api/orders/{id}/split/{splitId}/pay → Pagar cada división
3. GET /api/orders/{id}/split/summary → Ver resumen

---

### 5. Comandas Cocina

```
POST /api/orders/{orderId}/send-to-kitchen
PUT  /api/kitchen-orders/{id}/status
GET  /api/kitchen-orders?station=COCINA&status=PENDING
```

**Modelo KitchenOrder:**
```typescript
interface KitchenOrder {
  id: number;
  orderId: number;
  station: 'COCINA' | 'BAR' | 'PARRILLA' | 'POSTRES' | 'ENSALADAS';
  status: 'PENDING' | 'PREPARING' | 'READY' | 'DELIVERED';
  sentAt: string;
  readyAt?: string;
  deliveredAt?: string;
  itemIds: number[];
  notes?: string;
}
```

**Flujo típico:**
1. POST /api/orders/{id}/send-to-kitchen → Enviar a cocina
2. PUT /api/kitchen-orders/{id}/status → Actualizar estado
3. GET /api/kitchen-orders → Listar comandas pendientes

---

### 6. Mesas (Restaurantes)

```
GET    /api/tables
POST   /api/tables
GET    /api/tables/{id}
PUT    /api/tables/{id}
DELETE /api/tables/{id}
```

**Modelo Table:**
```typescript
interface Table {
  id: number;
  number: string;
  capacity: number;
  status: 'AVAILABLE' | 'OCCUPIED' | 'RESERVED';
  currentOrderId?: number;
}
```

---

## 🎨 PANTALLAS SUGERIDAS

### Para GASTRO (Restaurantes)

1. **Dashboard**
   - Mesas disponibles/ocupadas
   - Órdenes abiertas
   - Ventas del día

2. **Mesas**
   - Grid de mesas con estado
   - Click para abrir orden

3. **Orden**
   - Lista de productos
   - Agregar items
   - Agregar modificadores
   - Enviar a cocina
   - Dividir cuenta
   - Pagar

4. **Cocina** (Pantalla separada)
   - Comandas pendientes por estación
   - Botones: PREPARING, READY, DELIVERED

5. **Productos**
   - CRUD de productos
   - Gestión de modificadores

### Para RETAIL (Tiendas)

1. **POS**
   - Búsqueda de productos (código de barras)
   - Carrito de compra
   - Checkout rápido

2. **Inventario**
   - Lista de productos
   - Alertas de stock bajo
   - Ajustes de inventario

### Para SERVICES (Barberías/Spas)

1. **Servicios**
   - Lista de servicios disponibles
   - Asignación de empleado
   - Checkout

2. **Comisiones**
   - Reporte de ventas por empleado
   - Cálculo de comisiones

---

## 🔐 AUTENTICACIÓN (Pendiente)

**Flujo sugerido:**
1. POST /api/auth/login → Obtener JWT
2. Guardar token en localStorage
3. Incluir en header: `Authorization: Bearer {token}`

---

## 🎯 PRIORIDADES DE DESARROLLO

### Fase 1: MVP Restaurante (2 semanas)

1. **Semana 1:**
   - Login básico
   - Dashboard de mesas
   - Crear orden
   - Agregar productos

2. **Semana 2:**
   - Modificadores
   - División de cuenta
   - Pago
   - Comandas cocina

### Fase 2: Retail (1 semana)
- POS simplificado
- Búsqueda por código de barras
- Checkout rápido

### Fase 3: Services (1 semana)
- Gestión de servicios
- Asignación de empleados
- Comisiones

---

## 📊 ESTADOS Y FLUJOS

### Estado de Orden
```
OPEN → (agregar items) → (pagar) → PAID
  ↓
CANCELLED
```

### Estado de Comanda
```
PENDING → PREPARING → READY → DELIVERED
```

### Estado de División de Cuenta
```
PENDING → (pagar todas las divisiones) → COMPLETED
```

---

## 🎨 DISEÑO UI/UX

### Colores Sugeridos
- **Primary:** #2563eb (azul)
- **Success:** #10b981 (verde)
- **Warning:** #f59e0b (naranja)
- **Danger:** #ef4444 (rojo)
- **Neutral:** #6b7280 (gris)

### Componentes Clave

1. **ProductCard**
   - Imagen
   - Nombre
   - Precio
   - Botón agregar

2. **ModifierSelector**
   - Lista de modificadores
   - Checkbox/Radio según tipo
   - Precio ajustado visible

3. **OrderSummary**
   - Lista de items
   - Modificadores por item
   - Total calculado

4. **SplitPayment**
   - Número de divisiones
   - Monto por división
   - Método de pago por división

5. **KitchenCard**
   - Número de orden
   - Items
   - Notas
   - Botones de estado

---

## 🧪 TESTING

### Datos de Prueba

**Tenant:**
- ID: 1
- Name: "Restaurante Demo"

**Productos:**
- Hamburguesa: $15,000
- Cerveza: $5,000
- Postre: $8,000

**Modificadores:**
- Sin cebolla: $0
- Extra queso: +$2,000
- Término medio: $0

### Flujo de Prueba Completo

1. Crear orden en mesa 5
2. Agregar 2 hamburguesas
3. Agregar modificador "Extra queso" a 1 hamburguesa
4. Enviar a cocina
5. Dividir cuenta en 2
6. Pagar primera división con tarjeta
7. Pagar segunda división con efectivo

**Total esperado:** (15,000 + 17,000) = 32,000
**Por división:** 16,000 c/u

---

## 📚 DOCUMENTOS DE REFERENCIA

1. **ENTREGA_FINAL_COMPLETA.md** - Resumen técnico completo
2. **FEATURES_RESTAURANTE_COMPLETADAS.md** - Detalles de features
3. **GUIA_PRUEBAS_BACKEND.md** - Guía de pruebas
4. **AKIVEX_Postman_Collection.json** - Colección Postman

---

## 🚀 PRÓXIMOS PASOS

1. **Importar colección Postman** y probar endpoints
2. **Diseñar wireframes** de pantallas principales
3. **Implementar autenticación** (JWT)
4. **Desarrollar MVP** (Dashboard + Órdenes + Pago)
5. **Iterar** con feedback de pilotos

---

## 📞 CONTACTO

**Backend Lead:** Carlos  
**Email:** carlos@akivex.com  
**Slack:** #akivex-backend

---

**Última actualización:** Febrero 16, 2026  
**Versión Backend:** 1.0  
**Estado:** ✅ LISTO PARA FRONTEND
