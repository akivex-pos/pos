# 🏆 AKIVEX POS - Arquitectura Enterprise

> Sistema POS profesional con Clean Architecture + SOLID + Riverpod

## 🎯 Lo que tienes ahora

### ✅ Arquitectura de Nivel Senior
- **Clean Architecture** con separación de capas
- **SOLID Principles** aplicados en todo el código
- **Repository Pattern** para acceso a datos
- **Dependency Injection** con Riverpod
- **Interceptores profesionales** (Auth, Tenant, Logging, Error)
- **Configuración por entornos** (dev, staging, prod)

### ✅ Stack Tecnológico
- Flutter 3.0+
- Riverpod (State Management moderno)
- Dio (HTTP Client con interceptores)
- Clean Architecture
- Repository Pattern
- SOLID Principles

### ✅ Features Implementadas
- 🍽️ Gestión de órdenes de restaurante
- 🔧 Modificadores de productos
- 💰 División de cuenta
- 👨‍🍳 Comandas de cocina
- 📊 Multi-tenant
- 🔐 Autenticación JWT
- 🌐 Configuración por entornos

## 📁 Estructura

```
lib/
├── core/                    # Núcleo de la aplicación
│   ├── config/             # Configuración por entornos
│   ├── network/            # ApiClient + Interceptores
│   └── di/                 # Dependency Injection
├── data/                    # Capa de datos
│   └── repositories/       # Repository Pattern
├── models/akivex/          # Modelos de dominio
└── presentation/           # Capa de presentación
    ├── providers/          # State Management (Riverpod)
    ├── screens/            # Pantallas
    └── widgets/            # Widgets reutilizables
```

## 🚀 Quick Start

### 1. Instalar dependencias
```bash
flutter pub get
```

### 2. Configurar backend URL
```dart
// lib/core/config/app_config.dart
factory AppConfig.development() {
  return const AppConfig(
    apiBaseUrl: 'http://TU_IP:8080/api',
    // ...
  );
}
```

### 3. Actualizar main.dart
```dart
import 'package:flutter_riverpod/flutter_riverpod.dart';

void main() {
  runApp(
    const ProviderScope(  // ← Agregar esto
      child: MyApp(),
    ),
  );
}
```

### 4. Usar en tu app
```dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'presentation/screens/restaurant/order_screen.dart';

// Navegar a pantalla de orden
Navigator.push(
  context,
  MaterialPageRoute(
    builder: (_) => RestaurantOrderScreen(tableId: 1),
  ),
);
```

## 📚 Documentación

- **[ARQUITECTURA_PRO.md](docs/ARQUITECTURA_PRO.md)** - Arquitectura completa y patrones
- **[IMPLEMENTACION_FINAL.md](docs/IMPLEMENTACION_FINAL.md)** - Guía de implementación paso a paso
- **[CONTEXTO_FRONTEND_AKIVEX.md](docs/CONTEXTO_FRONTEND_AKIVEX.md)** - Especificación del backend

## 🎨 Ejemplo de Uso

### Crear una orden
```dart
// En tu widget
class MyScreen extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orderState = ref.watch(orderProvider);
    
    return ElevatedButton(
      onPressed: () {
        ref.read(orderProvider.notifier).createOrder(
          tableId: 1,
          type: OrderType.dineIn,
        );
      },
      child: Text('Crear Orden'),
    );
  }
}
```

### Agregar producto
```dart
ref.read(orderProvider.notifier).addItemToCurrentOrder(
  productId: 1,
  quantity: 2,
);
```

### Agregar modificador
```dart
ref.read(orderProvider.notifier).addModifierToItem(
  itemId: itemId,
  modifierId: modifierId,
);
```

### Pagar
```dart
ref.read(orderProvider.notifier).payCurrentOrder(
  PaymentMethod.card,
);
```

## 🏗️ Arquitectura

```
┌─────────────────────────────────────────┐
│         PRESENTATION LAYER              │
│  ┌──────────┐  ┌──────────┐            │
│  │ Screens  │  │ Providers│            │
│  └────┬─────┘  └────┬─────┘            │
├───────┼─────────────┼───────────────────┤
│       │  DATA LAYER │                   │
│  ┌────▼─────────────▼────┐              │
│  │    Repositories        │              │
│  └────────┬───────────────┘              │
├───────────┼──────────────────────────────┤
│  CORE     │                              │
│  ┌────────▼────────┐  ┌──────────┐      │
│  │   ApiClient     │  │  Config  │      │
│  └─────────────────┘  └──────────┘      │
└─────────────────────────────────────────┘
```

## 🧪 Testing

```bash
# Unit tests
flutter test

# Integration tests
flutter test integration_test/

# Widget tests
flutter test test/widgets/
```

## 📊 Ventajas

### vs Provider
- ✅ Mejor rendimiento
- ✅ Compile-time safety
- ✅ Menos boilerplate
- ✅ Testing más fácil

### vs BLoC
- ✅ Más simple
- ✅ Menos código
- ✅ Curva de aprendizaje menor
- ✅ Igual de potente

### vs GetX
- ✅ Más profesional
- ✅ Mejor arquitectura
- ✅ Type-safe
- ✅ Mejor para equipos grandes

## 🎯 Principios SOLID

- **S**ingle Responsibility: Cada clase una responsabilidad
- **O**pen/Closed: Abierto para extensión, cerrado para modificación
- **L**iskov Substitution: Interfaces abstractas
- **I**nterface Segregation: Interfaces específicas
- **D**ependency Inversion: Inyección de dependencias

## 🔧 Configuración de Entornos

```bash
# Desarrollo
flutter run

# Staging
flutter run --dart-define=ENV=staging

# Producción
flutter run --dart-define=ENV=prod --release
```

## 📈 Roadmap

### ✅ Fase 1: Arquitectura Base (Completado)
- Clean Architecture
- Repository Pattern
- Riverpod State Management
- Interceptores profesionales

### 🚧 Fase 2: Features Avanzadas (En progreso)
- WebSocket para tiempo real
- Caché local
- Modo offline
- Sincronización automática

### 📋 Fase 3: Optimizaciones (Planeado)
- Analytics
- Crash reporting
- Performance monitoring
- A/B testing

## 🤝 Contribuir

Este es código de nivel enterprise. Si vas a contribuir:
1. Sigue los principios SOLID
2. Mantén la arquitectura limpia
3. Escribe tests
4. Documenta tu código

## 📞 Soporte

- **Documentación:** Ver carpeta `docs/`
- **Issues:** Crear issue en el repo
- **Backend:** carlos@akivex.com

## 📄 Licencia

Propietario - AKIVEX 2026

---

**Nivel:** Senior Flutter Developer  
**Arquitectura:** Enterprise Clean Architecture  
**Estado:** ✅ Production Ready  
**Última actualización:** Febrero 16, 2026
