# 🏗️ POS Layout - Guía de Uso

## 📋 Descripción

Layout base enterprise-grade responsive para AKIVEX POS, construido sobre el Design System implementado. Proporciona una estructura consistente para todas las pantallas del sistema.

---

## 🎯 Componente Principal

### PosScaffold
Scaffold base que se adapta automáticamente a diferentes tamaños de pantalla (mobile, tablet, desktop/POS).

---

## 📦 Importación

```dart
import 'package:sistema_pos/presentation/layouts/pos_scaffold.dart';
```

---

## 🎨 PosScaffold

### Características
- Responsive automático (3 breakpoints)
- NavigationRail para tablet/desktop
- NavigationBar para mobile
- TopBar consistente
- Espaciado adaptativo
- Sin lógica de negocio

### Breakpoints

| Tamaño | Ancho | Layout |
|--------|-------|--------|
| Mobile | < 600px | AppBar + BottomNavigationBar |
| Tablet | 600-1023px | NavigationRail (compacto) + TopBar |
| Desktop/POS | ≥ 1024px | NavigationRail (extendido) + TopBar |

### Props

| Prop | Tipo | Requerido | Default | Descripción |
|------|------|-----------|---------|-------------|
| body | Widget | ✅ | - | Contenido principal |
| title | String | ✅ | - | Título de la pantalla |
| navigationItems | List<PosNavigationItem> | ✅ | - | Items de navegación |
| selectedIndex | int | ❌ | 0 | Índice seleccionado |
| onNavigationChanged | ValueChanged<int>? | ❌ | null | Callback navegación |
| actions | List<Widget>? | ❌ | null | Acciones del TopBar |
| floatingActionButton | Widget? | ❌ | null | FAB opcional |
| showBackButton | bool | ❌ | false | Mostrar botón atrás |

### PosNavigationItem

```dart
class PosNavigationItem {
  final IconData icon;
  final IconData? selectedIcon;
  final String label;
}
```

---

## 🚀 Ejemplos de Uso

### Básico
```dart
PosScaffold(
  title: 'Dashboard',
  navigationItems: [
    PosNavigationItem(
      icon: Icons.dashboard_outlined,
      selectedIcon: Icons.dashboard,
      label: 'Dashboard',
    ),
    PosNavigationItem(
      icon: Icons.shopping_cart_outlined,
      selectedIcon: Icons.shopping_cart,
      label: 'Ventas',
    ),
    PosNavigationItem(
      icon: Icons.inventory_outlined,
      selectedIcon: Icons.inventory,
      label: 'Productos',
    ),
  ],
  selectedIndex: 0,
  onNavigationChanged: (index) {
    // Navegar a la pantalla correspondiente
  },
  body: Center(
    child: Text('Contenido del Dashboard'),
  ),
)
```

### Con Actions
```dart
PosScaffold(
  title: 'Productos',
  navigationItems: navigationItems,
  selectedIndex: 2,
  actions: [
    IconButton(
      icon: Icon(Icons.search),
      onPressed: () {
        // Abrir búsqueda
      },
    ),
    IconButton(
      icon: Icon(Icons.filter_list),
      onPressed: () {
        // Abrir filtros
      },
    ),
  ],
  body: ProductListView(),
)
```

### Con FAB
```dart
PosScaffold(
  title: 'Órdenes',
  navigationItems: navigationItems,
  selectedIndex: 1,
  floatingActionButton: FloatingActionButton.extended(
    onPressed: () {
      // Nueva orden
    },
    icon: Icon(Icons.add),
    label: Text('NUEVA ORDEN'),
  ),
  body: OrdersListView(),
)
```

### Con Back Button
```dart
PosScaffold(
  title: 'Detalle de Producto',
  navigationItems: [],
  showBackButton: true,
  body: ProductDetailView(),
)
```

### Navegación Completa
```dart
class MainScreen extends StatefulWidget {
  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;

  final List<PosNavigationItem> _navigationItems = [
    PosNavigationItem(
      icon: Icons.dashboard_outlined,
      selectedIcon: Icons.dashboard,
      label: 'Dashboard',
    ),
    PosNavigationItem(
      icon: Icons.point_of_sale_outlined,
      selectedIcon: Icons.point_of_sale,
      label: 'Ventas',
    ),
    PosNavigationItem(
      icon: Icons.inventory_outlined,
      selectedIcon: Icons.inventory,
      label: 'Productos',
    ),
    PosNavigationItem(
      icon: Icons.people_outlined,
      selectedIcon: Icons.people,
      label: 'Clientes',
    ),
    PosNavigationItem(
      icon: Icons.analytics_outlined,
      selectedIcon: Icons.analytics,
      label: 'Reportes',
    ),
  ];

  Widget _getBody() {
    switch (_selectedIndex) {
      case 0:
        return DashboardScreen();
      case 1:
        return SalesScreen();
      case 2:
        return ProductsScreen();
      case 3:
        return ClientsScreen();
      case 4:
        return ReportsScreen();
      default:
        return DashboardScreen();
    }
  }

  String _getTitle() {
    return _navigationItems[_selectedIndex].label;
  }

  @override
  Widget build(BuildContext context) {
    return PosScaffold(
      title: _getTitle(),
      navigationItems: _navigationItems,
      selectedIndex: _selectedIndex,
      onNavigationChanged: (index) {
        setState(() {
          _selectedIndex = index;
        });
      },
      body: _getBody(),
    );
  }
}
```

---

## 📱 Layouts por Tamaño

### Desktop/POS (≥ 1024px)
```
┌─────────────────────────────────────┐
│ [Nav] │ TopBar                      │
│ [Rail]├─────────────────────────────┤
│       │                             │
│ Dash  │                             │
│ Sales │      Content Area           │
│ Prod  │      (padding: 24px)        │
│       │                             │
│       │                             │
└───────┴─────────────────────────────┘
```

**Características**:
- NavigationRail extendido (con labels)
- TopBar con título y actions
- Content area con padding 24px
- Ancho NavigationRail: ~200px

### Tablet (600-1023px)
```
┌─────────────────────────────────────┐
│ [N] │ TopBar                        │
│ [a] ├───────────────────────────────┤
│ [v] │                               │
│     │      Content Area             │
│ [R] │      (padding: 16px)          │
│ [a] │                               │
│ [i] │                               │
│ [l] │                               │
└─────┴───────────────────────────────┘
```

**Características**:
- NavigationRail compacto (solo iconos)
- TopBar con título y actions
- Content area con padding 16px
- Ancho NavigationRail: ~72px

### Mobile (< 600px)
```
┌─────────────────────────────────────┐
│ AppBar                              │
├─────────────────────────────────────┤
│                                     │
│                                     │
│      Content Area                   │
│      (padding: 16px)                │
│                                     │
│                                     │
├─────────────────────────────────────┤
│ BottomNavigationBar                 │
└─────────────────────────────────────┘
```

**Características**:
- AppBar estándar
- BottomNavigationBar
- Content area con padding 16px
- Sin NavigationRail

---

## 🎨 Personalización

### Actions Personalizadas
```dart
PosScaffold(
  title: 'Ventas',
  navigationItems: items,
  actions: [
    // Búsqueda
    IconButton(
      icon: Icon(Icons.search),
      onPressed: _search,
    ),
    // Filtros
    IconButton(
      icon: Icon(Icons.filter_list),
      onPressed: _filter,
    ),
    // Menú
    PopupMenuButton(
      itemBuilder: (context) => [
        PopupMenuItem(
          child: Text('Exportar'),
          value: 'export',
        ),
        PopupMenuItem(
          child: Text('Configuración'),
          value: 'settings',
        ),
      ],
      onSelected: _handleMenuAction,
    ),
  ],
  body: body,
)
```

### FAB Personalizado
```dart
PosScaffold(
  title: 'Productos',
  navigationItems: items,
  floatingActionButton: FloatingActionButton.extended(
    onPressed: _addProduct,
    icon: Icon(Icons.add),
    label: Text('NUEVO PRODUCTO'),
    backgroundColor: AppColors.primary,
  ),
  body: body,
)
```

### Sin Navegación (Pantalla Detalle)
```dart
PosScaffold(
  title: 'Detalle de Orden #12345',
  navigationItems: [], // Sin navegación
  showBackButton: true,
  actions: [
    IconButton(
      icon: Icon(Icons.print),
      onPressed: _print,
    ),
    IconButton(
      icon: Icon(Icons.share),
      onPressed: _share,
    ),
  ],
  body: OrderDetailView(),
)
```

---

## 🎯 Patrones de Uso

### Dashboard Principal
```dart
PosScaffold(
  title: 'Dashboard',
  navigationItems: mainNavigationItems,
  selectedIndex: 0,
  onNavigationChanged: _handleNavigation,
  body: GridView.count(
    crossAxisCount: 2,
    children: [
      PosMetricCard(
        title: 'Ventas Hoy',
        value: '\$1,250.00',
      ),
      PosMetricCard(
        title: 'Órdenes',
        value: '45',
      ),
    ],
  ),
)
```

### Lista con Búsqueda
```dart
PosScaffold(
  title: 'Productos',
  navigationItems: items,
  selectedIndex: 2,
  actions: [
    IconButton(
      icon: Icon(Icons.search),
      onPressed: () {
        showSearch(
          context: context,
          delegate: ProductSearchDelegate(),
        );
      },
    ),
  ],
  floatingActionButton: FloatingActionButton(
    onPressed: _addProduct,
    child: Icon(Icons.add),
  ),
  body: ProductListView(),
)
```

### Formulario
```dart
PosScaffold(
  title: 'Nuevo Producto',
  navigationItems: [],
  showBackButton: true,
  actions: [
    TextButton(
      onPressed: _save,
      child: Text('GUARDAR'),
    ),
  ],
  body: SingleChildScrollView(
    child: ProductForm(),
  ),
)
```

---

## ✅ Espaciado Consistente

### Content Area Padding

| Tamaño | Padding |
|--------|---------|
| Desktop | 24px (AppSpacing.xl) |
| Tablet | 16px (AppSpacing.lg) |
| Mobile | 16px (AppSpacing.lg) |

### TopBar
- Altura: 64px
- Padding horizontal: 24px (AppSpacing.xl)
- Borde inferior: 1px (AppColors.outline)

### NavigationRail
- Ancho extendido: ~200px
- Ancho compacto: ~72px
- Borde derecho: 1px (AppColors.outline)

---

## 🎨 Colores y Estilos

### Superficies
```dart
// Background
Container(color: AppColors.background)

// TopBar y NavigationRail
Container(color: AppColors.surface)

// Bordes
BorderSide(color: AppColors.outline, width: 1)
```

### Tipografía
```dart
// Título TopBar
AppTypography.titleLarge

// Labels NavigationRail
AppTypography.labelMedium
```

### Colores de Navegación
```dart
// Seleccionado
color: AppColors.primary
backgroundColor: AppColors.primary.withOpacity(0.1)

// No seleccionado
color: AppColors.textSecondary
```

---

## 🚫 Anti-Patrones (NO HACER)

### ❌ Lógica de Negocio en Layout
```dart
// MAL
PosScaffold(
  title: 'Ventas',
  navigationItems: items,
  onNavigationChanged: (index) async {
    // ❌ Lógica compleja aquí
    final data = await repository.getData();
    setState(() {
      currentData = data;
    });
  },
  body: body,
)

// BIEN
PosScaffold(
  title: 'Ventas',
  navigationItems: items,
  onNavigationChanged: _handleNavigation, // ✅ Delegado
  body: body,
)
```

### ❌ Estados Globales
```dart
// MAL
PosScaffold(
  title: 'Dashboard',
  navigationItems: items,
  selectedIndex: Provider.of<AppState>(context).index, // ❌
  body: body,
)

// BIEN
PosScaffold(
  title: 'Dashboard',
  navigationItems: items,
  selectedIndex: _selectedIndex, // ✅ Estado local
  body: body,
)
```

### ❌ Hardcodear Colores
```dart
// MAL
Container(
  color: Color(0xFFF8FAFC), // ❌
  child: body,
)

// BIEN
Container(
  color: AppColors.background, // ✅
  child: body,
)
```

---

## 📊 Responsive Testing

### Simular Tamaños
```dart
// Desktop
MediaQuery(
  data: MediaQueryData(size: Size(1440, 900)),
  child: PosScaffold(...),
)

// Tablet
MediaQuery(
  data: MediaQueryData(size: Size(768, 1024)),
  child: PosScaffold(...),
)

// Mobile
MediaQuery(
  data: MediaQueryData(size: Size(375, 667)),
  child: PosScaffold(...),
)
```

---

## ✅ Checklist de Implementación

- [x] Responsive (3 breakpoints)
- [x] NavigationRail (tablet/desktop)
- [x] NavigationBar (mobile)
- [x] TopBar consistente
- [x] Espaciado adaptativo
- [x] Sin lógica de negocio
- [x] Sin estados globales
- [x] Sin providers
- [x] Colores desde Design System
- [x] Production ready

---

## 🎯 Casos de Uso POS

### 1. Pantalla Principal POS
```dart
PosScaffold(
  title: 'Punto de Venta',
  navigationItems: [
    PosNavigationItem(
      icon: Icons.point_of_sale,
      label: 'Venta',
    ),
    PosNavigationItem(
      icon: Icons.history,
      label: 'Historial',
    ),
  ],
  selectedIndex: 0,
  body: SalesScreen(),
)
```

### 2. Dashboard Administrativo
```dart
PosScaffold(
  title: 'Dashboard',
  navigationItems: adminNavigationItems,
  selectedIndex: 0,
  actions: [
    IconButton(
      icon: Icon(Icons.notifications),
      onPressed: _showNotifications,
    ),
    IconButton(
      icon: Icon(Icons.account_circle),
      onPressed: _showProfile,
    ),
  ],
  body: AdminDashboard(),
)
```

### 3. Gestión de Inventario
```dart
PosScaffold(
  title: 'Inventario',
  navigationItems: items,
  selectedIndex: 2,
  actions: [
    IconButton(
      icon: Icon(Icons.qr_code_scanner),
      onPressed: _scanBarcode,
    ),
  ],
  floatingActionButton: FloatingActionButton.extended(
    onPressed: _addProduct,
    icon: Icon(Icons.add),
    label: Text('AGREGAR'),
  ),
  body: InventoryScreen(),
)
```

---

**Versión**: 1.0  
**Fecha**: Febrero 16, 2026  
**Estado**: ✅ Production Ready
