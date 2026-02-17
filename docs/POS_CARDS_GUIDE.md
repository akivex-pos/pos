# 🃏 POS Cards - Guía de Uso

## 📋 Descripción

Sistema de Cards enterprise-grade reutilizable y desacoplado para AKIVEX POS, construido sobre el Design System implementado.

---

## 🎯 Componentes Disponibles

### 1. PosMetricCard
Card para mostrar métricas y KPIs con valor destacado.

### 2. PosActionCard
Card interactiva para acciones principales del sistema.

### 3. PosStatusCard
Card con indicador de estado lateral y código de color.

### 4. PosAlertCard
Card para notificaciones y mensajes importantes.

---

## 📦 Importación

```dart
import 'package:sistema_pos/presentation/widgets/common/pos_cards.dart';
```

---

## 🎨 PosMetricCard

### Características
- Diseñada para mostrar métricas
- Valor destacado con tipografía grande
- Icono opcional con fondo de color
- Trailing widget opcional
- Interactiva (onTap opcional)

### Props

| Prop | Tipo | Requerido | Default | Descripción |
|------|------|-----------|---------|-------------|
| title | String | ✅ | - | Título de la métrica |
| value | String | ✅ | - | Valor principal |
| subtitle | String? | ❌ | null | Subtítulo opcional |
| icon | IconData? | ❌ | null | Icono opcional |
| iconColor | Color? | ❌ | Primary | Color del icono |
| backgroundColor | Color? | ❌ | Surface | Color de fondo |
| onTap | VoidCallback? | ❌ | null | Callback al tocar |
| trailing | Widget? | ❌ | null | Widget derecho |

### Ejemplos de Uso

#### Básico
```dart
PosMetricCard(
  title: 'Ventas Hoy',
  value: '\$1,250.00',
)
```

#### Con Icono
```dart
PosMetricCard(
  title: 'Órdenes Activas',
  value: '12',
  icon: Icons.receipt_long,
  iconColor: AppColors.primary,
)
```

#### Con Subtítulo
```dart
PosMetricCard(
  title: 'Total Mes',
  value: '\$45,890.00',
  subtitle: '+15% vs mes anterior',
  icon: Icons.trending_up,
  iconColor: AppColors.success,
)
```

#### Interactiva
```dart
PosMetricCard(
  title: 'Productos',
  value: '156',
  subtitle: '12 con stock bajo',
  icon: Icons.inventory,
  onTap: () {
    Navigator.push(...);
  },
)
```

#### Con Trailing
```dart
PosMetricCard(
  title: 'Clientes',
  value: '1,234',
  icon: Icons.people,
  trailing: Icon(
    Icons.arrow_forward_ios,
    size: 16,
    color: AppColors.textTertiary,
  ),
  onTap: _viewClients,
)
```

---

## 🎨 PosActionCard

### Características
- Diseñada para acciones principales
- Icono grande centrado con fondo
- Título y subtítulo centrados
- Efecto InkWell al tocar
- Estado enabled/disabled

### Props

| Prop | Tipo | Requerido | Default | Descripción |
|------|------|-----------|---------|-------------|
| title | String | ✅ | - | Título de la acción |
| subtitle | String? | ❌ | null | Subtítulo opcional |
| icon | IconData | ✅ | - | Icono de la acción |
| iconColor | Color? | ❌ | Primary | Color del icono |
| backgroundColor | Color? | ❌ | Surface | Color de fondo |
| onTap | VoidCallback? | ❌ | null | Callback al tocar |
| enabled | bool | ❌ | true | Card habilitada |

### Ejemplos de Uso

#### Básico
```dart
PosActionCard(
  title: 'Nueva Venta',
  icon: Icons.add_shopping_cart,
  onTap: () {
    Navigator.push(...);
  },
)
```

#### Con Subtítulo
```dart
PosActionCard(
  title: 'Inventario',
  subtitle: 'Gestionar productos',
  icon: Icons.inventory_2,
  iconColor: AppColors.accent,
  onTap: _openInventory,
)
```

#### Deshabilitada
```dart
PosActionCard(
  title: 'Reportes',
  subtitle: 'Próximamente',
  icon: Icons.analytics,
  enabled: false,
)
```

#### Grid de Acciones
```dart
GridView.count(
  crossAxisCount: 3,
  children: [
    PosActionCard(
      title: 'Ventas',
      icon: Icons.point_of_sale,
      onTap: _openSales,
    ),
    PosActionCard(
      title: 'Productos',
      icon: Icons.inventory,
      onTap: _openProducts,
    ),
    PosActionCard(
      title: 'Clientes',
      icon: Icons.people,
      onTap: _openClients,
    ),
  ],
)
```

---

## 🎨 PosStatusCard

### Características
- Indicador de estado lateral (4px)
- Icono con código de color
- Título y subtítulo
- 5 tipos de estado predefinidos
- Trailing widget opcional

### Props

| Prop | Tipo | Requerido | Default | Descripción |
|------|------|-----------|---------|-------------|
| title | String | ✅ | - | Título del estado |
| subtitle | String? | ❌ | null | Subtítulo opcional |
| status | PosStatusType | ✅ | - | Tipo de estado |
| icon | IconData? | ❌ | Auto | Icono (auto por tipo) |
| onTap | VoidCallback? | ❌ | null | Callback al tocar |
| trailing | Widget? | ❌ | null | Widget derecho |

### Tipos de Estado

```dart
enum PosStatusType {
  success,  // Verde
  warning,  // Naranja
  error,    // Rojo
  info,     // Azul
  neutral,  // Gris
}
```

### Ejemplos de Uso

#### Success
```dart
PosStatusCard(
  title: 'Orden Completada',
  subtitle: 'Orden #12345',
  status: PosStatusType.success,
)
```

#### Warning
```dart
PosStatusCard(
  title: 'Stock Bajo',
  subtitle: '5 productos requieren atención',
  status: PosStatusType.warning,
  onTap: _viewLowStock,
)
```

#### Error
```dart
PosStatusCard(
  title: 'Pago Rechazado',
  subtitle: 'Orden #12346',
  status: PosStatusType.error,
  trailing: Icon(Icons.arrow_forward_ios, size: 16),
  onTap: _retryPayment,
)
```

#### Info
```dart
PosStatusCard(
  title: 'Nueva Actualización',
  subtitle: 'Versión 2.0 disponible',
  status: PosStatusType.info,
)
```

#### Lista de Estados
```dart
ListView(
  children: [
    PosStatusCard(
      title: 'Mesa 1',
      subtitle: 'Ocupada - \$45.00',
      status: PosStatusType.error,
    ),
    PosStatusCard(
      title: 'Mesa 2',
      subtitle: 'Disponible',
      status: PosStatusType.success,
    ),
    PosStatusCard(
      title: 'Mesa 3',
      subtitle: 'Reservada - 19:00',
      status: PosStatusType.warning,
    ),
  ],
)
```

---

## 🎨 PosAlertCard

### Características
- Diseñada para notificaciones
- Fondo con color de alerta (10% opacity)
- Icono con código de color
- Botón dismiss opcional
- Actions opcionales
- 4 tipos de alerta

### Props

| Prop | Tipo | Requerido | Default | Descripción |
|------|------|-----------|---------|-------------|
| title | String | ✅ | - | Título de la alerta |
| message | String? | ❌ | null | Mensaje detallado |
| type | PosAlertType | ✅ | - | Tipo de alerta |
| icon | IconData? | ❌ | Auto | Icono (auto por tipo) |
| onDismiss | VoidCallback? | ❌ | null | Callback dismiss |
| actions | List<Widget>? | ❌ | null | Botones de acción |

### Tipos de Alerta

```dart
enum PosAlertType {
  success,  // Verde
  warning,  // Naranja
  error,    // Rojo
  info,     // Azul
}
```

### Ejemplos de Uso

#### Success
```dart
PosAlertCard(
  title: 'Operación Exitosa',
  message: 'El producto se guardó correctamente',
  type: PosAlertType.success,
  onDismiss: () {
    setState(() => showAlert = false);
  },
)
```

#### Warning
```dart
PosAlertCard(
  title: 'Atención Requerida',
  message: 'Hay 3 órdenes pendientes de confirmación',
  type: PosAlertType.warning,
  actions: [
    TextButton(
      onPressed: _viewPending,
      child: Text('VER'),
    ),
  ],
)
```

#### Error
```dart
PosAlertCard(
  title: 'Error de Conexión',
  message: 'No se pudo conectar con el servidor. Reintentando...',
  type: PosAlertType.error,
  actions: [
    TextButton(
      onPressed: _retry,
      child: Text('REINTENTAR'),
    ),
  ],
)
```

#### Info
```dart
PosAlertCard(
  title: 'Información',
  message: 'El sistema se actualizará esta noche a las 2:00 AM',
  type: PosAlertType.info,
  onDismiss: _dismissInfo,
)
```

#### Con Múltiples Actions
```dart
PosAlertCard(
  title: 'Confirmar Acción',
  message: '¿Desea eliminar este producto?',
  type: PosAlertType.warning,
  actions: [
    TextButton(
      onPressed: _cancel,
      child: Text('CANCELAR'),
    ),
    SizedBox(width: 8),
    ElevatedButton(
      onPressed: _confirm,
      child: Text('ELIMINAR'),
    ),
  ],
)
```

---

## 🎯 Patrones de Uso Comunes

### Dashboard con Métricas
```dart
GridView.count(
  crossAxisCount: 2,
  childAspectRatio: 1.5,
  children: [
    PosMetricCard(
      title: 'Ventas Hoy',
      value: '\$1,250.00',
      subtitle: '+12% vs ayer',
      icon: Icons.attach_money,
      iconColor: AppColors.success,
    ),
    PosMetricCard(
      title: 'Órdenes',
      value: '45',
      subtitle: '8 pendientes',
      icon: Icons.receipt_long,
      iconColor: AppColors.primary,
    ),
    PosMetricCard(
      title: 'Clientes',
      value: '23',
      subtitle: 'Hoy',
      icon: Icons.people,
      iconColor: AppColors.accent,
    ),
    PosMetricCard(
      title: 'Promedio',
      value: '\$27.78',
      subtitle: 'Por orden',
      icon: Icons.trending_up,
      iconColor: AppColors.warning,
    ),
  ],
)
```

### Menú Principal
```dart
GridView.count(
  crossAxisCount: 3,
  children: [
    PosActionCard(
      title: 'Nueva Venta',
      icon: Icons.add_shopping_cart,
      iconColor: AppColors.primary,
      onTap: _newSale,
    ),
    PosActionCard(
      title: 'Productos',
      icon: Icons.inventory,
      iconColor: AppColors.accent,
      onTap: _products,
    ),
    PosActionCard(
      title: 'Clientes',
      icon: Icons.people,
      iconColor: AppColors.success,
      onTap: _clients,
    ),
    PosActionCard(
      title: 'Reportes',
      icon: Icons.analytics,
      iconColor: AppColors.warning,
      onTap: _reports,
    ),
    PosActionCard(
      title: 'Configuración',
      icon: Icons.settings,
      iconColor: AppColors.secondary,
      onTap: _settings,
    ),
  ],
)
```

### Lista de Órdenes
```dart
ListView.builder(
  itemCount: orders.length,
  itemBuilder: (context, index) {
    final order = orders[index];
    return PosStatusCard(
      title: 'Orden #${order.id}',
      subtitle: 'Mesa ${order.tableId} - \$${order.total}',
      status: _getOrderStatus(order.status),
      trailing: Icon(Icons.arrow_forward_ios, size: 16),
      onTap: () => _viewOrder(order),
    );
  },
)
```

### Notificaciones
```dart
Column(
  children: [
    if (hasError)
      PosAlertCard(
        title: 'Error',
        message: errorMessage,
        type: PosAlertType.error,
        onDismiss: () => setState(() => hasError = false),
      ),
    if (hasWarning)
      PosAlertCard(
        title: 'Advertencia',
        message: warningMessage,
        type: PosAlertType.warning,
        actions: [
          TextButton(
            onPressed: _resolve,
            child: Text('RESOLVER'),
          ),
        ],
      ),
    if (hasSuccess)
      PosAlertCard(
        title: 'Éxito',
        message: successMessage,
        type: PosAlertType.success,
        onDismiss: () => setState(() => hasSuccess = false),
      ),
  ],
)
```

---

## ✅ Jerarquía Visual

### Elevaciones
- **MetricCard**: elevation1 (sutil)
- **ActionCard**: elevation1 (sutil)
- **StatusCard**: elevation1 (sutil)
- **AlertCard**: elevation2 (más prominente)

### Bordes
- Todas las cards: 12px (AppRadius.md)
- StatusCard: borde lateral 4px con color de estado

### Espaciado
- Padding interno: 16px (AppSpacing.lg)
- Spacing entre elementos: 8-12px

---

## 🎨 Responsive

### Grid Adaptativo
```dart
LayoutBuilder(
  builder: (context, constraints) {
    final crossAxisCount = constraints.maxWidth > 600 ? 4 : 2;
    return GridView.count(
      crossAxisCount: crossAxisCount,
      children: [
        PosMetricCard(...),
        PosMetricCard(...),
      ],
    );
  },
)
```

### Wrap para Acciones
```dart
Wrap(
  spacing: AppSpacing.md,
  runSpacing: AppSpacing.md,
  children: [
    SizedBox(
      width: 150,
      height: 150,
      child: PosActionCard(...),
    ),
    SizedBox(
      width: 150,
      height: 150,
      child: PosActionCard(...),
    ),
  ],
)
```

---

## 🚫 Anti-Patrones (NO HACER)

### ❌ Hardcodear Colores
```dart
// MAL
PosMetricCard(
  title: 'Ventas',
  value: '\$1,000',
  iconColor: Color(0xFF2563EB), // ❌
)

// BIEN
PosMetricCard(
  title: 'Ventas',
  value: '\$1,000',
  iconColor: AppColors.primary, // ✅
)
```

### ❌ Lógica de Negocio en Card
```dart
// MAL
PosActionCard(
  title: 'Venta',
  icon: Icons.add,
  onTap: () async {
    // ❌ Lógica compleja aquí
    final result = await repository.createSale();
    if (result.success) {
      showDialog(...);
    }
  },
)

// BIEN
PosActionCard(
  title: 'Venta',
  icon: Icons.add,
  onTap: _handleNewSale, // ✅ Delegado al padre
)
```

### ❌ Cards Sin Semántica
```dart
// MAL
Card(
  child: Text('Ventas: \$1,000'),
)

// BIEN
PosMetricCard(
  title: 'Ventas',
  value: '\$1,000',
) // ✅ Semantics incluido
```

---

## 📊 Comparación de Cards

| Característica | MetricCard | ActionCard | StatusCard | AlertCard |
|----------------|------------|------------|------------|-----------|
| Uso | Métricas/KPIs | Acciones | Estados | Notificaciones |
| Elevación | 1dp | 1dp | 1dp | 2dp |
| Interactiva | Opcional | Sí | Opcional | Acciones |
| Icono | Opcional | Requerido | Auto/Custom | Auto/Custom |
| Indicador | No | No | Borde lateral | Fondo color |
| Dismiss | No | No | No | Opcional |

---

## ✅ Checklist de Implementación

- [x] Elevación sutil
- [x] Bordes modernos (12px)
- [x] Jerarquía visual clara
- [x] Reutilizable
- [x] Responsive
- [x] Sin lógica de negocio
- [x] Sin datos reales
- [x] Sin estilos inline
- [x] Semantics (accesibilidad)
- [x] Production ready

---

**Versión**: 1.0  
**Fecha**: Febrero 16, 2026  
**Estado**: ✅ Production Ready
